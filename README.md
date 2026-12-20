# Chicken Shooter

A Chicken Invaders–style 2D space shooter built with **Godot 4.8** while learning the engine.
Dodge falling eggs, shoot waves of chickens, and grab gifts that swap your weapon.

<!-- TODO: add a gameplay GIF at docs/gameplay.gif, then uncomment the line below -->
<!-- ![Gameplay](docs/gameplay.gif) -->

## Features
- Three weapon types (laser, plasma, spread) that you switch by collecting gifts
- Rocket special attack (3 per run)
- Several chicken types: normal, chick, astronaut, knight, ninja, and a boss
- Chickens drop eggs that the player must dodge
- Lives with temporary invincibility after a hit
- Data-driven design: enemies and weapons are defined as custom `Resource` types
  (`ChickenType`, `WeaponType`), so adding a new one means adding a `.tres` file

## Controls
| Action | Input |
|---|---|
| Move | Arrow keys |
| Shoot | Space (hold to fire) |
| Rocket | Right mouse button |

## Run it
1. Install [Godot 4.8](https://godotengine.org/download)
2. Clone the repo:
   ```bash
   git clone <repo-url>
   ```
3. Open `project.godot` in the Godot Project Manager
4. Press **F5** to play

## Project structure
```
main.*              main scene, gift spawning
player.*            player ship: movement, weapons, lives
chicken.* flock.*   enemies and their formation
bullet.* rocket.*   projectiles
egg.* gift.*        enemy projectile and weapon pickup
explosion.*         explosion effect
images/chickens/    chicken sprites and ChickenType resources
images/weapons/     weapon sprites and WeaponType resources
```

## Roadmap
- [x] Core loop: player, chickens, bullets, eggs, gifts
- [ ] Sound effects and music
- [ ] HUD, score, game over screen
- [ ] Levels, waves, and boss fight
- [ ] Two-player mode

## Credits
- Engine: [Godot](https://godotengine.org) (MIT)
- Art: SVG sprites generated with Claude (Anthropic) and used under Anthropic's terms
  of service. Game code, design, and integration are my own work.
