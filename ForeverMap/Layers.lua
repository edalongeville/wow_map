-- The layers: one per kind of point on the map (transports today; flight masters, mount vendors…
-- later). Each layer file in Layers/ registers itself here. Nothing in this file knows about a
-- particular layer, and nothing here makes frames, so the specs can drive it.
--
-- A layer: {
--   id       = "transports", the key of its settings and of its /fmap command,
--   label    = locale key of its name ("Transports"),
--   order    = sort order in lists and help,
--   points   = list of points; every point has map (uiMapID), x, y (percent) and side ("A", "H", "N"),
--   defaults = optional, its own settings on top of the shared ones (see SHARED_DEFAULTS),
--   commands = optional, { [word] = function(layerSettings) return message end } for /fmap <id> <word>,
--   IsVisible(point, layerSettings, player) = optional, the layer's own filter (after the shared ones),
--   Art(point)       = optional, texture (file ID or path) inside the icon's ring; without it, a disc
--                      in the point's faction colour,
--   Title(point)     = the tooltip's first line,
--   Lines(point)     = the tooltip's lines after the title and the faction line (see ns.Line),
--   WaypointName(point) = optional, the waypoint's name (default: the title),
-- }
local _, ns = ...
local L = ns.L

ns.layers = {}
local byId = {}

-- Settings every layer has.
ns.SHARED_DEFAULTS = { enabled = true, minimap = true, continent = true, otherFaction = false }

function ns.RegisterLayer(layer)
  assert(type(layer.id) == "string" and not byId[layer.id], "layer id")
  assert(type(layer.points) == "table" and layer.Title and layer.Lines, layer.id)
  byId[layer.id] = layer
  ns.layers[#ns.layers + 1] = layer
  table.sort(ns.layers, function(a, b) return (a.order or 0) < (b.order or 0) end)
  return layer
end

function ns.Layer(id) return byId[id] end

---------------------------------------------------------------------------------------------------
-- Shared helpers for layers

-- A place's name in the client's language, or the English fallback.
function ns.AreaName(area, fallback)
  local name = area and ns.Try(C_Map and C_Map.GetAreaInfo, area)
  if type(name) == "string" and name ~= "" then return name end
  return fallback or ""
end

function ns.MapName(mapID)
  local info = mapID and ns.Try(C_Map and C_Map.GetMapInfo, mapID)
  return type(info) == "table" and info.name or ""
end

local SIDE_COLOR = { A = { 0.25, 0.55, 1 }, H = { 1, 0.25, 0.25 }, N = { 1, 0.82, 0 } }
function ns.SideColor(side)
  local c = SIDE_COLOR[side] or SIDE_COLOR.N
  return c[1], c[2], c[3]
end

-- A tooltip line: { text, right = optional, r, g, b, rr, rg, rb, wrap }.
function ns.Line(text, r, g, b, wrap)
  return { text, r = r, g = g, b = b, wrap = wrap }
end

function ns.DoubleLine(left, right, r, g, b, rr, rg, rb)
  return { left, right = right, r = r, g = g, b = b, rr = rr, rg = rg, rb = rb }
end

---------------------------------------------------------------------------------------------------
-- What every layer shares: visibility, the tooltip's frame (title, faction, footer), waypoint name

-- settings: the whole saved settings; player = { side = "A"|"H"|nil, skyborne = bool }
function ns.IsVisible(layer, point, settings, player)
  local ls = settings.layers[layer.id]
  if not ls.enabled then return false end
  if point.side ~= "N" and player.side and point.side ~= player.side and not ls.otherFaction then return false end
  if layer.IsVisible and not layer.IsVisible(point, ls, player) then return false end
  return true
end

local function SideText(point)
  if point.side == "A" then return FACTION_ALLIANCE or "Alliance" end
  if point.side == "H" then return FACTION_HORDE or "Horde" end
  return L["Both factions"]
end

function ns.TooltipLines(layer, point)
  local lines = { ns.Line(layer.Title(point), 1, 1, 1) }
  local r, g, b = ns.SideColor(point.side)
  lines[2] = ns.Line(SideText(point), r, g, b)
  for _, line in ipairs(layer.Lines(point)) do lines[#lines + 1] = line end
  lines[#lines + 1] = ns.Line(" ")
  lines[#lines + 1] = ns.DoubleLine(ns.MapName(point.map), ("%.1f, %.1f"):format(point.x, point.y),
    0.7, 0.7, 0.7, 0.7, 0.7, 0.7)
  lines[#lines + 1] = ns.Line(L["Right-click: set a waypoint"], 0.5, 0.8, 1)
  return lines
end

function ns.WaypointName(layer, point)
  if layer.WaypointName then return layer.WaypointName(point) end
  return layer.Title(point)
end
