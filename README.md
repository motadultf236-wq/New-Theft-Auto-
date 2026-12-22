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
| F | Interact with story objectives and secrets |
| 1-9 | Select a weapon |
| Left Click | Attack / fire |
| R | Reload ranged weapons |
| Esc | Toggle mouse capture |

## Prototype features

- Walkable procedural city blocks with collision, varied buildings, road markings, sidewalks, streetlights, trees, and a distant sky/fog setup.
- Enterable player car with acceleration, reverse, braking, steering, drag, and a speed readout.
- Walk/drive mode switching, a smooth following camera, and an in-game control HUD.
- An original four-step story campaign with mission markers, dialogue, combat objectives, and an ending.
- Nine non-graphic weapon options spanning melee, sidearms, stun, shotgun, automatic, and precision roles.
- Ammunition and reloading, hostile pursuers, player health, respawning, and three discoverable secrets.

## Combat

The mouse is captured on launch for camera aiming. Aim with the mouse, attack or fire with **Left Click**, select weapons with **1-9**, and reload ranged weapons with **R**. The stun tool briefly stops hostiles without damaging them. Hostiles pursue the player on foot; entering the car disengages them.

## Story

Follow the marker and use **F** at objectives. The original Greyhaven story follows a missing ferry ledger, a floodwall route, and a crew trying to recover it. The city also contains three small, unmarked secrets; get close and press **F** to discover them.

This is a foundation for a larger open-world game, not a finished production-scale simulation. The city layout and vehicle are intentionally original and currently use simple geometry.
