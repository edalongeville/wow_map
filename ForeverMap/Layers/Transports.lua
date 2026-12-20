-- Layer: boats, zeppelins, skycutters, trams and portals, and where each one goes.
-- Data: Data/Transports.lua.
local _, ns = ...
local L = ns.L

local KINDS = { "boat", "zeppelin", "skycutter", "tram", "portal" }
local KIND_LABEL = { boat = "Boats", zeppelin = "Zeppelins", skycutter = "Skycutters", tram = "Trams", portal = "Portals" }
local ROUTE = {
  boat = "Boat to %s", zeppelin = "Zeppelin to %s", skycutter = "Skycutter to %s",
  tram = "Tram to %s", portal = "Portal to %s",
}
-- The art inside the ring: our own drawings (Media/<kind>.tga, from tools/icons/make_icons.py).
-- A kind without a drawing yet shows the plain faction-coloured disc.
local MEDIA = "Interface\\AddOns\\ForeverMap\\Media\\"
local ART = { boat = MEDIA .. "boat", zeppelin = MEDIA .. "zeppelin", skycutter = MEDIA .. "skycutter",
  tram = MEDIA .. "tram" }

local function OnOff(v) return v and L["on"] or L["off"] end

local function RouteText(stop, route)
  return L[ROUTE[stop.kind]]:format(ns.AreaName(route.area, route.name))
end

local layer = {
  id = "transports",
  label = "Transports",
  help = "TRANSPORTS_HELP",
  order = 10,
  points = ns.DATA.transports,
  KINDS = KINDS,
  defaults = {
    skyborneAll = false,
    kinds = { boat = true, zeppelin = true, skycutter = true, tram = true, portal = true },
  },
}

function layer.IsVisible(stop, ls, player)
  if not ls.kinds[stop.kind] then return false end
  if stop.skyborne and not player.skyborne and not ls.skyborneAll then return false end
  return true
end

function layer.Art(stop) return ART[stop.kind] end

function layer.Title(stop)
  local place = ns.AreaName(stop.area, stop.name)
  if stop.tower then return L["%s zeppelin tower"]:format(place) end
  return place
end

function layer.Lines(stop)
  local lines = {}
  if stop.skyborne then lines[#lines + 1] = ns.Line(L["Skyborne only"], 0.6, 0.85, 1) end
  for _, route in ipairs(stop.to) do
    lines[#lines + 1] = ns.DoubleLine(RouteText(stop, route), ns.MapName(route.map), 1, 0.82, 0, 0.7, 0.7, 0.7)
  end
  if stop.next then
    lines[#lines + 1] = ns.Line(L["Then: %s"]:format(ns.AreaName(stop.next.area, stop.next.name)), 0.9, 0.9, 0.9, true)
  end
  return lines
end

-- /fmap transports skyborne, /fmap transports boat…
layer.commands = {
  skyborne = function(ls)
    ls.skyborneAll = not ls.skyborneAll
    return L["%s: %s."]:format(L["Skyborne routes on every character"], OnOff(ls.skyborneAll))
  end,
}
for _, kind in ipairs(KINDS) do
  layer.commands[kind] = function(ls)
    ls.kinds[kind] = not ls.kinds[kind]
    return L["%s: %s."]:format(L[KIND_LABEL[kind]], OnOff(ls.kinds[kind]))
  end
end

ns.RegisterLayer(layer)
