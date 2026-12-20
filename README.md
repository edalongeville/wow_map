# ForeverMap

A World of Warcraft addon (Interface 16001, WoW: Forever client) that shows points of interest on the world map, the continent maps and the minimap, in layers that can each be turned on or off. The first layer shows every boat, zeppelin, skycutter, tram and portal, with where each one goes; flight masters, mount vendors and recipe vendors are planned. Place names come from the game, so they show in your client's language; the addon's own text is in English and French.

No timers and no live transport positions, on purpose: just the stops and their destinations.

Standalone: no dependency (the map libraries are included), nothing uploaded. Distributed through the [MyForeverJourney](https://github.com/edalongeville/myforeverjourney) companion (latest GitHub release), not CurseForge.

The addon is still being tested.

## Features

- An icon on every stop: a ship, a zeppelin, a skycutter, the tram or a portal, in a ring of the faction's colour (blue Alliance, red Horde, gold both)
- Tooltip: the place, who can use it, every destination ("Boat to Auberdine") with its zone, and the next stop on the Auberdine / Menethil Harbor / Southshore circuit
- Right-click an icon on the world map to set a waypoint (TomTom if you have it, the game's own waypoint otherwise)
- Only your faction's routes by default; the other faction's and the Skyborne-only routes on request

See [SPEC.md](SPEC.md) for the exact rules.

## Commands

| Command | |
| --- | --- |
| `/fmap` | help |
| `/fmap transports` | transports on or off |
| `/fmap transports minimap` | their minimap icons on or off |
| `/fmap transports continent` | their icons on the continent maps on or off |
| `/fmap transports faction` | the other faction's routes on or off |
| `/fmap transports skyborne` | Skyborne-only routes on every character |
| `/fmap transports boat` (`zeppelin`, `skycutter`, `tram`, `portal`) | show or hide that kind |
| `/fmap scale <0.5-3>` | icon size |
| `/fmap reset` | default settings |

## Development

Lua 5.1. `tools/check.sh` runs the same checks as the CI (luacheck, busted). Every change to `ForeverMap/` must bump `## Version` in `ForeverMap/ForeverMap.toc`, which the CI checks on pull requests.

Releasing: Actions → Release → Run workflow (from `main`). It tags `v<version>` from the `.toc` and publishes a GitHub release with `ForeverMap-v<version>.zip`, which the companion installs.

## Credits

Map pins by [HereBeDragons](https://github.com/Nevcairiel/HereBeDragons) (Nevcairiel, BSD), with LibStub and CallbackHandler-1.0 (Ace3 team).
