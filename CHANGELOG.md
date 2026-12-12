# Changelog

## [0.18.1] - 2026-12-12

### Changed

- Update TigerBeetle client to 0.18.1

## [0.18.0] - 2026-12-12

### Changed

- Update Zig version to `0.16.0`
- Update `build_dot_zig` to `0.9.1`
- Update TigerBeetle client to 0.18.0

### Breaking Changes

- `TigerBeetlex.Response.decode/1` now returns `{:error, :client_closed}` instead of
  `{:error, :client_shutdown}` when a batch is cancelled due to client closure.

### Fixed

- Free the native `ClientInterface` allocation when a `TigerBeetlex.Client` NIF resource is
  garbage-collected, fixing a small native memory leak per client instance.

## [0.17.9] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.9

## [0.17.8] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.8
- Versions 0.17.5 to 0.17.7 were skipped since upstream TigerBeetle advises to
  [skip them](https://github.com/tigerbeetle/tigerbeetle/issues/2231#issuecomment-4779780538)

## [0.17.4] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.4

## [0.17.3] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.3

## [0.17.2] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.2

## [0.17.1] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.1

## [0.17.0] - 2026-08-01

### Changed

- Update TigerBeetle client to 0.17.0

### Breaking Changes

- `create_accounts/2` and `create_transfers/2` now return one result per submitted event, using
  `CreateAccountResult` and `CreateTransferResult` with `status` and `timestamp` fields.
- Remove the old sparse `CreateAccountsResult` and `CreateTransfersResult` structs in favor of the
  new per-event result API and `CreateAccountStatus` / `CreateTransferStatus` enums.

## [0.16.78] - 2026-03-25

### Changed

- Update TigerBeetle client to 0.16.78

## [0.16.77] - 2026-03-21

### Changed

- Update TigerBeetle client to 0.16.77

## [0.16.76] - 2026-03-21

### Changed

- Update TigerBeetle client to 0.16.76

## [0.16.75] - 2026-03-21

### Changed

- Update TigerBeetle client to 0.16.75

## [0.16.74] - 2026-02-24

### Changed

- Update TigerBeetle client to 0.16.74

## [0.16.73] - 2026-02-24

### Changed

- Update TigerBeetle client to 0.16.73

## [0.16.72] - 2026-02-11

### Changed

- Update TigerBeetle client to 0.16.72

## [0.16.70] - 2026-02-08

### Changed

- Update TigerBeetle client to 0.16.70

## [0.16.69] - 2026-02-08

### Changed

- Update TigerBeetle client to 0.16.69

## [0.16.68] - 2026-01-15

### Changed

- Update TigerBeetle client to 0.16.68

## [0.16.67] - 2026-01-03

### Changed

- Update TigerBeetle client to 0.16.67

## [0.16.66] - 2025-11-29

### Changed

- Update TigerBeetle client to 0.16.66

## [0.16.65] - 2025-11-18

### Changed

- Use atomics for ID generation instead of a central agent
- Update TigerBeetle client to 0.16.65

## [0.16.64] - 2025-11-11

### Added

- Add Elixir 1.19 + OTP 28 to CI

### Changed

- Update TigerBeetle client to 0.16.64

## [0.16.63] - 2025-11-11

### Changed

- Update TigerBeetle client to 0.16.63

## [0.16.62] - 2025-10-25

### Changed

- Update TigerBeetle client to 0.16.62

## [0.16.61] - 2025-10-07

### Changed

- Update TigerBeetle client to 0.16.61

## [0.16.60] - 2025-09-29

### Changed

- Update TigerBeetle client to 0.16.60

## [0.16.59] - 2025-09-28

### Changed

- Update TigerBeetle client to 0.16.59

## [0.16.58] - 2025-09-15

### Changed

- Update TigerBeetle client to 0.16.58

## [0.16.57] - 2025-09-03

### Changed

- Update TigerBeetle client to 0.16.57

## [0.16.56] - 2025-08-30

### Changed

- Update TigerBeetle client to 0.16.56

## [0.16.55] - 2025-08-30

### Changed

- Update TigerBeetle client to 0.16.55

## [0.16.54] - 2025-08-12

### Changed

- Update TigerBeetle client to 0.16.54

## [0.16.53] - 2025-08-05

### Changed

- Update TigerBeetle client to 0.16.53

## [0.16.52] - 2025-07-30

### Changed

- Update TigerBeetle client to 0.16.52

## [0.16.51] - 2025-07-21

### Changed

- Reduce binary size in ReleaseSafe mode
- Update TigerBeetle client to 0.16.51

## [0.16.50] - 2025-07-16

### Changed

- Update Zig version to `0.14.1`
- Update TigerBeetle client to 0.16.50

## [0.16.48] - 2025-07-05

### Changed

- Update TigerBeetle client to 0.16.48

## [0.16.47] - 2025-07-01

### Added

- Add functionality and guides to handle TigerBeetle CDC data

### Changed

- Update TigerBeetle client to 0.16.47

## [0.16.46] - 2025-06-25

### Changed

- Update TigerBeetle client to 0.16.46

## [0.16.45] - 2025-06-16

### Changed

- Update TigerBeetle client to 0.16.45

## [0.16.44] - 2025-06-09

### Changed

- Update TigerBeetle client to 0.16.44

## [0.16.43] - 2025-06-06

### Changed

- Update TigerBeetle client to 0.16.43

## [0.16.42] - 2025-05-26

### Changed

- Update TigerBeetle client to 0.16.42

## [0.16.41] - 2025-05-22

### Added

- Add `TigerBeetlex.ID.generate/0` to generate a [TigerBeetle Time-Based Identifier](https://docs.tigerbeetle.com/coding/data-modeling/#tigerbeetle-time-based-identifiers-recommended)
- Add `TigerBeetlex.ID.from_int/0` to generate a binary ID from an integer
- Add `Transfer.amount_max/0` constant, useful for two-phase transfers
- Add walkthrough in docs, executable via LiveBook

### Changed

- Allow building TigerBeetlex outside of a `git` repo
- Update TigerBeetle client to 0.16.41

## [0.16.40] - 2025-05-13

### Changed

- Update TigerBeetle client to 0.16.40

## [0.16.38] - 2025-05-13

### Added

- Initial release
