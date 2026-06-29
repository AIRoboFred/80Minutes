# 80 Minutes — Product Spec v0.1

## Concept
A lightweight iOS app that nudges users to walk for **5 minutes every 30 minutes** of sitting, targeting optimal health and preventing sedentary behaviour. The name "80 Minutes" reflects the 80 minutes of walking a day this habit produces across a standard waking window (roughly 16 active hours × 2 nudges/hour × 5 min = 80–90 min).

---

## Core Features

### 1. Smart Walk Reminders
- Configurable reminder interval (default: every 30 min)
- Configurable walk duration (default: 5 min)
- Local notifications with actionable buttons: **Start Walk**, **Snooze 10 min**, **Skip**
- Critical alerts option for Do Not Disturb bypass (optional, user-controlled)

### 2. Walk Timer
- Full-screen countdown timer shown when a walk session starts
- Haptic + audio cue at start and completion
- Background timer continues if app is backgrounded
- Celebratory completion screen

### 3. Daily Progress
- Ring / progress indicator showing walks completed vs. goal
- Daily walk streak counter
- Simple summary: walks done, total minutes walked today

### 4. Smart Scheduling
- Active Hours configuration (e.g. 08:00–22:00) — no reminders outside this window
- Auto-pause detection: if device is already in motion (CoreMotion pedometer), skip or delay the reminder
- Weekend / weekday schedule toggle

### 5. Health Integration
- HealthKit write: log walking workouts for each completed walk session
- HealthKit read: step count displayed on dashboard

### 6. Streak & Motivation
- Daily streak (consecutive days hitting the walk goal)
- Weekly summary notification (Sunday evening)
- Gentle encouragement copy — no guilt, no shame

### 7. Settings & Personalisation
- App name / display name changeable in settings (placeholder: "80 Minutes")
- Reminder interval (15 / 30 / 45 / 60 min)
- Walk duration (3 / 5 / 10 min)
- Active hours range picker
- Notification style (banner / alert)
- Haptic feedback toggle
- Appearance: system / light / dark

### 8. Onboarding
- 3-screen onboarding: concept → permissions → schedule setup
- Requests notification and HealthKit permissions inline

---

## Technical Architecture

### Stack
- **Language:** Swift 5.10+
- **UI:** SwiftUI
- **Minimum deployment:** iOS 17.0
- **Data persistence:** SwiftData (local)
- **Notifications:** UserNotifications framework
- **Motion detection:** CoreMotion
- **Health:** HealthKit

### Project Structure
```
80Minutes/
├── Sources/
│   ├── App/              # App entry point, AppDelegate shim
│   ├── Models/           # SwiftData models (WalkSession, DailyRecord, AppSettings)
│   ├── ViewModels/       # ObservableObject view models
│   ├── Views/            # SwiftUI views (Onboarding, Home, Timer, History, Settings)
│   ├── Services/         # NotificationService, HealthKitService, MotionService, TimerService
│   └── Utilities/        # Extensions, constants, theme
├── Resources/            # Assets, Info.plist, Localizable.strings
└── docs/                 # Spec, ADRs
```

### Key Design Decisions
- **SwiftData** over CoreData for simpler model definition; easy migration path
- **No backend** in v1 — fully local, privacy-first
- **App name** is a single constant (`AppConstants.appName`) so rebranding is a one-liner
- Notification scheduling rebuilt on every app foreground to handle schedule changes cleanly

---

## v1 Scope (MVP)
- [x] Spec defined
- [ ] Project scaffold
- [ ] Onboarding flow (3 screens)
- [ ] Home dashboard (progress ring, next walk time, streak)
- [ ] Walk timer screen
- [ ] Local notification scheduling
- [ ] HealthKit workout logging
- [ ] Settings screen
- [ ] Basic streak tracking

## Future (v2+)
- Apple Watch companion app
- Widget (Live Activity during walk)
- Social / accountability partner sharing
- iCloud sync across devices
- Siri Shortcuts integration
