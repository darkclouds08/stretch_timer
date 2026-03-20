# Stretch Timer

A dead-simple timer that beeps at you so you actually hold your stretches instead of cheating.

## What it does

You stretch. It counts. It beeps. You switch. Repeat forever until your body stops hating you.

- **Stretch phase** (green) — hold that pose, the ring is watching
- **Switch phase** (orange + beeps) — time to move, go go go
- Runs indefinitely — because some days you're stiff and some days you're *really* stiff

## Settings

Tap the tune icon to configure:

| Setting | Default | What it means |
|---------|---------|--------------|
| Stretch time | 10s | How long you hold each stretch |
| Switch time | 3s | How long the beep window lasts before next stretch |

Settings persist — set once, stretch forever.

## Design

Dark, minimal, OLED-friendly. Green when stretching, orange when switching. Big numbers you can read from the floor while pretending to touch your toes.

Screen stays awake so you don't have to tap your phone mid-pigeon-pose.

## Build it yourself

```bash
flutter build apk --release
```

APK lands at `build/app/outputs/flutter-apk/app-release.apk`

## Stack

Flutter + `audioplayers` + `wakelock_plus` + `shared_preferences`. That's it. No bloat.

```
lib/
  main.dart                    # App entry, dark theme
  screens/
    timer_screen.dart          # Circular progress timer
    settings_screen.dart       # Fill-in-the-blank config
assets/
  beep.wav                     # 880Hz "move it" tone
```
