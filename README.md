# KroN Fruits

KroN Fruits is a 3D third-person mobile action-adventure prototype built with Godot 4.4.

## Rebuilt core

- Procedurally generated tropical island, sandy coast, grass clearing, temple, palms and rocks.
- Third-person player with keyboard and on-screen hold-to-move controls.
- Chasing enemies that attack at close range.
- Basic melee attack and area-of-effect Ember ability.
- Enemy respawns, health, XP, coins, leveling and respawn.
- Android export configured for ARM64 and the Godot Compatibility renderer.

## Android build

1. Open Actions in this repository.
2. Select Android APK and open the latest successful run.
3. Download the KroN-Fruits-Android16 artifact.
4. Extract the artifact ZIP to obtain KroN-Fruits.apk.

The workflow exports a debug-signed APK for direct testing. A release build should use a stable private signing key stored in GitHub Actions secrets; never commit a keystore or password.

## Controls

- Keyboard: WASD or arrow keys.
- Touch: hold the four directional buttons.
- УДАР: short-range melee attack.
- EMBER: area fire attack with a five-second cooldown.

This is a playable foundation, not a finished large-scale online game. Multiplayer, quests, inventory, persistent saves, and additional fruit powers are future features.
