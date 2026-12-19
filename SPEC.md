# ForeverMap: specification

## Purpose

Points of interest on the world map, the continent maps and the minimap, grouped in **layers**. The first layer is transports: every boat, zeppelin, skycutter, tram and portal stop of WoW: Forever, and where each one goes. Planned layers: flight masters, mount vendors, recipe vendors.

No timetable, no timer, no live position of the transports: only where the stops are and their destinations.

## Layers

A layer is one kind of point (transports, flight masters…). Every layer has the same base behaviour, described here; each layer's own rules are in its section below.

### Icons

- One icon per point, built from the layer's art for that point. Its look is being chosen in game: `/fmap style <0-4>` switches between
  - 0: the art alone;
  - 1 (default): round art inside the game's minimap button border, on the minimap background;
  - 2: round art with a thin border in the faction's colour (blue Alliance, red Horde, gold both);
  - 3: round art on a dark semi-transparent disc;
  - 4: the default map's flight point icon in the faction's colour (the art when the client lacks that atlas).

  Once one is chosen, the others and the command go away.
- A layer's art is a file ID, a texture path or an atlas name (atlases are shown whole, other art has its painted frame cropped).
- Shown on the point's zone map and its parent maps (a city's point on the zone around it), and on the continent maps unless that layer's continent setting is off.
- Shown on the minimap, in the point's zone and its parent zone, unless that layer's minimap setting is off. Icons out of the minimap's range are not shown (no floating on the edge).
- The icon scale (0.5 to 3, default 1.4) is shared by every layer.

### Who sees what

- A disabled layer shows nothing.
- The player's faction's points and both factions' points. The other faction's points only when that layer's "other faction" setting is on.
- Then the layer's own filters.

### Tooltip

1. The layer's title for the point.
2. The faction line: Alliance, Horde or both factions.
3. The layer's own lines.
4. A blank line, the zone and the coordinates, and the right-click hint.

Right-click on a world map icon sets a waypoint on the point: a TomTom waypoint when TomTom is loaded, the game's own waypoint otherwise. Its name is the layer's waypoint name, or the title.

### Settings

Account-wide, `ForeverMapDB.settings`:

- `scale`: the icon scale.
- `style`: the icon style (temporary).
- `layers[<layer id>]`: `enabled`, `minimap`, `continent`, `otherFaction` (default on, on, on, off), plus the layer's own settings.

Missing or invalid values are replaced by their defaults at login. Settings of a layer that no longer exists are kept, unused.

### Commands

| Command | |
| --- | --- |
| `/fmap` | help, listing the layers |
| `/fmap <layer>` | that layer on or off |
| `/fmap <layer> minimap` | that layer's minimap icons on or off |
| `/fmap <layer> continent` | that layer's icons on the continent maps on or off |
| `/fmap <layer> faction` | that layer's other-faction points on or off |
| `/fmap <layer> <other word>` | the layer's own commands; an unknown word prints the layer's help |
| `/fmap scale <0.5-3>` | icon size |
| `/fmap style <0-4>` | icon style (temporary, see Icons) |
| `/fmap reset` | default settings, every layer |

## Layer: transports

Id `transports`. Points: `Data/Transports.lua`.

- One point per stop. A stop with several routes leaving from the same spot (a zeppelin tower) is one point listing every destination.
- Art: a ship, a zeppelin, a skycutter, the tram or a portal, by kind.
- Own filters: each kind (boat, zeppelin, skycutter, tram, portal) can be hidden. Skyborne-only stops (the Skyborne portal in the Violet Citadel) show only on Skyborne characters, or on every character when `skyborneAll` is on.
- Title: the place, from the game (`C_Map.GetAreaInfo`), so in the client's language; "X zeppelin tower" for a tower.
- Own tooltip lines: "Skyborne only" when it applies; one line per destination ("Boat to <place>", the destination's zone on the right); for the circuit boat (Auberdine, Menethil Harbor, Southshore) "Then: <the stop after>".
- Waypoint name: the route ("Boat to Auberdine") when the stop has one route, the title otherwise.
- Own settings: `skyborneAll` (off), `kinds` (all on), `art` (kind → art tried in game, empty).
- Own commands: `/fmap transports skyborne`, `/fmap transports boat|zeppelin|skycutter|tram|portal`, and, while the icons are being chosen, `/fmap transports try <kind> <file ID | texture path | atlas name>` (no texture: back to the default), saved in `art`.

### Data

Each stop: zone map ID, position in percent, kind, faction, the place's AreaTable ID with an English fallback name, the destinations. Positions of the routes the original game had agree between independent public sources and the game's own transport paths; routes new in WoW: Forever (`new = true`, not shown in game: it only marks the positions to check) are checked in game, and a PR changing one says how.

To check in game: stand on the dock and compare with `/run local m=C_Map.GetBestMapForUnit("player") local p=C_Map.GetPlayerMapPosition(m,"player") print(m, p.x*100, p.y*100)`.

## Adding a layer

1. `Data/<Name>.lua`: the points in `ns.DATA.<id>`. Every point has `map`, `x`, `y` (percent) and `side`. Our own data only (see `CLAUDE.md`), or read from the game at run time.
2. `Layers/<Name>.lua`: the layer table (see the comment at the top of `Layers.lua`), then `ns.RegisterLayer(layer)`.
3. Both files in `ForeverMap.toc`, data before layer, before `Pins.lua`.
4. Its label (and help, if it has commands) in `Locales.lua`, English and French.
5. Specs in `spec/<name>_spec.lua`, and a section in this file.

## Implementation notes

| File | Job |
| --- | --- |
| `Locales.lua` | English and French strings |
| `Util.lua` | `ns.Try` (calls a game function that may be blocked), `ns.Print` |
| `Layers.lua` | the layer registry, shared visibility rules, the tooltip's frame, waypoint name, place and map names (no frames: tested in `spec/`) |
| `Data/<Name>.lua` | a layer's points |
| `Layers/<Name>.lua` | a layer's own filters, art, title, tooltip lines, settings and commands |
| `Pins.lua` | the icon frames, HereBeDragons-Pins placement, tooltip display, waypoints |
| `Core.lua` | settings, the player's faction and race, events, `/fmap` |
| `Libs/` | LibStub, CallbackHandler-1.0, HereBeDragons-2.0 and -Pins-2.0, vendored (see `Libs/README.md`) |

Standalone: no other addon needed. TomTom is used when present.
