# KroN Fruits 1.3.0 — Stats and sea progression

KroN Fruits is a 3D third-person mobile island RPG inspired by the progression, fruit powers, quests and boss fights of Blox Fruits. It is an original game, not an official Blox Fruits product.

## Game features

- Four connected islands: the starting island, merchant market, crystal jungle and volcano.
- Block-style R6-inspired hero and named enemies with distinct outfits, rounded heads, movement and attack animations.
- Enemies have visible names and levels: Beach Thug (Lv. 1), Market Raider (Lv. 3), Jungle Bandit (Lv. 6), and Lava Brute (Lv. 10).
- Enemies carry wooden bats. Every defeated enemy has a 5% chance to drop a wooden bat that can be picked up; owning a bat increases melee damage.
- Level 10 volcano boss: Magma Admiral, with 850 HP, stronger attacks, oversized model, persistent defeat state and a reward of 500 bonus XP and 1000 coins.
- Health and stamina bars, stamina regeneration, and a dodge dash that consumes stamina and briefly protects the player.
- Basic attacks and fruit skills also consume stamina.
- Three kill quests with coin and XP rewards, saved per local profile.
- Five collectible fruits: EMBER, FROST, THUNDER, VINE and TIDE, each with five mastery-gated skills and visual effects.
- Merchant shop with healing potions and a random fruit roll.
- Three local save profiles, automatic saving and manual save from the pause menu.
- Player level, XP, coins, health, stamina, bat ownership, quest progress, fruit inventory and mastery are saved per profile.
- Android ARM64 export with immersive fullscreen mode and persistent signing configuration.

**Server note:** the three server choices are separate local save profiles. They are not online multiplayer servers.

## Touch controls

- Left side: drag the virtual joystick to move in any direction.
- Right side: drag to rotate the camera; swipe directions are not inverted.
- Pause icon: pause the game.
- УДАР: melee attack (uses stamina; bat increases damage).
- РЫВОК: quick dodge dash (uses stamina and briefly grants invulnerability).
- СПОСОБНОСТЬ: use the selected fruit skill (uses stamina).
- НАВЫК: switch the selected skill.
- 🍎: switch between fruits owned.
- Quest button: accept a quest or claim its reward.
- Near the merchant: buy a healing potion or roll a random fruit.

## Android build

1. Open Actions in this repository.
2. Select the latest successful Android APK workflow run.
3. Download the KroN-Fruits-Android16 artifact.
4. Extract the ZIP archive to obtain KroN-Fruits.apk.

The workflow exports a signed APK. Upgrading an existing installation requires the same signing key and package ID (com.kron.fruits); do not change either between updates.

Progress is saved automatically and can also be saved manually from the pause menu.


## Three Seas expansion (1.2.0)

- Expanded ocean and world bounds for three distinct sea regions.
- Added a golden Second Sea island with harbor and lighthouse (level 15 enemy region).
- Added a cold Third Sea island with citadel and glowing crystals (level 30 enemy region).
- Added walkable diagonal bridges connecting the new islands to the existing archipelago.
- New enemies: Desert Guard (level 15) and Ice Admiral (level 30).


## Character stats and sea progression (1.3.0)

- Every level grants 3 spendable stat points.
- Upgrade Melee, Defense, Sword/Bat, and Fruit damage independently; Defense also reduces incoming damage and adds health.
- Second Sea is locked until level 700; Third Sea is locked until level 1500. Attempts to enter early return the player to the starting island.
- Added named NPCs for the First, Second, and Third Seas and expanded enemy variants.
- High-level enemies have bounded health and damage scaling so level 700/1500 areas remain playable.


## Fruit rarity update (1.4.0)

- Fruit gacha now uses weighted drop chances: Ember 40%, Frost 30%, Thunder 18%, Vine 9%, Tide 3%.
- Fruits display rarity tier, mastery, selected skill, and inventory quantity.
- Duplicate fruit rolls increase the owned quantity while retaining the fruit's mastery progression.
