# TapDrag

Tap, then touch again and slide to drag on a Mac trackpad. The drag is released as soon as you lift your finger, without the delay of the built-in macOS dragging setting.

## Features

- Tap-and-drag windows by their title bar
- Immediate release when you lift your finger
- Adjustable hold time to prevent accidental drags (for example, of browser tabs)
- Menu bar icon with presets and a custom value (0–1000 ms, default 120 ms)

## Requirements

- Xcode Command Line Tools: `xcode-select --install`
- Accessibility permission

## Install

1. Download and open `TapDrag.dmg` and drag **TapDrag** into **Applications**.
2. In **System Settings > Accessibility > Pointer Control > Trackpad Options**, turn off **Use trackpad for dragging**. Keep tap to click on.
3. Open TapDrag and allow it under **Privacy & Security > System & App Protection Override**, click **Allow System & App Protection Override** in the bottom left corner and press **OK** to everything, then open it again. If it isn’t listed, click **+** and add it from `~/Applications`.
4. Optional: add it under **General > Login Items** to start it at login.

## Usage
Double-tap, rest your finger for the hold time (you can customize it for your liking or turn it off), then slide.

Click the hand icon in the menu bar to change **Hold Time** or quit.

## Known limitations

- Dragging apps and aliases on the desktop may not work if you slide soon after the first tap.
- It uses Apple's private `MultitouchSupport` framework, so a macOS update could break it.
- You may need to restart it after sleep or after connecting another trackpad.
- The app is not notarized. On another Mac, you may need to allow it under Privacy & Security → Open Anyway.

## Uninstall

Quit TapDrag from the menu bar, remove it from **Login Items** and **System & App Protection Override**, and delete it from Applications.
