-- The stop icons on the world map, the continent maps and the minimap (HereBeDragons-Pins), their
-- tooltip and the right-click waypoint.
local ADDON, ns = ...
local L = ns.L

local HBDPins = LibStub("HereBeDragons-Pins-2.0")

-- The ring, in the faction's colour: blue Alliance, red Horde, gold both.
local RING_ATLAS = { A = "TaxiNode_Continent_Alliance", H = "TaxiNode_Continent_Horde", N = "TaxiNode_Continent_Neutral" }
local RING_FALLBACK = "Interface\\Minimap\\Tracking\\FlightMaster"
-- The art in the ring's centre (file IDs in the Forever client).
local ART = { boat = 1126431, zeppelin = 134512, skycutter = 1634245, tram = 237429, portal = 135748 }
local BASE_SIZE = { world = 16, minimap = 12 }

local function ShowTooltip(frame)
  local stop = frame.stop
  GameTooltip:SetOwner(frame, (frame:GetCenter() or 0) > (UIParent:GetCenter() or 0) and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
  for _, line in ipairs(ns.TooltipLines(stop)) do
    if line.right then
      GameTooltip:AddDoubleLine(line[1], line.right, line.r, line.g, line.b, line.rr, line.rg, line.rb)
    else
      GameTooltip:AddLine(line[1], line.r, line.g, line.b, line.wrap)
    end
  end
  GameTooltip:Show()
end

local function SetWaypoint(stop)
  local x, y = stop.x / 100, stop.y / 100
  local name = ns.WaypointName(stop)
  local tomtom = _G.TomTom
  if tomtom and tomtom.AddWaypoint then
    tomtom:AddWaypoint(stop.map, x, y, { title = name, from = ADDON, persistent = nil, minimap = true, world = true })
    return
  end
  if C_Map and C_Map.CanSetUserWaypointOnMap and ns.Try(C_Map.CanSetUserWaypointOnMap, stop.map) and UiMapPoint then
    ns.Try(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(stop.map, x, y))
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
      ns.Try(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
    ns.Print(L["Waypoint set: %s"]:format(name))
  else
    ns.Print(L["No waypoint can be set on this map."])
  end
end

local function NewIcon(stop, where)
  local f = CreateFrame("Button", nil, UIParent)
  f.stop, f.where = stop, where
  f:EnableMouse(true)
  f:RegisterForClicks("RightButtonUp")
  f.ring = f:CreateTexture(nil, "BACKGROUND")
  f.ring:SetAllPoints()
  local atlas = RING_ATLAS[stop.side] or RING_ATLAS.N
  if f.ring.SetAtlas and C_Texture and ns.Try(C_Texture.GetAtlasInfo, atlas) then
    f.ring:SetAtlas(atlas)
  else
    f.ring:SetTexture(RING_FALLBACK)
  end
  f.art = f:CreateTexture(nil, "ARTWORK")
  f.art:SetPoint("CENTER")
  f.art:SetTexture(ART[stop.kind])
  f.art:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  f:SetScript("OnEnter", ShowTooltip)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f:SetScript("OnClick", function(self, button)
    if button == "RightButton" then SetWaypoint(self.stop) end
  end)
  return f
end

local icons = { world = {}, minimap = {} }

local function Icon(stop, where)
  local f = icons[where][stop]
  if not f then
    f = NewIcon(stop, where)
    icons[where][stop] = f
  end
  local size = BASE_SIZE[where] * ns.settings.scale
  f:SetSize(size, size)
  f.art:SetSize(size * 0.55, size * 0.55)
  return f
end

-- Puts every visible stop on the maps again (after a setting or the player's faction changed).
function ns.RefreshPins()
  HBDPins:RemoveAllWorldMapIcons(ADDON)
  HBDPins:RemoveAllMinimapIcons(ADDON)
  local s, player = ns.settings, ns.Player()
  local showFlag = s.continent and HBD_PINS_WORLDMAP_SHOW_CONTINENT or HBD_PINS_WORLDMAP_SHOW_PARENT
  for _, stop in ipairs(ns.STOPS) do
    if ns.IsVisible(stop, s, player) then
      HBDPins:AddWorldMapIconMap(ADDON, Icon(stop, "world"), stop.map, stop.x / 100, stop.y / 100, showFlag)
      if s.minimap then
        HBDPins:AddMinimapIconMap(ADDON, Icon(stop, "minimap"), stop.map, stop.x / 100, stop.y / 100, true, false)
      end
    end
  end
end
