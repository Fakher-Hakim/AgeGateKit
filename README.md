# AgeGateKit

A small Swift package that asks the system for a person's age range **only where a law requires it**, and can cover your app for people under a minimum age.

It wraps Apple's [Declared Age Range](https://developer.apple.com/documentation/declaredagerange) API. No dependencies, no network calls, no analytics, no location.

- iOS 17+ and macOS 14+, built with Xcode 26.4 or later
- On systems without Apple's API it does nothing
- Dialog text built in for 35 languages

> This package is a tool, not legal advice. Whether a law applies to your app, and what it asks of you, is a question for a lawyer.

## Install

```swift
.package(url: "https://github.com/Fakher-Hakim/AgeGateKit", from: "1.0.0")
```

Then add the **Declared Age Range** capability to your app target (not to extensions). It sets this entitlement:

```xml
<key>com.apple.developer.declared-age-range</key>
<true/>
```

Without it the system does not answer, and the app stays open.

## Use

```swift
import AgeGateKit

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .ageGate(.block(under: .thirteen))
                .onAgeGate(
                    allowed: { wasBlocked in
                        if wasBlocked { analytics.enable() }
                        startSDKs()
                    },
                    blocked: { analytics.disable() })
        }
    }
}
```

`onAgeGate` starts your SDKs once the check is done, so nothing is collected from someone the app is about to cover. It waits at most 10 seconds.

To request the range without ever covering the app:

```swift
RootView().ageGate(.observe) { status in /* .shared(.under13), .declined, … */ }
```

SDKs that start before the first view can read `AgeGate.isBlocked` at any time.

### Options

| | |
|---|---|
| `policy` | `.block(under: .thirteen / .sixteen / .eighteen)` or `.observe` |
| `style` | Colours, fonts, SF Symbol, forced light or dark mode |
| `text` | Your own title and message |
| `appName` | The name used in the built-in text |
| `locale` | For apps with their own language setting |
| `onChange` | Called with each new status. Keep it out of analytics |

## What it does

| System's answer | `.block(under: .thirteen)` | `.observe` |
|---|---|---|
| Check not required, or system too old | Nothing | Nothing |
| Under 13 | Covers the app | Stays open |
| 13 or older | Nothing | Nothing |
| Declined, unknown or error | Stays open | Stays open |

- **Where:** the system decides, from the person's region and account. The range is never requested when it is not required.
- **When:** at launch. An answer or a refusal lasts 30 days; an error is retried at the next launch.
- **The dialog** gives information only: no button, no way to dismiss it. On iOS it covers sheets and alerts; on macOS it replaces the window's content.
- **A covered app** stays covered offline and is checked again at each launch and return to the app. It opens when the system reports an older age or no longer requires the check.
- **Stored on the device:** whether the app is covered, and the date of the last answer. The age range itself is never stored.

## Test

In debug builds, launch arguments replace the system's answer:

```
-AgeGateSimulate under13        # or teen, adult, declined, error, notRequired
-AgeGateSimulateDelay 20        # seconds before the answer arrives
```

For Apple's own scenarios, use a device: Settings > Developer > Sandbox Apple Account > Manage.

## Translations

The built-in text is machine-translated. Corrections are welcome in `Sources/AgeGateKit/AgeGateStrings.swift`.

## Licence

MIT
