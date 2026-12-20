# ForeverMap

A World of Warcraft addon (Interface 16001, WoW: Forever client) that shows points of interest on the world map, the continent maps and the minimap, in layers that can each be turned on or off. The first layer shows every boat, zeppelin, skycutter and portal, with where each one goes; flight masters, mount vendors and recipe vendors are planned. Place names come from the game, so they show in your client's language; the addon's own text is in English and French.

No timers and no live transport positions, on purpose: just the stops and their destinations.

Standalone: no dependency (the map libraries are included), nothing uploaded. Distributed through the [MyForeverJourney](https://github.com/edalongeville/myforeverjourney) companion (latest GitHub release), not CurseForge.

The addon is still being tested.

## Features

- An icon on every stop: a compass ring in the faction's colour (blue Alliance, red Horde, yellow both) with a simple drawing of the transport
- Tooltip: the place, every destination ("Boat to Auberdine") with its zone, and the next stop on the Auberdine / Menethil Harbor / Southshore circuit
- Only your faction's and neutral routes by default; the other faction's and the Skyborne-only routes on request

See [SPEC.md](SPEC.md) for the exact rules.

## Settings

Options → AddOns → ForeverMap, `/fmap`, or the game's add-on menu by the minimap: markers size and opacity, which kinds of map show them (continent, regional; never the world map), which factions (per character: by default yours and neutral), and the minimap markers with their own size and opacity.

## Commands

| Command | |
| --- | --- |
| `/fmap` | settings |
| `/fmap transports` | transports on or off |
| `/fmap transports skyborne` | Skyborne-only routes on every character |
| `/fmap transports boat` (`zeppelin`, `skycutter`, `portal`) | show or hide that kind |
| `/fmap reset` | default settings |

## Development

Lua 5.1. `tools/check.sh` runs the same checks as the CI (luacheck, busted). Every change to `ForeverMap/` must bump `## Version` in `ForeverMap/ForeverMap.toc`, which the CI checks on pull requests.

Releasing: Actions → Release → Run workflow (from `main`). It tags `v<version>` from the `.toc` and publishes a GitHub release with `ForeverMap-v<version>.zip`, which the companion installs.

## Credits

Map pins by [HereBeDragons](https://github.com/Nevcairiel/HereBeDragons) (Nevcairiel, BSD), with LibStub and CallbackHandler-1.0 (Ace3 team).
