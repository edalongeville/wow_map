-- The icons of every layer on the world map, the continent maps and the minimap
-- (HereBeDragons-Pins), their tooltip and the right-click waypoint.
local ADDON, ns = ...
local L = ns.L

local HBDPins = LibStub("HereBeDragons-Pins-2.0")

local BASE_SIZE = { world = 16, minimap = 12 }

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

-- Icon styles, to compare in game with /fmap style <n> (temporary: one will be kept).
--   0  the art alone
--   1  minimap-button look: round art inside the game's minimap button border
--   2  round art with a thin border in the faction's colour
--   3  round art on a dark disc
--   4  the default map's flight point icon, in the faction's colour (the art when the atlas is missing)
ns.STYLES = 4
local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local TRACKING_BORDER = "Interface\\Minimap\\MiniMap-TrackingBorder"
local TRACKING_BACKGROUND = "Interface\\Minimap\\UI-Minimap-Background"
local TAXI_ATLAS = { A = "TaxiNode_Alliance", H = "TaxiNode_Horde", N = "TaxiNode_Neutral" }

local function NewIcon(layer, point)
  local f = CreateFrame("Button", nil, UIParent)
  f.layer, f.point = layer, point
  f.styles = {}
  f:EnableMouse(true)
  f:RegisterForClicks("RightButtonUp")
  f:SetScript("OnEnter", ShowTooltip)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f:SetScript("OnClick", function(self, button)
    if button == "RightButton" then SetWaypoint(self.layer, self.point) end
  end)
  return f
end

local function Round(tex)
  if tex.SetMask then ns.Try(tex.SetMask, tex, ROUND_MASK) end
end

-- zoom: how much of the art's edge to crop (0.08 cuts the frame painted into icon art)
-- A layer's art is a file ID, a texture path (with a backslash) or an atlas name.
local function Art(f, zoom)
  local tex = f:CreateTexture(nil, "ARTWORK")
  local art = f.layer.Art(f.point)
  if type(art) == "string" and not art:find("\\", 1, true) then
    if tex.SetAtlas and C_Texture and ns.Try(C_Texture.GetAtlasInfo, art) then
      tex:SetAtlas(art)
      return tex -- atlases have no painted frame to crop
    end
    art = nil
  end
  zoom = zoom or 0.08
  tex:SetTexture(art)
  tex:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)
  return tex
end

-- Each style's textures, made once per icon (a mask can't be taken off a texture, so styles don't
-- share textures). Returns { textures }, and a function placing them for a size.
local BUILD = {
  [0] = function(f)
    local art = Art(f)
    return { art }, function() art:SetAllPoints() end
  end,
  [1] = function(f)
    local back = f:CreateTexture(nil, "BACKGROUND")
    back:SetTexture(TRACKING_BACKGROUND)
    local art = Art(f, 0.18) -- zoomed in: the round mask and the small size lose the edges anyway
    Round(art)
    local border = f:CreateTexture(nil, "OVERLAY")
    border:SetTexture(TRACKING_BORDER)
    return { back, art, border }, function(size)
      back:SetPoint("TOPLEFT", size * 0.1, -size * 0.1)
      back:SetPoint("BOTTOMRIGHT", -size * 0.1, size * 0.1)
      art:SetPoint("TOPLEFT", size * 0.12, -size * 0.12)
      art:SetPoint("BOTTOMRIGHT", -size * 0.12, size * 0.12)
      -- the border texture's ring sits in its top-left part: 31 of its 54 pixels wide
      border:SetPoint("TOPLEFT")
      border:SetSize(size * 54 / 31, size * 54 / 31)
    end
  end,
  [2] = function(f)
    local back = f:CreateTexture(nil, "BACKGROUND")
    back:SetTexture("Interface\\Buttons\\WHITE8X8")
    back:SetVertexColor(ns.SideColor(f.point.side))
    Round(back)
    local art = Art(f)
    Round(art)
    return { back, art }, function(size)
      back:SetAllPoints()
      art:SetPoint("TOPLEFT", size * 0.1, -size * 0.1)
      art:SetPoint("BOTTOMRIGHT", -size * 0.1, size * 0.1)
    end
  end,
  [3] = function(f)
    local back = f:CreateTexture(nil, "BACKGROUND")
    back:SetTexture("Interface\\Buttons\\WHITE8X8")
    back:SetVertexColor(0, 0, 0, 0.65)
    Round(back)
    local art = Art(f)
    Round(art)
    return { back, art }, function(size)
      back:SetAllPoints()
      art:SetPoint("TOPLEFT", size * 0.16, -size * 0.16)
      art:SetPoint("BOTTOMRIGHT", -size * 0.16, size * 0.16)
    end
  end,
  [4] = function(f)
    local atlas = TAXI_ATLAS[f.point.side] or TAXI_ATLAS.N
    if not (C_Texture and ns.Try(C_Texture.GetAtlasInfo, atlas)) then
      local art = Art(f)
      return { art }, function() art:SetAllPoints() end
    end
    local tex = f:CreateTexture(nil, "ARTWORK")
    tex:SetAtlas(atlas)
    return { tex }, function() tex:SetAllPoints() end
  end,
}

local function ApplyStyle(f, style, size)
  for n, parts in pairs(f.styles) do
    for _, tex in ipairs(parts.textures) do tex:SetShown(n == style) end
  end
  local parts = f.styles[style]
  if not parts then
    local textures, place = BUILD[style](f)
    parts = { textures = textures, place = place }
    f.styles[style] = parts
  end
  parts.place(size)
end

-- One frame per point and per place (a frame can't be on the world map and the minimap at once).
local icons = { world = {}, minimap = {} }

-- Drops every icon frame, so the next refresh makes them again (after a layer's art changed).
function ns.ResetIcons()
  for _, byPoint in pairs(icons) do
    for _, f in pairs(byPoint) do f:Hide() end
  end
  icons = { world = {}, minimap = {} }
end

local function Icon(layer, point, where)
  local f = icons[where][point]
  if not f then
    f = NewIcon(layer, point)
    icons[where][point] = f
  end
  local size = BASE_SIZE[where] * ns.settings.scale
  f:SetSize(size, size)
  ApplyStyle(f, ns.settings.style, size)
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
