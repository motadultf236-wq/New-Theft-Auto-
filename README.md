# New Theft Auto

An original, small-scale urban driving and exploration prototype made for **Godot 4.8**. The project is self-contained and uses procedurally assembled geometry rather than third-party game assets.

## Run

Open this folder in Godot 4.8 and run `main.tscn` (or press **F6** with the main scene selected). No external assets or plugins are required.

## Controls

| Input | Action |
| --- | --- |
| W / A / S / D | Walk or drive |
| Shift | Sprint on foot |
| Space | Handbrake |
| E | Enter a nearby car / exit |
| Esc | Toggle mouse capture |

## Prototype features

- Walkable procedural city blocks with collision, varied buildings, road markings, sidewalks, streetlights, trees, and a distant sky/fog setup.
- Enterable player car with acceleration, reverse, braking, steering, drag, and a speed readout.
- Walk/drive mode switching, a smooth following camera, and an in-game control HUD.
- Two non-graphic hitscan weapons, ammunition and reloading, hostile pursuers, player health, and respawning.

## Combat

The mouse is captured on launch for camera aiming. Aim with the mouse, fire with **Left Click**, switch between the service pistol and compact SMG with **1 / 2**, and reload with **R**. Hostiles pursue the player on foot; entering the car disengages them. **Esc** releases or recaptures the mouse.

This is a foundation for a larger open-world game, not a finished production-scale simulation. The city layout and vehicle are intentionally original and currently use simple geometry.
