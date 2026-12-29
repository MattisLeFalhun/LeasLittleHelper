# Lea's Little Helper

A Flutter app to log work times, with love messages and hearts rain animations.

## Install on Phone

1. Connect your phone via USB
2. Enable USB debugging in Developer Options
3. Run:

```bash
flutter run --release
```

Or to install without keeping the terminal attached:

```bash
flutter install --release
```

## Troubleshooting

If `flutter devices` hangs, restart ADB:

```bash
adb kill-server && adb start-server
```
