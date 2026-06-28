# ⏱️ Time Budget

A personal Android app built with Flutter to manage how much time I spend on daily activities — content creation, web dev, DSA, academics, and more.

The problem it solves: I'd spend 2 hours on content creation when I only wanted 1. This app lets me set a daily time budget for each activity, run a countdown timer, and stay accountable — right from my home screen widget.

---

## 📱 Screenshots

<img width="250" alt="App Screenshot" src="https://github.com/user-attachments/assets/ea54f914-9241-4df6-85be-ccab9db68ded" />


---

## ✨ Features

- **Daily time budgets** — Set how long each activity should take per day (e.g. DSA: 1h, Content: 1h, Web Dev: 2h)
- **One timer at a time** — Starting one activity automatically pauses any other running timer
- **Overtime mode** — When budget hits zero, timer goes red and keeps counting so you see exactly how much you overran
- **Daily auto-reset** — All timers reset to full budget every day at midnight
- **Persistent notifications** — Sticky notification shows the active timer with Pause and Stop buttons that actually work
- **Android home screen widget** — Two modes:
  - **Active timer view** — Shows running activity with live countdown + Pause/Stop buttons
  - **Activity list view** — Shows all activities with remaining time and a Play button for each
- **Live widget countdown** — Widget ticks every second while a timer is running
- **Dark UI** — Clean dark theme with color-coded activity cards
- **Drag to reorder** — Rearrange activities in any order
- **Long press actions** — Reset, edit, or delete any activity

---

## 🏗️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State management | Provider (`ChangeNotifier`) |
| Local storage | `shared_preferences` |
| Notifications | `flutter_local_notifications` |
| Android widget | Native Kotlin (`AppWidgetProvider`) |
| Widget ↔ Flutter bridge | `MethodChannel` + `SharedPreferences` |
| Unique IDs | `uuid` |

---

## 📁 Project Structure

```
lib/
├── main.dart                        # Entry point, Provider setup
├── models/
│   └── activity.dart                # Activity data model
├── controllers/
│   └── timer_controller.dart        # All timer logic + state
├── services/
│   ├── storage_service.dart         # SharedPreferences persistence
│   ├── notification_service.dart    # Sticky notification + overtime alert
│   └── widget_service.dart          # Android widget data bridge
├── screens/
│   └── home_screen.dart             # Main screen
├── widgets/
│   ├── activity_card.dart           # Timer card with play/pause
│   ├── activity_form.dart           # Add/Edit bottom sheet
│   └── daily_summary.dart           # Daily budget overview header
└── theme/
    └── app_theme.dart               # Colors, typography, design tokens

android/app/src/main/
├── kotlin/com/example/time_budget/
│   ├── MainActivity.kt              # Flutter entry + MethodChannel setup
│   ├── TimeBudgetWidgetProvider.kt  # Home screen widget (2 modes)
│   ├── TimerActionReceiver.kt       # Handles notification + widget button taps
│   └── WidgetUpdateService.kt       # Service that ticks widget every second
└── res/
    ├── layout/
    │   ├── widget_active.xml         # Active timer widget layout
    │   └── widget_list.xml           # Activity list widget layout
    ├── drawable/
    │   ├── widget_background.xml
    │   ├── btn_background_purple.xml
    │   ├── btn_background_red.xml
    │   └── row_background.xml
    └── xml/
        └── time_budget_widget_info.xml
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Android Studio with Android SDK
- A physical Android device or emulator (API 21+)

### Setup

**1. Clone the repo**
```bash
git clone https://github.com/yourusername/time_budget.git
cd time_budget
```

**2. Install dependencies**
```bash
flutter pub get
```

**3. Run the app**
```bash
flutter run
```

### Adding the home screen widget

1. Long press your Android home screen
2. Tap **Widgets**
3. Find **Time Budget**
4. Drag it onto your home screen
5. Open the app and create your activities — they'll appear in the widget instantly

---

## ⚙️ How It Works

### Timer logic
`TimerController` runs a `dart:async Timer` that ticks every second. Only one activity can have `isRunning = true` at a time — toggling one pauses all others. When `remainingSeconds` crosses 0, `isOvertime` flips to `true` and an alert notification fires once.

### Notification actions
Notification Pause/Stop buttons send a broadcast to `TimerActionReceiver.kt`. If the Flutter engine is cached (app open or in background), it calls the Dart `MethodChannel` handler directly. If the app is fully closed, it mutates `SharedPreferences` directly so the widget still reflects the correct state.

### Widget live countdown
When a timer starts, Flutter calls `startWidgetService` via `MethodChannel`. `WidgetUpdateService` starts and ticks every second, re-reading `SharedPreferences` and redrawing the widget via `AppWidgetManager`. When the timer stops, `stopWidgetService` is called and the service shuts down.

### Widget ↔ Flutter data bridge
Flutter writes activity data to `SharedPreferences` (automatically stored under the `FlutterSharedPreferences` file with a `flutter.` key prefix). Kotlin reads from the same file using the same prefix. No third-party bridge package needed.

### Daily reset
Each activity stores `lastResetDate`. On app start and every midnight tick, the controller compares each activity's reset date against today. If different, `remainingSeconds` is restored to `budgetSeconds`.

---

## 📦 Dependencies

```yaml
dependencies:
  flutter_local_notifications: ^17.0.0  # Sticky timer notification
  shared_preferences: ^2.2.2            # Local storage + widget data bridge
  provider: ^6.1.2                       # State management
  uuid: ^4.3.3                           # Unique activity IDs
```

---

## 🔧 Android Permissions

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

---

## 🛠️ Build Notes

- Requires `isCoreLibraryDesugaringEnabled = true` in `app/build.gradle.kts` for `flutter_local_notifications`
- Minimum SDK: API 21 (Android 5.0)
- Target SDK: API 34
- Built and tested on a real Android device

---

## 🗺️ Roadmap

- [ ] iOS support
- [ ] Weekly stats / history view
- [ ] Custom notification sound when overtime starts
- [ ] Google Calendar integration
- [ ] Lock screen widget

---

## 🙋 Why I built this

I kept losing track of time on low-priority work like scrolling reels or over-investing in content creation. I wanted something that sits on my home screen, shows exactly how much time I have left for each thing, and doesn't let me ignore it. So I built it myself.

---

## 📄 License

This is a personal project. Feel free to use it for inspiration, but please don't publish it as your own.
