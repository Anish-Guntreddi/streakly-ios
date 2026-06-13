# Streakly iOS

![Swift 6](https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white) ![iOS 18+](https://img.shields.io/badge/iOS-18%2B-000000?logo=apple&logoColor=white) ![Xcode 26](https://img.shields.io/badge/Xcode-26-1575F9?logo=xcode&logoColor=white) ![Tests](https://img.shields.io/badge/tests-20%20passing-3FB950) ![SwiftUI](https://img.shields.io/badge/SwiftUI-blue)

Habit tracking with streaks, a GitHub-style heatmap, daily review, and interactive
home-/lock-screen widgets. Fully offline.

## Screenshots

| Today | Streak + heatmap | Daily review | Stats |
|---|---|---|---|
| <img src="screenshots/01-today.png" width="200" alt="Today"> | <img src="screenshots/02-habit-detail.png" width="200" alt="Streak + heatmap"> | <img src="screenshots/03-review.png" width="200" alt="Daily review"> | <img src="screenshots/04-stats.png" width="200" alt="Stats"> |

## Features
- Habits with custom icon/color, optional grace day, optional daily reminder
- Streak engine with explicit, tested grace rules (current + longest + completion rate)
- GitHub-style 16-week heatmap per habit
- Card-based daily review flow with animated transitions
- Swift Charts stats: per-habit streak bars + weekly completion rate
- Interactive WidgetKit widgets (systemSmall/Medium + lock-screen accessories):
  tap to complete via App Intents, data shared through an App Group SwiftData store
- Polished completion animation (spring + symbol effect + haptics)

## Stack
Swift 6 (default MainActor isolation) · SwiftUI · SwiftData · Swift Charts ·
WidgetKit · App Intents · UserNotifications. iOS 18.0+, no third-party deps.

## Streak semantics (the tested contract)
- A streak counts completed days, walking back from today.
- An incomplete *today* never breaks a streak (you still have time) and costs no grace.
- `allowedGapDays` (0 or 1 in the UI) bridges up to N consecutive missed days between
  completed days; bridged days don't add length; grace resets after each completed day.

## Build & run
```sh
cd Streakly
xcodegen generate
xcodebuild -project Streakly.xcodeproj -scheme Streakly \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
open Streakly.xcodeproj
```
First launch seeds 5 habits with 12 weeks of deterministic history.

## Verification
- 20 unit tests (streak edge cases: gaps, grace, duplicates, boundaries; toggle service)
- 2 XCUITest smoke tests (tabs render seeded data; detail shows streak)
- SMOKE.md manual checklist (widget gallery, App Intent toggle, lock screen, reminders)
