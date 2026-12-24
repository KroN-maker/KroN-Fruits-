# KroN Fruits 1.0.0

KroN Fruits is a 3D third-person mobile action-adventure built with Godot 4.4 and designed for Android.

## Version 1.0

- Four connected islands: the starting island, merchant market, crystal jungle and volcano.
- Block-style hero and enemies with movement, attack, hit and defeat animations.
- Responsive virtual joystick on the left; drag on the right half of the screen to rotate the camera.
- Non-inverted camera controls: dragging right/down turns the view right/down.
- Melee combat, enemy encounters near the active player, respawning enemies and character respawn.
- Five collectible fruits: EMBER, FROST, THUNDER, VINE and TIDE, each with five mastery-gated skills and visual effects.
- Merchant shop with healing potions and a random fruit roll.
- Three local save profiles, automatic saving and manual save from the pause menu.
- Player level, XP, coins, health, position, fruit inventory and mastery are saved per profile.
- Android ARM64 export with immersive fullscreen mode and persistent signing configuration.

**Server note:** the three server choices are separate local save profiles. They are not online multiplayer servers.

## Android build

1. Open Actions in this repository.
2. Select the latest successful Android APK workflow run.
3. Download the KroN-Fruits-Android16 artifact.
4. Extract the ZIP archive to obtain KroN-Fruits.apk.

The workflow exports a signed APK. Upgrading an existing installation requires the same signing key and package ID (com.kron.fruits); do not change either between updates.

## Touch controls

- Left side: drag the virtual joystick to move in any direction.
- Right side: drag to rotate the camera; swipe directions are not inverted.
- Pause icon: pause the game.
- УДАР: melee attack.
- СПОСОБНОСТЬ: use the selected fruit skill.
- НАВЫК: switch the selected skill.
- 🍎: switch between fruits owned.
- Near the merchant: buy a healing potion or roll a random fruit.

Progress is saved automatically and can also be saved manually from the pause menu.
