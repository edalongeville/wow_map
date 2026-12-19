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
  ["Other faction's points"] = "Other faction's points",
  ["Transports"] = "Transports",
  ["Skyborne routes on every character"] = "Skyborne routes on every character",
  ["Icon scale set to %s."] = "Icon scale set to %s.",
  ["Icon scale must be between %s and %s."] = "Icon scale must be between %s and %s.",
  ["Settings reset."] = "Settings reset.",
  ["Icon style %d."] = "Icon style %d.",
  ["TRY_HELP"] = "/fmap transports try <boat|zeppelin|skycutter|tram|portal> <file ID, texture path or atlas name>: "
    .. "try another icon. Without a texture: back to the default.",
  ["Icon style must be between 0 and %d."] = "Icon style must be between 0 and %d.",
  ["on"] = "on",
  ["off"] = "off",
  ["HELP"] = "/fmap <layer>: show or hide a layer (%s). /fmap <layer> minimap|continent|faction: that layer's "
    .. "minimap icons, continent maps, other faction's points. /fmap transports: more options. "
    .. "/fmap scale <0.5-3>: icon size. /fmap style <0-4>: icon style (test). /fmap reset: default settings.",
  ["TRANSPORTS_HELP"] = "/fmap transports: show or hide. /fmap transports minimap|continent|faction|skyborne: "
    .. "minimap icons, continent maps, other faction's routes, Skyborne routes on every character. "
    .. "/fmap transports boat|zeppelin|skycutter|tram|portal: show or hide a kind.",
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
  ["Other faction's points"] = "Points de l'autre faction",
  ["Transports"] = "Transports",
  ["Skyborne routes on every character"] = "Liaisons éolides sur tous les personnages",
  ["Icon scale set to %s."] = "Taille des icônes : %s.",
  ["Icon scale must be between %s and %s."] = "La taille des icônes doit être entre %s et %s.",
  ["Settings reset."] = "Réglages réinitialisés.",
  ["Icon style %d."] = "Style d'icône %d.",
  ["TRY_HELP"] = "/fmap transports try <boat|zeppelin|skycutter|tram|portal> <ID de fichier, chemin ou nom d'atlas> : "
    .. "essayer une autre icône. Sans texture : retour à l'icône par défaut.",
  ["Icon style must be between 0 and %d."] = "Le style d'icône doit être entre 0 et %d.",
  ["on"] = "activé",
  ["off"] = "désactivé",
  ["HELP"] = "/fmap <calque> : afficher ou masquer un calque (%s). /fmap <calque> minimap|continent|faction : "
    .. "icônes sur la minicarte, cartes des continents, points de l'autre faction pour ce calque. "
    .. "/fmap transports : plus d'options. /fmap scale <0.5-3> : taille des icônes. /fmap style <0-4> : style des icônes (test). "
    .. "/fmap reset : réglages par défaut.",
  ["TRANSPORTS_HELP"] = "/fmap transports : afficher ou masquer. /fmap transports minimap|continent|faction|skyborne : "
    .. "icônes sur la minicarte, cartes des continents, liaisons de l'autre faction, liaisons éolides sur tous les "
    .. "personnages. /fmap transports boat|zeppelin|skycutter|tram|portal : afficher ou masquer un type.",
}

ns.LOCALES = { enUS = base, frFR = frFR }

function ns.SetLocale(locale)
  for k in pairs(L) do L[k] = nil end
  for k, v in pairs(base) do L[k] = v end
  for k, v in pairs(ns.LOCALES[locale] or {}) do L[k] = v end
end

ns.SetLocale(GetLocale and GetLocale() or "enUS")
