-- Strings shown in game. English is the base; French overrides it on a French client.
-- Place names are not here: they come from the game (C_Map.GetAreaInfo), in the client's language.
local _, ns = ...

local L = setmetatable({}, { __index = function(_, k) return k end })
ns.L = L

local base = {
  ["Boat to %s"] = "Boat to %s",
  ["Zeppelin to %s"] = "Zeppelin to %s",
  ["Skycutter to %s"] = "Skycutter to %s",
  ["Tram to %s"] = "Tram to %s",
  ["Portal to %s"] = "Portal to %s",
  ["%s zeppelin tower"] = "%s zeppelin tower",
  ["Then: %s"] = "Then: %s",
  ["Both factions"] = "Both factions",
  ["Skyborne only"] = "Skyborne only",
  ["New in WoW: Forever"] = "New in WoW: Forever",
  ["Right-click: set a waypoint"] = "Right-click: set a waypoint",
  ["Waypoint set: %s"] = "Waypoint set: %s",
  ["No waypoint can be set on this map."] = "No waypoint can be set on this map.",
  ["Boats"] = "Boats",
  ["Zeppelins"] = "Zeppelins",
  ["Skycutters"] = "Skycutters",
  ["Trams"] = "Trams",
  ["Portals"] = "Portals",
  ["%s: %s."] = "%s: %s.",
  ["Minimap icons"] = "Minimap icons",
  ["Continent maps"] = "Continent maps",
  ["Other faction's routes"] = "Other faction's routes",
  ["Skyborne routes on every character"] = "Skyborne routes on every character",
  ["Icon scale set to %s."] = "Icon scale set to %s.",
  ["Icon scale must be between %s and %s."] = "Icon scale must be between %s and %s.",
  ["Settings reset."] = "Settings reset.",
  ["on"] = "on",
  ["off"] = "off",
  ["HELP"] = "/fmap minimap, /fmap continent, /fmap faction, /fmap skyborne: toggle. "
    .. "/fmap boat|zeppelin|skycutter|tram|portal: show or hide a kind. /fmap scale <0.5-3>: icon size. "
    .. "/fmap reset: default settings.",
}

local frFR = {
  ["Boat to %s"] = "Bateau vers %s",
  ["Zeppelin to %s"] = "Zeppelin vers %s",
  ["Skycutter to %s"] = "Navire volant vers %s",
  ["Tram to %s"] = "Tram vers %s",
  ["Portal to %s"] = "Portail vers %s",
  ["%s zeppelin tower"] = "Tour des zeppelins de %s",
  ["Then: %s"] = "Escale suivante : %s",
  ["Both factions"] = "Les deux factions",
  ["Skyborne only"] = "Éolides uniquement",
  ["New in WoW: Forever"] = "Nouveauté de WoW: Forever",
  ["Right-click: set a waypoint"] = "Clic droit : placer un point de navigation",
  ["Waypoint set: %s"] = "Point de navigation placé : %s",
  ["No waypoint can be set on this map."] = "Impossible de placer un point de navigation sur cette carte.",
  ["Boats"] = "Bateaux",
  ["Zeppelins"] = "Zeppelins",
  ["Skycutters"] = "Navires volants",
  ["Trams"] = "Trams",
  ["Portals"] = "Portails",
  ["%s: %s."] = "%s : %s.",
  ["Minimap icons"] = "Icônes sur la minicarte",
  ["Continent maps"] = "Cartes des continents",
  ["Other faction's routes"] = "Liaisons de l'autre faction",
  ["Skyborne routes on every character"] = "Liaisons éolides sur tous les personnages",
  ["Icon scale set to %s."] = "Taille des icônes : %s.",
  ["Icon scale must be between %s and %s."] = "La taille des icônes doit être entre %s et %s.",
  ["Settings reset."] = "Réglages réinitialisés.",
  ["on"] = "activé",
  ["off"] = "désactivé",
  ["HELP"] = "/fmap minimap, /fmap continent, /fmap faction, /fmap skyborne : activer ou désactiver. "
    .. "/fmap boat|zeppelin|skycutter|tram|portal : afficher ou masquer un type. "
    .. "/fmap scale <0.5-3> : taille des icônes. /fmap reset : réglages par défaut.",
}

ns.LOCALES = { enUS = base, frFR = frFR }

function ns.SetLocale(locale)
  for k in pairs(L) do L[k] = nil end
  for k, v in pairs(base) do L[k] = v end
  for k, v in pairs(ns.LOCALES[locale] or {}) do L[k] = v end
end

ns.SetLocale(GetLocale and GetLocale() or "enUS")
