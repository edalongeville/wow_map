# ForeverMap: notes for agents

- Issues, pull requests, commit messages and comments are in English. In-game strings have English and French versions (`ForeverMap/Locales.lua`); place names come from the game (`C_Map.GetAreaInfo`), never from the locale tables.
- `SPEC.md` is the source of truth for behaviour: update it in the same PR as the change.
- One file per job (see SPEC.md "Implementation notes"). Every kind of point is a layer (`Layers.lua`, "Adding a layer" in SPEC.md): its data in `Data/`, its rules in `Layers/`; keep `Pins.lua` and `Core.lua` free of layer-specific code. Logic without frames is tested with busted in `spec/`. Call game APIs that Forever may block or lack through `ns.Try`.
- Point data (`ForeverMap/Data/`) is our own or read from the game at run time: never copy another addon's or database's data file or code (Questie and VMaNGOS are GPL, Wowhead forbids bulk reuse). A transport stop new in WoW: Forever keeps `new = true`; say in the PR how its position was checked.
- `ForeverMap/Libs/` holds vendored third-party libraries: do not edit them; update them by copying a newer upstream version, and update `ForeverMap/Libs/README.md`.
- Run `tools/check.sh` before pushing. Bump `## Version` in `ForeverMap/ForeverMap.toc` with every change to `ForeverMap/` (the CI checks it).
- Not published on CurseForge: releases are GitHub releases, installed by the MyForeverJourney companion.
- Pull requests are squash-merged.
