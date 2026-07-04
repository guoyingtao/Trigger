# Migrating from v2 to v3

v3 keeps the same counting behavior and the same event ids, so the code changes
are small.

## Stored counters are NOT carried over

v3 uses a new JSON store and does not read the old v2 Core Data database. After
upgrading, every event starts counting from zero — so a "first run only" event
will fire once more for users coming from v2. If that matters for a given event,
gate it behind your own already-seen flag for one release, or ship the trigger
under a new id.

## API changes

### Initialization

```swift
// v2
let trigger = SwiftTrigger()   // was failable: SwiftTrigger()?

// v3
let trigger = SwiftTrigger.default          // shared instance
// or
let trigger = SwiftTrigger(storeURL: url)   // custom location
```

`init` no longer returns an optional, so remove any `if let` / `!` unwrapping.

### These still work unchanged

```swift
trigger.oneshotCheck("MyEvent") { /* ... */ }
trigger.monitor(event) { /* ... */ }
trigger.clearEvent(by: "MyEvent")
trigger.clearEvents(by: "a", "b")
trigger.clearEvents(by: ["a", "b"])
trigger.clearAll()
```

### `Event` parameter names

```swift
// v2
SwiftTrigger.Event(id: "e", targetRunningTimes: 5, repeatTimes: 3)

// v3 (old labels still compile with a deprecation warning)
SwiftTrigger.Event(id: "e", threshold: 5, repeatLimit: 3)
```

### Prefer the Bool-returning API

The closure forms remain, but `fire(...)` returning `Bool` is usually clearer:

```swift
if trigger.fireOnFirstRun("onboarding") {
    showOnboarding()
}
```

### Removed

- `TriggerConfig` and setting a global storage folder — pass `folderName:` or
  `storeURL:` to `init` instead.
- v1-era methods: `firstRunCheck(byEventId:action:)`, `check(byEventId:...)`,
  `clear(forEvent:)`, `clear(byEventIdList:)`, and related aliases.

## Behavior note

Reusing an event id with **different** `threshold`/`repeatLimit` now resets that
counter and adopts the new definition. In v2 the originally stored definition
silently took precedence. If you relied on the old behavior, use distinct ids.
