# ForeverMap: specification

## Purpose

Show, on the world map, the continent maps and the minimap, every boat, zeppelin, skycutter, tram and portal stop of WoW: Forever, and where each one goes. No timetable, no timer, no live position of the transports: only where the stops are and their destinations.

## Stops

- One icon per stop. A stop with several routes leaving from the same spot (a zeppelin tower) is one icon listing every destination.
- The icon is a ring in the faction's colour (blue Alliance, red Horde, gold both factions) with the transport's art in its centre.
- Shown on the stop's zone map and its parent maps (a city's stop on the zone around it). Also on the continent maps unless `/fmap continent` turns that off.
- Shown on the minimap, in the stop's zone and its parent zone, unless `/fmap minimap` turns that off. Icons out of the minimap's range are not shown (no floating on the edge).

## Who sees what

- The player's faction's stops and both factions' stops. The other faction's stops only with `/fmap faction`.
- Skyborne-only stops (the Skyborne portal in the Violet Citadel) only on Skyborne characters, or on every character with `/fmap skyborne`.
- Each kind (boat, zeppelin, skycutter, tram, portal) can be hidden: `/fmap boat`, etc.

## Tooltip

On mouse-over:

1. The place, from the game (`C_Map.GetAreaInfo`), so in the client's language; "X zeppelin tower" for a tower.
2. The faction line: Alliance, Horde or both factions, with "Skyborne only" when it applies.
3. One line per destination: "Boat to <place>", with the destination's zone on the right.
4. For the circuit boat (Auberdine, Menethil Harbor, Southshore): "Then: <the stop after>".
5. "New in WoW: Forever" for routes the original game did not have.
6. The zone and the coordinates, and the right-click hint.

Right-click on a world map icon sets a waypoint on the stop: a TomTom waypoint when TomTom is loaded, the game's own waypoint otherwise. The waypoint is named after the route ("Boat to Auberdine") when the stop has one route, after the place otherwise.

## Settings

Account-wide (`ForeverMapDB.settings`): minimap icons, continent maps, other faction, Skyborne routes on every character, the kinds shown, the icon scale (0.5 to 3, default 1.4). Missing or invalid values are replaced by their defaults at login.

## Commands

| Command | |
| --- | --- |
| `/fmap` | help |
| `/fmap minimap` | minimap icons on or off |
| `/fmap continent` | icons on the continent maps on or off |
| `/fmap faction` | the other faction's routes on or off |
| `/fmap skyborne` | Skyborne-only routes on every character on or off |
| `/fmap boat`, `zeppelin`, `skycutter`, `tram`, `portal` | show or hide that kind |
| `/fmap scale <0.5-3>` | icon size |
| `/fmap reset` | default settings |

## Data

`ForeverMap/Data.lua` lists the stops: zone map ID, position in percent, kind, faction, the place's AreaTable ID with an English fallback name, and the destinations. Positions of the routes the original game had agree between independent public sources and the game's own transport paths; routes new in WoW: Forever (`new = true`) are checked in game, and a PR changing one says how.

To check in game: stand on the dock and compare with `/run local m=C_Map.GetBestMapForUnit("player") local p=C_Map.GetPlayerMapPosition(m,"player") print(m, p.x*100, p.y*100)`.

## Implementation notes

| File | Job |
| --- | --- |
| `Locales.lua` | English and French strings |
| `Util.lua` | `ns.Try` (calls a game function that may be blocked), `ns.Print` |
| `Data.lua` | the stops |
| `Stops.lua` | visibility rules, titles, tooltip lines, waypoint name (no frames: tested in `spec/`) |
| `Pins.lua` | the icon frames, HereBeDragons-Pins placement, tooltip display, waypoints |
| `Core.lua` | settings, the player's faction and race, events, `/fmap` |
| `Libs/` | LibStub, CallbackHandler-1.0, HereBeDragons-2.0 and -Pins-2.0, vendored (see `Libs/README.md`) |

Standalone: no other addon needed. TomTom is used when present.
