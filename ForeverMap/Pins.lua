-- The icons of every layer on the world map, the continent maps and the minimap
-- (HereBeDragons-Pins), and their tooltip.
local ADDON, ns = ...

local HBD = LibStub("HereBeDragons-2.0")
local HBDPins = LibStub("HereBeDragons-Pins-2.0")

-- The ring, in the faction's colour: blue Alliance, red Horde, gold both factions.
local RING_ATLAS = { A = "TaxiNode_Continent_Alliance", H = "TaxiNode_Continent_Horde", N = "TaxiNode_Continent_Neutral" }
local RING_FALLBACK = "Interface\\Minimap\\Tracking\\FlightMaster"
local BASE_SIZE = { world = 11.2, minimap = 12 }
local DISC = "Interface\\AddOns\\ForeverMap\\Media\\disc"

local function ShowTooltip(frame)
  GameTooltip:SetOwner(frame, (frame:GetCenter() or 0) > (UIParent:GetCenter() or 0) and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
  for _, line in ipairs(ns.TooltipLines(frame.layer, frame.group)) do
    if line.right then
      GameTooltip:AddDoubleLine(line[1], line.right, line.r, line.g, line.b, line.rr, line.rg, line.rb)
    else
      GameTooltip:AddLine(line[1], line.r, line.g, line.b, line.wrap)
    end
  end
  GameTooltip:Show()
end

-- The icon of a group of points (one or more points close together).
local function NewIcon(layer, group)
  local point = group.points[1]
  local f = CreateFrame("Button", nil, UIParent)
  f.layer, f.group = layer, group
  f:EnableMouse(true)
  f.ring = f:CreateTexture(nil, "BACKGROUND")
  f.ring:SetAllPoints()
  local atlas = RING_ATLAS[group.side] or RING_ATLAS.N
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
    f.art:SetVertexColor(ns.SideColor(group.side))
  end
  f:SetScript("OnEnter", ShowTooltip)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return f
end

-- One frame per group and per place (a frame can't be on the world map and the minimap at once),
-- kept by the group's points and faction: the same group gets the same frame at each refresh.
local icons = { world = {}, minimap = {} }

local function GroupKey(group)
  local key = group.side
  for _, p in ipairs(group.points) do key = key .. ":" .. tostring(p) end
  return key
end

local function Icon(layer, group, where)
  local key = GroupKey(group)
  local f = icons[where][key]
  if not f then
    f = NewIcon(layer, group)
    icons[where][key] = f
  end
  f.group = group
  local size = BASE_SIZE[where] * ns.settings.scale
  f:SetSize(size, size)
  f.art:SetSize(size * 0.5, size * 0.5)
  return f
end

local function WorldPos(point)
  return ns.Try(HBD.GetWorldCoordinatesFromZone, HBD, point.x / 100, point.y / 100, point.map)
end

-- Puts every visible point on the maps again (after a setting or the player's faction changed).
function ns.RefreshPins()
  HBDPins:RemoveAllWorldMapIcons(ADDON)
  HBDPins:RemoveAllMinimapIcons(ADDON)
  local s, player = ns.settings, ns.Player()
  for _, layer in ipairs(ns.layers) do
    local ls = s.layers[layer.id]
    local showFlag = ls.continent and HBD_PINS_WORLDMAP_SHOW_CONTINENT or HBD_PINS_WORLDMAP_SHOW_PARENT
    local visible = {}
    for _, point in ipairs(layer.points) do
      if ns.IsVisible(layer, point, s, player) then visible[#visible + 1] = point end
    end
    for _, group in ipairs(ns.Group(visible, WorldPos)) do
      local x, y = group.x / 100, group.y / 100
      HBDPins:AddWorldMapIconMap(ADDON, Icon(layer, group, "world"), group.map, x, y, showFlag)
      if ls.minimap then
        HBDPins:AddMinimapIconMap(ADDON, Icon(layer, group, "minimap"), group.map, x, y, true, false)
      end
    end
  end
end
