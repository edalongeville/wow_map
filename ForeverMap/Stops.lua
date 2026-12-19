-- What a stop shows: whether this character sees it, its title and its tooltip lines.
-- No frame here, only the game's map and area names (through ns.AreaName / ns.MapName), so the
-- specs can drive it.
local _, ns = ...
local L = ns.L

ns.KINDS = { "boat", "zeppelin", "skycutter", "tram", "portal" }
ns.KIND_LABEL = { boat = "Boats", zeppelin = "Zeppelins", skycutter = "Skycutters", tram = "Trams", portal = "Portals" }

local ROUTE = {
  boat = "Boat to %s", zeppelin = "Zeppelin to %s", skycutter = "Skycutter to %s",
  tram = "Tram to %s", portal = "Portal to %s",
}

local SIDE_COLOR = { A = { 0.25, 0.55, 1 }, H = { 1, 0.25, 0.25 }, N = { 1, 0.82, 0 } }
function ns.SideColor(side)
  local c = SIDE_COLOR[side] or SIDE_COLOR.N
  return c[1], c[2], c[3]
end

-- The place's name in the client's language, or the English fallback.
function ns.AreaName(area, fallback)
  local name = area and ns.Try(C_Map and C_Map.GetAreaInfo, area)
  if type(name) == "string" and name ~= "" then return name end
  return fallback or ""
end

function ns.MapName(mapID)
  local info = mapID and ns.Try(C_Map and C_Map.GetMapInfo, mapID)
  return type(info) == "table" and info.name or ""
end

-- settings: the saved settings; player = { side = "A"|"H"|nil, skyborne = bool }
function ns.IsVisible(stop, settings, player)
  if not settings.kinds[stop.kind] then return false end
  if stop.side ~= "N" and player.side and stop.side ~= player.side and not settings.otherFaction then
    return false
  end
  if stop.skyborne and not player.skyborne and not settings.skyborneAll then return false end
  return true
end

function ns.Title(stop)
  local place = ns.AreaName(stop.area, stop.name)
  if stop.tower then return L["%s zeppelin tower"]:format(place) end
  return place
end

function ns.RouteText(stop, route)
  return L[ROUTE[stop.kind]]:format(ns.AreaName(route.area, route.name))
end

local function SideText(stop)
  local text
  if stop.side == "A" then
    text = FACTION_ALLIANCE or "Alliance"
  elseif stop.side == "H" then
    text = FACTION_HORDE or "Horde"
  else
    text = L["Both factions"]
  end
  if stop.skyborne then text = text .. " - " .. L["Skyborne only"] end
  return text
end

-- { { left, right = optional, r, g, b, rr, rg, rb, wrap }, ... }
function ns.TooltipLines(stop)
  local lines = {}
  local function add(line) lines[#lines + 1] = line end
  add({ ns.Title(stop), r = 1, g = 1, b = 1 })
  local r, g, b = ns.SideColor(stop.side)
  add({ SideText(stop), r = r, g = g, b = b })
  for _, route in ipairs(stop.to) do
    add({ ns.RouteText(stop, route), right = ns.MapName(route.map), r = 1, g = 0.82, b = 0, rr = 0.7, rg = 0.7, rb = 0.7 })
  end
  if stop.next then
    add({ L["Then: %s"]:format(ns.AreaName(stop.next.area, stop.next.name)), r = 0.9, g = 0.9, b = 0.9, wrap = true })
  end
  if stop.new then add({ L["New in WoW: Forever"], r = 0.3, g = 1, b = 0.3 }) end
  add({ " " })
  add({ ns.MapName(stop.map), right = ("%.1f, %.1f"):format(stop.x, stop.y),
    r = 0.7, g = 0.7, b = 0.7, rr = 0.7, rg = 0.7, rb = 0.7 })
  add({ L["Right-click: set a waypoint"], r = 0.5, g = 0.8, b = 1 })
  return lines
end

-- The waypoint's name: "Boat to Auberdine" for a single route, the place otherwise.
function ns.WaypointName(stop)
  if #stop.to == 1 then return ns.RouteText(stop, stop.to[1]) end
  return ns.Title(stop)
end
