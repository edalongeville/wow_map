-- The icons of every layer on the world map, the continent maps and the minimap
-- (HereBeDragons-Pins), their tooltip and the right-click waypoint.
local ADDON, ns = ...
local L = ns.L

local HBDPins = LibStub("HereBeDragons-Pins-2.0")

-- The ring, in the faction's colour: blue Alliance, red Horde, gold both factions.
local RING_ATLAS = { A = "TaxiNode_Continent_Alliance", H = "TaxiNode_Continent_Horde", N = "TaxiNode_Continent_Neutral" }
local RING_FALLBACK = "Interface\\Minimap\\Tracking\\FlightMaster"
local BASE_SIZE = { world = 16, minimap = 12 }
local DISC = "Interface\\AddOns\\ForeverMap\\Media\\disc"

local function ShowTooltip(frame)
  GameTooltip:SetOwner(frame, (frame:GetCenter() or 0) > (UIParent:GetCenter() or 0) and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
  for _, line in ipairs(ns.TooltipLines(frame.layer, frame.point)) do
    if line.right then
      GameTooltip:AddDoubleLine(line[1], line.right, line.r, line.g, line.b, line.rr, line.rg, line.rb)
    else
      GameTooltip:AddLine(line[1], line.r, line.g, line.b, line.wrap)
    end
  end
  GameTooltip:Show()
end

local function SetWaypoint(layer, point)
  local x, y = point.x / 100, point.y / 100
  local name = ns.WaypointName(layer, point)
  local tomtom = _G.TomTom
  if tomtom and tomtom.AddWaypoint then
    tomtom:AddWaypoint(point.map, x, y, { title = name, from = ADDON, persistent = nil, minimap = true, world = true })
    return
  end
  if C_Map and ns.Try(C_Map.CanSetUserWaypointOnMap, point.map) and UiMapPoint then
    ns.Try(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(point.map, x, y))
    if C_SuperTrack then ns.Try(C_SuperTrack.SetSuperTrackedUserWaypoint, true) end
    ns.Print(L["Waypoint set: %s"]:format(name))
  else
    ns.Print(L["No waypoint can be set on this map."])
  end
end

local function NewIcon(layer, point)
  local f = CreateFrame("Button", nil, UIParent)
  f.layer, f.point = layer, point
  f:EnableMouse(true)
  f:RegisterForClicks("RightButtonUp")
  f.ring = f:CreateTexture(nil, "BACKGROUND")
  f.ring:SetAllPoints()
  local atlas = RING_ATLAS[point.side] or RING_ATLAS.N
  if f.ring.SetAtlas and C_Texture and ns.Try(C_Texture.GetAtlasInfo, atlas) then
    f.ring:SetAtlas(atlas)
  else
    f.ring:SetTexture(RING_FALLBACK)
  end
  -- the inside of the ring: the layer's art, or a plain disc in the faction's colour
  f.art = f:CreateTexture(nil, "ARTWORK")
  f.art:SetPoint("CENTER")
  local art = layer.Art and layer.Art(point)
  if art then
    f.art:SetTexture(art)
    -- a game icon (file ID) has a frame painted into its edge: cut it off
    if type(art) == "number" then f.art:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  else
    f.art:SetTexture(DISC)
    f.art:SetVertexColor(ns.SideColor(point.side))
  end
  f:SetScript("OnEnter", ShowTooltip)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f:SetScript("OnClick", function(self, button)
    if button == "RightButton" then SetWaypoint(self.layer, self.point) end
  end)
  return f
end

-- One frame per point and per place (a frame can't be on the world map and the minimap at once).
local icons = { world = {}, minimap = {} }

local function Icon(layer, point, where)
  local f = icons[where][point]
  if not f then
    f = NewIcon(layer, point)
    icons[where][point] = f
  end
  local size = BASE_SIZE[where] * ns.settings.scale
  f:SetSize(size, size)
  f.art:SetSize(size * 0.5, size * 0.5)
  return f
end

-- Puts every visible point on the maps again (after a setting or the player's faction changed).
function ns.RefreshPins()
  HBDPins:RemoveAllWorldMapIcons(ADDON)
  HBDPins:RemoveAllMinimapIcons(ADDON)
  local s, player = ns.settings, ns.Player()
  for _, layer in ipairs(ns.layers) do
    local ls = s.layers[layer.id]
    local showFlag = ls.continent and HBD_PINS_WORLDMAP_SHOW_CONTINENT or HBD_PINS_WORLDMAP_SHOW_PARENT
    for _, point in ipairs(layer.points) do
      if ns.IsVisible(layer, point, s, player) then
        local x, y = point.x / 100, point.y / 100
        HBDPins:AddWorldMapIconMap(ADDON, Icon(layer, point, "world"), point.map, x, y, showFlag)
        if ls.minimap then
          HBDPins:AddMinimapIconMap(ADDON, Icon(layer, point, "minimap"), point.map, x, y, true, false)
        end
      end
    end
  end
end
