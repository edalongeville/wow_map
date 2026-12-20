-- luacheck configuration for the ForeverMap addon (Lua 5.1, as embedded in the WoW client).
std = "lua51"
max_line_length = 130
self = false -- methods are declared with ":" even when they do not use self

-- Third-party libraries, vendored as they are.
exclude_files = { "ForeverMap/Libs/" }

-- Globals the addon defines.
globals = {
  "ForeverMapDB", -- SavedVariables
  "SlashCmdList",
  "SLASH_FOREVERMAP1",
  "ForeverMapCharDB", -- SavedVariablesPerCharacter
  "ForeverMap_OnAddonCompartmentClick", -- the .toc's AddonCompartmentFunc
}

-- WoW API, global strings and libraries used (read only).
read_globals = {
  "C_Map", "C_Minimap", "C_SuperTrack", "C_Texture", "Minimap", "WorldMapFrame", "hooksecurefunc", "CreateFrame", "GameTooltip", "GetLocale", "LibStub",
  "UiMapPoint", "UIParent", "UnitFactionGroup", "UnitRace", "FACTION_ALLIANCE", "FACTION_HORDE",
  "HBD_PINS_WORLDMAP_SHOW_WORLD", "Enum", "Settings", "SettingsPanel", "C_AddOns", "GetAddOnMetadata",
}

files["ForeverMap/Locales.lua"] = { max_line_length = false }

-- the specs stub the game's API, so they write the game's globals
files["spec/"] = { std = "+busted", globals = { "_G" }, allow_defined_top = true, max_line_length = 150 }
