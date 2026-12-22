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
| 1-9 | Quick-select the first nine weapons |
| Mouse wheel / Q / G | Cycle through the full weapon list |
| Left Click | Attack / fire |
| R | Reload ranged weapons |
| Esc | Toggle mouse capture |

## Prototype features

- Walkable procedural city blocks with collision, varied buildings, road markings, sidewalks, streetlights, trees, and a distant sky/fog setup.
- Enterable player car with acceleration, reverse, braking, steering, drag, and a speed readout.
- Walk/drive mode switching, a smooth following camera, and an in-game control HUD.
- An original four-step story campaign with mission markers, dialogue, combat objectives, and an ending.
- The full base weapon list from the request, excluding only the entries marked DLC or MOD.
- Melee, stun, shotgun, automatic, precision, heavy-launcher, thrown, mine, and scanner behaviors.
- Ammunition and reloading, hostile pursuers, player health, respawning, and three discoverable secrets.

The included weapons are: Baseball Bat, Crowbar, Fist, Golf Club, Hammer, Hatchet, Knife, Nightstick, Stun Gun, Sawed-Off Shotgun, SMG, Advanced Rifle, Assault Rifle, Bullpup Rifle, Carbine Rifle, Special Carbine, Heavy Sniper, Marksman Rifle, Sniper Rifle, Firework Launcher, Grenade Launcher, Homing Launcher, Minigun, Railgun, RPG, Ball, BZ Gas, Grenade, Jerry Can, Molotov Cocktail, Proximity Mine, Sticky Bomb, Tear Gas, Digiscanner, and Remote Sniper.

## Combat

The mouse is captured on launch for camera aiming. Aim with the mouse, attack or fire with **Left Click**, quick-select with **1-9**, or cycle all weapons with the mouse wheel / **Q** and **G**. Reload ranged weapons with **R**. The Digiscanner reveals nearby hostiles and secret signals; the Stun Gun briefly stops hostiles without damaging them. Hostiles pursue the player on foot; entering the car disengages them.

## Story

Follow the marker and use **F** at objectives. The original Greyhaven story follows a missing ferry ledger, a floodwall route, and a crew trying to recover it. The city also contains three small, unmarked secrets; get close and press **F** to discover them.

This is a foundation for a larger open-world game, not a finished production-scale simulation. The city layout and vehicle are intentionally original and currently use simple geometry.
