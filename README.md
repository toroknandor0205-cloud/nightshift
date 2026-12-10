# NIGHTSHIFT

**Night-shift delivery driver in the fictional city of Greyford.**

Single-player · Offline · Android · Godot 4.3 · GDScript

You start at 22:00 with a modest sedan, a limited amount of cash, and a list of deliveries. Drive carefully through the district, complete jobs, keep the vehicle running, and build a quiet night routine.

---

## Status (v0.1.0)

This repository contains a functional foundation for NIGHTSHIFT:

- Godot 4.3 project configured for Mobile renderer and Android landscape
- Modular architecture (core, vehicle, missions, economy, save, audio, world, ui)
- Original vehicle controller using `VehicleBody3D` + four `VehicleWheel3D`
- Touch + keyboard driving input
- Compact procedural Greyford district (roads, buildings, street lights, delivery zones, depot, fuel station, garage)
- Five original delivery missions with rewards and economy
- Local JSON save/load with versioning and backup
- Main menu, HUD, pause menu skeleton
- GitHub Actions workflow that installs Godot + Android SDK and exports a debug APK

**Not yet polished / still early:**

- Placeholder geometry (box buildings) instead of authored modular architecture assets
- No custom 3D vehicle mesh (procedural boxes + wheels)
- Minimal audio (system is present; assets can be added without code changes)
- Settings UI incomplete
- No signed release APK (debug only; release signing documented for Secrets)
- Limited physical device testing (CI export only)

Quality and correctness of systems take priority over visual density. Further art, lighting refinement, and control tuning are the next development steps.

---

## Requirements

- Godot **4.3** (or compatible 4.x with Mobile renderer)
- For local Android export: Android SDK command-line tools + platform 34 + build-tools
- For CI: no local SDK required; the workflow installs everything

---

## Running locally

1. Open the project folder in Godot 4.3.
2. Main scene: `scenes/main/main_menu.tscn`
3. Desktop testing: WASD / arrows for drive, Space handbrake, Esc pause.
4. Android: create or use the existing **Android** export preset, then:

```bash
godot --headless --path . --export-debug "Android" build/NIGHTSHIFT.apk
```

---

## GitHub Actions

Workflow: `.github/workflows/android.yml`

- Checks out the repo
- Installs Java 17, Godot 4.3, export templates, Android SDK
- Validates project files
- Exports debug APK
- Uploads `nightshift-android-debug` artifact

**Release signing (later):** add GitHub Secrets for keystore and configure the preset / workflow to use them. Do not commit private keys.

---

## Architecture

```
res://
  project.godot
  scenes/main/          main_menu, game session
  scenes/world/         Greyford district
  scenes/vehicle/       player vehicle
  scripts/core/         GameState, GameSession
  scripts/vehicle/      physics + camera
  scripts/missions/     delivery definitions + flow
  scripts/economy/      money, fuel, repairs, upgrades
  scripts/save/         JSON save with versioning
  scripts/audio/        volume buses + placeholders
  scripts/ui/           menus, touch controls
  scripts/world/        city builder
  resources/            future data resources
  assets/               models, materials, audio, icons
```

Autoloads: `GameState`, `SaveManager`, `AudioManager`, `Economy`, `MissionManager`.

---

## Controls (Android)

| Zone   | Action              |
|--------|---------------------|
| Left   | Steer left / right  |
| Right  | Accel / Brake / Handbrake |
| Top    | Pause               |

Multitouch is required; simultaneous steer + throttle is supported.

---

## Design notes

- Atmosphere over spectacle: restrained street lighting, cool ambient, warm lamps, readable roads.
- No mandatory network, no accounts, no external asset downloads at runtime.
- Economy has an emergency recovery path so the player cannot soft-lock.
- All gameplay systems are offline and deterministic.

---

## No PC? (phone-only)

You do **not** need a PC to **play** the game once an APK is built.

You **do** need either:
1. A PC once (or a friend/cloud) to open the project in Godot and export, **or**
2. This repo’s **GitHub Actions** workflow — it builds the APK in the cloud. After a successful run, download the APK artifact from the Actions tab on your phone and install it.

Godot 4.3 is required for this project’s scripts and Mobile renderer. The **game** runs on Android; the **editor** does not run on phone.

---

## License

Original project. Do not use real-world vehicle logos or copyrighted audio. Generated placeholder geometry and code are part of this repository.
