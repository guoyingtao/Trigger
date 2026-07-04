<p align="center">
  <img src="logo.png" height="100" max-width="90%" alt="Swift Trigger" />
</p>

<p align="center">
<img src="https://img.shields.io/badge/Swift-5.9%2B-orange.svg" alt="Swift 5.9+ badge" />
<img src="https://img.shields.io/badge/platforms-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20watchOS%20%7C%20visionOS-lightgrey.svg" alt="platforms badge" />
<img src="https://img.shields.io/badge/SPM-supported-brightgreen.svg" alt="SPM supported badge" />
<img src="https://img.shields.io/badge/license-MIT-black.svg" alt="license MIT badge" />
</p>

# SwiftTrigger

SwiftTrigger fires an action based on how many times an event has run:

- the **first** run
- the **Nth** run
- **every Nth** run
- **every Nth** run, for a limited number of cycles

Typical uses: showing onboarding once, asking for a rating every few launches, nudging a user periodically but not forever.

## What's new in v3

- **No dependencies.** Counters are stored in a small JSON file — Core Data is gone.
- **All Apple platforms**: iOS, macOS, tvOS, watchOS, visionOS.
- **Swift 6 ready.** The API is `Sendable` and thread-safe; call it from anywhere.
- **Returns `Bool`.** `fire(...)` reports whether the trigger fired, so you can use it in a condition — the closure form is still available.

See [MIGRATION.md](MIGRATION.md) if you are upgrading from v2.

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/guoyingtao/Trigger.git", from: "3.0.0")
]
```

Or in Xcode: **File ▸ Add Package Dependencies…** and paste the URL.

### CocoaPods

```ruby
pod 'SwiftTrigger', '~> 3.0'
```

## Usage

Use the shared instance for app-wide counting:

```swift
import SwiftTrigger

let trigger = SwiftTrigger.default
```

### First run only

```swift
if trigger.fireOnFirstRun("onboarding") {
    showOnboarding()
}
```

### The Nth run only

```swift
if trigger.fire("survey", on: 10) {   // fires on exactly the 10th run
    showSurvey()
}
```

### Every Nth run, forever

```swift
if trigger.fire("rating", every: 5) { // 5th, 10th, 15th, …
    requestReview()
}
```

### Every Nth run, limited to M cycles

```swift
if trigger.fire("tip", every: 3, upTo: 4) { // fires at most 4 times
    showTip()
}
```

### Full control with `Event`

```swift
let event = SwiftTrigger.Event(id: "promo", threshold: 7, repeatLimit: 2)
if trigger.fire(event) { showPromo() }
```

### Closure style

```swift
trigger.monitor(event) { showPromo() }
trigger.oneshotCheck("onboarding") { showOnboarding() }
```

### Resetting

```swift
trigger.clearEvent(by: "onboarding")
trigger.clearEvents(by: "a", "b")
trigger.clearEvents(by: ["a", "b"])
trigger.clearAll()
```

## Storage

Counters live in a JSON file at `Application Support/SwiftTrigger/events.json`. To use a
different location (or to isolate state in tests), create your own instance:

```swift
let trigger = SwiftTrigger(storeURL: myURL)
// or just change the folder name:
let trigger = SwiftTrigger(folderName: "MyAppTriggers")
```

## Requirements

- Swift 5.9+
- iOS 13+ / macOS 10.15+ / tvOS 13+ / watchOS 6+ / visionOS 1+

## License

SwiftTrigger is available under the MIT license. See [LICENSE](LICENSE).
