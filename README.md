# GDController

Play Geometry Dash on iOS with a Bluetooth controller (DualShock 4, DualSense, Xbox, etc.).

Any face button, bumper, or trigger acts as a tap. Built for GD 2.208, but it uses no hardcoded offsets, so it should survive updates.

## Install
1. Go to the Actions tab and open the latest run.
2. Download the `GDController` artifact and unzip it.
3. In LiveContainer, import `GDController.dylib` in the Tweaks tab.
4. Enable it for Geometry Dash and launch.
5. Pair your controller in iOS Bluetooth settings first.

## Notes
- Menus still need the touchscreen.
- Only works in apps you enable it for.
- You need your own copy of the game. No game files are included.

## Build
Pushing to the repo triggers the GitHub Actions workflow, which compiles the dylib.