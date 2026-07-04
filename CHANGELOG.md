# Changelog

## 3.0.0

A ground-up rewrite. The counting behavior is unchanged, but storage, packaging,
and the API surface are modernized.

### Added
- Swift Package Manager support (now the primary distribution channel).
- All Apple platforms: iOS, macOS, tvOS, watchOS, visionOS.
- `fire(...)` methods that return `Bool`, plus convenience overloads
  `fireOnFirstRun(_:)`, `fire(_:on:)`, `fire(_:every:)`, `fire(_:every:upTo:)`.
- `SwiftTrigger.default` shared instance and `init(storeURL:)` / `init(folderName:)`
  for custom or test-isolated storage.
- `currentCount(for:)` to inspect progress within the current cycle.
- Privacy manifest (`PrivacyInfo.xcprivacy`).
- GitHub Actions CI.

### Changed
- **Storage is now a JSON file** in Application Support — Core Data and the
  `.xcdatamodeld` model are gone. No dependency beyond Foundation.
- The type is `Sendable` and thread-safe; internal state is lock-protected.
- `Event` parameters renamed: `targetRunningTimes` → `threshold`,
  `repeatTimes` → `repeatLimit`. The old labels remain as deprecated shims.
- Redefining an event id with different parameters now resets its counter and
  adopts the new definition (previously the old definition silently won).
- Minimum versions raised to iOS 13 / macOS 10.15 / tvOS 13 / watchOS 6 / visionOS 1.
- CI moved from Travis to GitHub Actions.

### Removed
- The failable initializer `init?()` — `init` no longer fails; load errors fall
  back to empty state and are logged.
- v1-era deprecated methods (`firstRunCheck`, `check(byEventId:)`, `clear(forEvent:)`,
  and the other pre-v2 aliases).
- The bundled example Xcode project and the Travis config.

### Migration
See [MIGRATION.md](MIGRATION.md).
