# Change Log

All notable changes to this project will be documented in this file.  
The format is based on Keep a Changelog and this project adheres to Semantic Versioning.

## [5.1.7] - 2026-12-29

### Fixed

* escape HTML tags with quoted attributes correctly.

## [5.1.6] - 2026-12-25

### Fixed

* retry TMS calls on transient network errors.

## [5.1.5] - 2026-12-20

### Changed

* regenerated adapters API client for last cloud swagger.

## [5.1.4] - 2026-12-10

### Fixed

* do not abort result submit when work-item linking fails.

## [5.1.3] - 2026-11-30

### Changed

* sync-storage 0.4.x: port bump on foreign `testRunId`, keep-alive every 25s, suite `tearDownAll` → wait-completion, floor pin + resolve-latest patch on same major.minor + channel.
* Mode 2: attach to healthy CI sync-storage even with foreign `testRunId`; no per-isolate wait-completion.

## [5.1.3-TMS-6.0] - 2026-11-17

### Changed

* support TMS 6.0 (regenerated adapters API client).
* bump sync-storage to `v0.3.12-tms-5.8`.
* no longer pre-check work items via GET before the test; link by id when uploading the result.

### Fixed

* TMS-42909: read `--dart-define` CLI parameters via `const String.fromEnvironment` (dynamic `fromEnvironment` silently returned empty on Flutter).

## [5.1.2] - 2026-11-17

### Changed

* bump sync-storage to `v0.3.12`.
* no longer pre-check work items via GET before the test; link by id when uploading the result.

### Fixed

* TMS-42909: read `--dart-define` CLI parameters via `const String.fromEnvironment` (dynamic `fromEnvironment` silently returned empty on Flutter).

## [5.1.2-TMS-5.8] - 2026-09-24

### Fixed

* Test run metadata merge (mode 0/1): read existing links/attachments/description/launchSource via `GET /api/v2/testRuns/{id}` — adapters GET on TMS 5.8 returns empty links/attachments and omits description/launchSource, which caused overwrite on update.

## [5.1.1] - 2026-09-16

### Added

* add the "workItemId" annotation.
* **Autotest layer** (test pyramid): optional `layer` on `tmsTest` / `tmsTestWidgets`; `TestLayers` constants; sent on autotest create/update with `source: Run`; update always sends `resetLayer: false`. See [doc/autotest-layer.md](./doc/autotest-layer.md).
* cloud support

### Fixed

* pub.dev dry-run: exclude generated OpenAPI sources from `dart analyze`.
* do not publish `*.backup` files.

## [5.1.0-TMS-5.8] - 2026-08-12

### Added

* **`importRealtime`** (`importRealtime` / `TMS_IMPORT_REALTIME` / `tmsImportRealtime`). Default `true` — same behaviour as before (send each result right after the test).
  * `false` — buffer results and flush on group/file `tearDownAll`.
  * `tmsConfigureBatchImport()` — call at the start of `main()` in batch mode.
  * `tmsFlushPendingResultsAsync()` — optional explicit flush for CI / multi-file runs.
* **Test run tags and links** (run-level, not per-autotest):
  * `testRunTags` / `TMS_TEST_RUN_TAGS` / `tmsTestRunTags` — comma-separated or JSON array.
  * `testRunLinks` / `TMS_TEST_RUN_LINKS` / `tmsTestRunLinks` — JSON array (`url` required; `title` / `description` / `type` optional).
  * Link types: `Related`, `BlockedBy`, `Defect`, `Issue`, `Requirement`, `Repository`.
  * `adapterMode=2`: sent on test run **create**.
  * `adapterMode=0|1`: **merged early** at startup (existing tags/links kept; duplicates by tag name / link URL skipped).

## [5.1.0] - 2026-08-12

### Added

* **`importRealtime`** (`importRealtime` / `TMS_IMPORT_REALTIME` / `tmsImportRealtime`). Default `true` — same behaviour as before (send each result right after the test).
  * `false` — buffer results and flush on group/file `tearDownAll`.
  * `tmsConfigureBatchImport()` — call at the start of `main()` in batch mode.
  * `tmsFlushPendingResultsAsync()` — optional explicit flush for CI / multi-file runs.
* **Test run tags and links** (run-level, not per-autotest):
  * `testRunTags` / `TMS_TEST_RUN_TAGS` / `tmsTestRunTags` — comma-separated or JSON array.
  * `testRunLinks` / `TMS_TEST_RUN_LINKS` / `tmsTestRunLinks` — JSON array (`url` required; `title` / `description` / `type` optional).
  * Link types: `Related`, `BlockedBy`, `Defect`, `Issue`, `Requirement`, `Repository`.
  * `adapterMode=2`: sent on test run **create**.
  * `adapterMode=0|1`: **merged early** at startup (existing tags/links kept; duplicates by tag name / link URL skipped).

### Changed

* Sync Storage in-progress path still runs before realtime/batch result handling.
* `onBlockCompletedAsync`: after each test when `importRealtime=true`; once per flush when `false`.
* Batch flush submits test-run results one-by-one (same as realtime) so `tmsTest` / `tmsTestWidgets` pairs with the same `externalId` still produce two results.

### Removed

* `reflectable` dependency and `build.yaml` (fixes `build_runner` compatibility for consumers).

### Fixed

* HTML escaping is applied before test result submission.
* Async unit tests that hit the network now use `await expectLater` (no more “failed after test completion”).
* Batch mode: register `tearDownAll` at test declaration time so all groups flush correctly.

## [5.0.0-TMS-5.8] - 2026-07-22

* support the Adapters API.

## [5.0.0] - 2026-07-22

* support the Adapters API.

## [4.0.3] - 2026-07-07

* delete the reflectable from dependencies.
* update sync-storage, add import realtime false

## [4.0.2] - 2026-05-13

* update sync-storage

## [4.0.1] - 2026-04-15

* update sync-storage

## [4.0.0] - 2026-04-08

* support sync-storage

## [3.4.3] - 2026-03-18

* Last Cloud support, statusType

## [3.4.2] - 2026-02-24

* Last Cloud support

## [3.4.1] - 2026-02-30

* feat: TMS-37545: separation annotation of tags and labels.

## [3.4.0] - 2026-02-06

* Last Cloud support

## [3.3.0-TMS-5.6] - 2026-01-30

* TMS 5.6 support

## [3.2.6] - 2025-11-18

* fix: TMS-35774: fix the utils for escape html tags.

## [3.2.5] - 2025-10-30

* feat: TMS-35016: support for updating the test run name for all adapter modes.

## [3.2.4] - 2025-10-28

* Last Cloud support

## [3.2.4-TMS-5.5] - 2025-10-10

* TMS 5.5 support

## [3.2.3] - 2025-09-18

* Last Cloud support

## [3.2.2] - 2025-09-11

* Last Cloud support

## [3.2.1] - 2025-07-17

* Last Cloud support

## [3.2.0-TMS-5.4] - 2025-07-16

* TMS 5.4 support

## [3.1.3] - 2025-06-26

* Introduce html escaping

## [3.1.2] - 2025-06-18

* Introduce tests and documentation

## [3.1.1-TMS-5.3] - 2025-06-17

* TMS 5.3 support

## [3.1.0] - 2025-06-17

* some internal fixes, cloud support


## [3.0.0] - 2025-06-17

* new pub repo, new api-client

###  legacy pub: https://pub.dev/packages/adapters_flutter:

## [2.1.9] - 2024-07-23

### Fixed

- readme.

## [2.1.8] - 2024-07-17

### Fixed

- examples.
- revert teardown & teardown all support.

## [2.1.7] - 2024-07-15

### Changed

- migrated to universal_io.

## [2.1.6] - 2024-07-15

### Fixed

- docs.

## [2.1.5] - 2024-07-15

### Added

- docs.

## [2.1.4] - 2024-07-15

### Fixed

- examples.

## [2.1.3] - 2024-07-15

### Fixed

- examples.
- readme.

## [2.1.2] - 2024-07-15

### Fixed

- ignore dart_test.yaml.

## [2.1.1] - 2024-07-15

### Changed

- refactoring.

### Fixed

- examples readme.
- folders names warning.
- post processing action.

## [2.1.0] - 2024-07-14

### Added

- setup & teardown full support.

### Fixed

- test run not always completed.

## [2.0.4] - 2024-07-13

### Changed

- config validation.

### Fixed

- adapter mode 0.

## [2.0.3] - 2024-07-13

### Fixed

- packages versions.

## [2.0.2] - 2024-07-12

### Changed

- adapter manager's functions signatures.

### Fixed

- readme.

## [2.0.1] - 2024-07-12

### Changed

- test manager implementation.

### Fixed

- suite tags.

## [2.0.0] - 2024-07-10

### Added

- dart 3.0.0 support (flutter >=3.10.0).

## [1.9.0] - 2024-07-10

### Added

- log every validation error.
- step return value.

### Changed

- examples.
- readme.
- unit tests.

### Fixed

- api bug.

## [1.8.1] - 2024-07-09

### Changed

- api services refactoring.

### Fixed

- flutter actions.

## [1.8.0] - 2024-07-09

### Added

- tmsTestWidgets function.
- validation error log.

### Changed

- examples.
- readme.
- unit test.

## [1.7.1] - 2024-07-08

### Added

- readme examples.

### Fixed

- changelog.

## [1.7.0] - 2024-07-08

### Added

- readme requirements.
- test action.
- test examples.

### Fixed

- addLink & addLinks functions.
- check action.
- externalId resolver.
- test name.

## [1.6.1] - 2024-07-08

### Changed

- 'flutter_test' included in 'adapters_flutter' package.

### Fixed

- addLink & addLinks functions.
- check action.
- externalId resolver.
- test name.

## [1.6.0] - 2024-07-03

### Added

- setUpAll & setUp support.

## [1.5.0] - 2024-07-02

### Added

- automaticUpdationLinksToTestCases configuration parameter.

## [1.4.4] - 2024-07-01

### Fixed

- change publish action provider & skip tests.

## [1.4.3] - 2024-07-01

### Fixed

- change publish action provider.

## [1.4.2] - 2024-07-01

### Fixed

- change 'flutter' to 'dart' command in publish action.

## [1.4.1] - 2024-07-01

### Fixed

- publish action.

## [1.4.0] - 2024-07-01

### Added

- unit tests.

## [1.3.6] - 2024-07-01

### Added

- internal annotation.

## [1.3.5] - 2024-07-01

### Changed

- move sources to src folder.

## [1.3.4] - 2024-06-30

### Changed

- add modules privacy.

## [1.3.3] - 2024-06-30

### Changed

- disabled temp tests.

## [1.3.2] - 2024-06-30

### Fixed

- publisher version.

## [1.3.1] - 2024-06-30

### Fixed

- check action.
- publish action.

## [1.3.0] - 2024-06-30

### Added

- bool config parameters validation.
- isDebug config parameter.
- test arguments validation.
- testIt config parameter.

### Changed

- exception message format.
- link constructor signature.
- simplify config services.

### Fixed

- log message colors & line length.

## [1.2.0] - 2024-06-28

### Added

- cli args support.
- check github action.
- unit tests.

### Fixed

- unsafe types cast.
- adapter mode validation.

## [1.1.1] - 2024-06-27

### Fixed

- readme.

## [1.1.0] - 2024-06-27

### Changed

- make tmsTest sync.

### Fixed

- test result classname.

## [1.0.0] - 2024-06-26

### Changed

- public functions names.

### Fixed

- readme example.

## [0.1.0] - 2024-06-25

### Added

- child steps support

### Fixed

- http LinkType request body encode.
- labels argument name.

## [0.1.2] - 2024-06-24

### Fixed

- github publish action.

## [0.1.1] - 2024-06-24

### Changed

- github publish action.

## [0.1.0] - 2024-06-24

### Added

- addAttachmentAsync, addLinkAsync, AddMessageAsync public methods.
- test filtering for adapter mode 0.

### Changed

- downgrade environment sdk to 3.0.0.

### Fixed

- http requests failures.

## [0.0.1] - 2024-06-20

### Added

dart adapter base.  
