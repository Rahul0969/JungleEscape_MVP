# Jungle Escape — playable MVP

An original, asset-free 3D endless-runner prototype built with Godot 4. It takes broad genre inspiration from lane-based endless runners, but uses original code, primitive-generated visuals, a new working title, and no Temple Run assets or source code.

## Current MVP features

- Three-lane forward running
- Keyboard controls: A/D or Left/Right to change lanes
- Jump: W, Up, or Space
- Slide: S or Down
- Touch swipe controls on Android
- Mouse swipe controls for desktop testing
- Procedurally placed obstacle patterns and coin trails
- Increasing run speed
- Distance, coin and score HUD
- Collision and game-over/restart loop
- Simple generated jungle scenery

## Requirements

- Godot 4.2 or later (Godot 4.x recommended)
- For Android export: Godot Android export templates, Android SDK, Java/JDK configured in Godot Editor settings

No external assets or paid APIs are required.

## Run on Windows

1. Install Godot 4.x from https://godotengine.org/download/
2. Extract this project folder.
3. Open Godot Project Manager.
4. Select **Import** and choose this folder's `project.godot`.
5. Open the project and press F6 or F5.

## Android export

1. Install Android Studio / Android SDK and a compatible JDK.
2. In Godot, open **Editor > Editor Settings > Export > Android** and configure the SDK/JDK paths.
3. Install matching export templates from **Editor > Manage Export Templates**.
4. Open **Project > Export**, add an Android preset, and configure its package name (for example `com.yourstudio.jungleescape`).
5. For a local test build, export a debug APK and install it on your own Android device.
6. For Play Store distribution, configure a release keystore, signing, app icon, privacy disclosures, age rating and store listing. Do not publish a debug APK.

Godot export documentation: https://docs.godotengine.org/en/stable/tutorials/export/

## MVP limitations (known)

This is a first playable prototype, not yet a polished commercial release:
- Visuals are generated from simple 3D primitives; there are no character animations or authored environment models.
- Obstacle patterns are simple and need balancing.
- Collision is prototype logic rather than a full physics/collision system.
- No save file, settings, sound, tutorial, pause menu, or store integration yet.
- Mobile aspect ratios, performance and touch feel still need device testing.
- A real release needs original art/audio, accessibility, QA, privacy review and platform compliance.

## Clean-room / IP note

Temple Run 2 is a design reference only. This project does not include its source code, extracted assets, characters, name, branding, maps, sounds, or proprietary data. Before commercial release, review all third-party asset and engine licenses and obtain legal advice where needed.
