const std = @import("std");
const builtin = @import("builtin");
const Query = std.Target.Query;

// TigerBeetle requires certain CPU feature and supports a closed set of CPUs.
// This is taken from TigerBeetle's build.zig, but we also add the ABI to the
// available triples since we link against libc in our library
fn resolve_target(b: *std.Build, target_requested: ?[]const u8) !std.Build.ResolvedTarget {
    const target_host = @tagName(builtin.target.cpu.arch) ++ "-" ++ @tagName(builtin.target.os.tag) ++ "-" ++ @tagName(builtin.target.abi);
    const target = target_requested orelse target_host;
    const triples = .{
        "aarch64-linux-gnu",
        "aarch64-macos-none",
        "x86_64-linux-gnu",
        "x86_64-macos-none",
        "x86_64-windows-gnu",
    };
    const cpus = .{
        "baseline+aes+neon",
        "baseline+aes+neon",
        "x86_64_v3+aes",
        "x86_64_v3+aes",
        "x86_64_v3+aes",
    };

    const arch_os, const cpu = inline for (triples, cpus) |triple, cpu| {
        if (std.mem.eql(u8, target, triple)) break .{ triple, cpu };
    } else {
        std.log.err("unsupported target: '{s}'", .{target});
        return error.UnsupportedTarget;
    };
    const query = try Query.parse(.{
        .arch_os_abi = arch_os,
        .cpu_features = cpu,
    });
    return b.resolveTargetQuery(query);
}

fn dependency_root_path(b: *std.Build, name: []const u8) std.Build.LazyPath {
    const deps = @import("root").dependencies;
    const pkg_hash = for (b.available_deps) |dep| {
        if (std.mem.eql(u8, dep[0], name)) break dep[1];
    } else std.debug.panic("no dependency named '{s}' in build.zig.zon", .{name});

    inline for (@typeInfo(deps.packages).@"struct".decls) |decl| {
        if (std.mem.eql(u8, decl.name, pkg_hash)) {
            return .{ .cwd_relative = @field(deps.packages, decl.name).build_root };
        }
    }

    unreachable;
}

// Although this function looks imperative, note that its job is to
// declaratively construct a build graph that will be executed by an external
// runner.
pub fn build(b: *std.Build) !void {
    // We use TigerBeetle's mechanism to resolve the target, so we don't use b.standardTargetOptions
    const target = b.option([]const u8, "target", "The CPU architecture, OS, and ABI to build for");

    // Standard optimization options allow the person running `zig build` to select
    // between Debug, ReleaseSafe, ReleaseFast, and ReleaseSmall. Here we do not
    // set a preferred release mode, allowing the user to decide how to optimize.
    const optimize = b.standardOptimizeOption(.{});

    // Get ERTS_INCLUDE_DIR from env, which should be passed by :build_dot_zig
    const erts_include_dir = b.graph.environ_map.get("ERTS_INCLUDE_DIR") orelse blk: {
        // Fallback to extracting it from the erlang shell so we can also execute zig build manually
        const argv = [_][]const u8{
            "erl",
            "-eval",
            "io:format(\"~s\", [lists:concat([code:root_dir(), \"/erts-\", erlang:system_info(version), \"/include\"])])",
            "-s",
            "init",
            "stop",
            "-noshell",
        };

        break :blk b.run(&argv);
    };

    // We only need TigerBeetle's source files. Running its build.zig would shell out to git while
    // configuring unrelated release/test steps, which fails when TigerBeetlex is built from a
    // non-git directory such as a Hex dependency checkout.
    const tigerbeetle_root = dependency_root_path(b, "tigerbeetle");
    // Since we construct `stdx_mod` manually instead of invoking TigerBeetle's build.zig, we need
    // to provide the `stdx_options` it expects (selecting the `.epoll` Linux IO backend that
    // TigerBeetle uses for clients).
    const LinuxIOBackend = @import("tigerbeetle").LinuxIOBackend;
    const stdx_options = b.addOptions();
    stdx_options.addOption(LinuxIOBackend, "linux_io_backend", .epoll);
    stdx_options.addOption(bool, "benchmark", false);

    const stdx_mod = b.createModule(.{
        .root_source_file = tigerbeetle_root.path(b, "src/stdx/stdx.zig"),
    });
    stdx_mod.addOptions("stdx_options", stdx_options);
    const abi_mod = b.createModule(.{
        .root_source_file = tigerbeetle_root.path(b, "src/abi.zig"),
    });
    const vsr_mod = b.createModule(.{
        .root_source_file = tigerbeetle_root.path(b, "src/vsr.zig"),
    });
    vsr_mod.addImport("stdx", stdx_mod);
    vsr_mod.addImport("abi", abi_mod);

    const config_mod = b.createModule(.{
        .root_source_file = b.path("src/config.zig"),
    });

    const elixir_bindings_generator = b.addExecutable(.{
        .name = "elixir_bindings",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/elixir_bindings.zig"),
            .target = b.graph.host,
        }),
    });
    elixir_bindings_generator.root_module.addImport("config", config_mod);
    elixir_bindings_generator.root_module.addImport("vsr", vsr_mod);
    // TODO(Zig): As of 0.16.0 the x86_64 backend has known miscompilations, so force LLVM.
    elixir_bindings_generator.use_llvm = true;

    const elixir_bindings_generator_step = b.addRunArtifact(elixir_bindings_generator);

    const elixir_bindings_formatting_step = b.addSystemCommand(&.{ "mix", "format" });
    elixir_bindings_formatting_step.step.dependOn(&elixir_bindings_generator_step.step);

    const generate = b.step("bindings", "Generates the Elixir bindings from TigerBeetle source");
    generate.dependOn(&elixir_bindings_formatting_step.step);

    const resolved_target = resolve_target(b, target) catch @panic("unsupported host");

    const erl_nif_translate = b.addTranslateC(.{
        .root_source_file = .{ .cwd_relative = b.pathJoin(&.{ erts_include_dir, "erl_nif.h" }) },
        .target = resolved_target,
        .optimize = optimize,
    });
    erl_nif_translate.addSystemIncludePath(.{ .cwd_relative = erts_include_dir });
    const erl_nif_mod = erl_nif_translate.createModule();

    const lib_mod = b.createModule(.{
        .root_source_file = b.path("src/tigerbeetlex.zig"),
        .target = resolved_target,
        .optimize = optimize,
        .link_libc = true,
    });
    lib_mod.addSystemIncludePath(.{ .cwd_relative = erts_include_dir });
    // Config (vsr_config) imports
    lib_mod.addImport("config", config_mod);
    // TigerBeetle imports
    lib_mod.addImport("vsr", vsr_mod);
    // Erlang NIF C header import
    lib_mod.addImport("erl_nif", erl_nif_mod);
    if (optimize == .ReleaseSafe) {
        // Reduce binary size in release safe mode
        lib_mod.strip = true;
        // While still supporting stack traces
        lib_mod.omit_frame_pointer = false;
        lib_mod.unwind_tables = .none;
    }

    const lib = b.addLibrary(.{
        .name = "tigerbeetlex",
        .linkage = .dynamic,
        .root_module = lib_mod,
    });
    // TODO(Zig): As of 0.16.0 the x86_64 backend has known miscompilations, so force LLVM.
    lib.use_llvm = true;
    // This is needed to avoid errors on MacOS when loading the NIF
    lib.linker_allow_shlib_undefined = true;

    // Do this so `lib` doesn't get prepended to the lib name, and `.so` is used as suffix also
    // on MacOS, since it's required by the NIF loading mechanism.
    // See https://github.com/ziglang/zig/issues/2231
    const nif_so_install = b.addInstallFileWithDir(lib.getEmittedBin(), .lib, "tigerbeetlex.so");
    nif_so_install.step.dependOn(&lib.step);
    b.getInstallStep().dependOn(&nif_so_install.step);
}
