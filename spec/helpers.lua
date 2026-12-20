-- A stubbed WoW API, enough to load the addon files and drive them.
local M = {}

-- Area and map names the stubbed client knows (in French, to check they are used).
M.AREAS = { [442] = "Auberdine", [150] = "Port de Menethil", [271] = "Austrivage", [17203] = "Port de Hurlevent" }
M.MAPS = { [1439] = "Sombrivage", [1437] = "Les Paluns", [1453] = "Hurlevent" }

local function newFrame()
  local f = { _scripts = {}, _events = {} }
  local methods = {}
  function methods.SetScript(self, n, fn) self._scripts[n] = fn end
  function methods.RegisterEvent(self, e) self._events[e] = true end
  function methods.UnregisterEvent(self, e) self._events[e] = nil end
  function methods.CreateTexture()
    return setmetatable({}, { __index = function() return function() end end })
  end
  for _, name in ipairs({ "EnableMouse", "RegisterForClicks", "SetSize", "SetPoint", "SetAllPoints", "Hide", "Show", "SetAlpha" }) do
    methods[name] = function() end
  end
  function methods.GetCenter() return 0 end
  return setmetatable(f, { __index = methods })
end

-- Loads the addon's files (not the libraries) into a fresh namespace, the way the game does.
function M.load(opts)
  opts = opts or {}
  M.frames, M.printed, M.pins = {}, {}, { world = {}, minimap = {} }
  _G.GetLocale = function() return opts.locale or "enUS" end
  _G.C_Map = {
    GetAreaInfo = function(id) return M.AREAS[id] end,
    GetMapInfo = function(id) return M.MAPS[id] and { name = M.MAPS[id] } end,
  }
  _G.C_Texture = { GetAtlasInfo = function() return {} end }
  _G.CreateFrame = function()
    local f = newFrame()
    M.frames[#M.frames + 1] = f
    return f
  end
  _G.UIParent = newFrame()
  _G.UnitFactionGroup = function() return opts.faction or "Alliance" end
  _G.UnitRace = function() return "Race", opts.race or "Human" end
  _G.FACTION_ALLIANCE, _G.FACTION_HORDE = "Alliance", "Horde"
  _G.HBD_PINS_WORLDMAP_SHOW_PARENT, _G.HBD_PINS_WORLDMAP_SHOW_CONTINENT = 1, 2
  _G.SlashCmdList = {}
  _G.ForeverMapDB = opts.saved
  _G.print = function(msg) M.printed[#M.printed + 1] = msg end
  local pinsLib = {
    RemoveAllWorldMapIcons = function() M.pins.world = {} end,
    RemoveAllMinimapIcons = function() M.pins.minimap = {} end,
    AddWorldMapIconMap = function(_, _, icon, map, x, y, flag)
      M.pins.world[#M.pins.world + 1] = { stop = icon.group.points[1], group = icon.group, layer = icon.layer,
        map = map, x = x, y = y, flag = flag }
    end,
    AddMinimapIconMap = function(_, _, icon, map, x, y)
      M.pins.minimap[#M.pins.minimap + 1] = { stop = icon.group.points[1], group = icon.group, map = map, x = x, y = y }
    end,
  }
  -- HereBeDragons: every zone is its own 1000-yard square (its map ID as instance), on its own map only
  pinsLib.GetWorldCoordinatesFromZone = function(_, x, y, map) return x * 1000, y * 1000, map end
  pinsLib.GetZoneCoordinatesFromWorldInstance = function(_, x, y, inst, map)
    if inst == map then return x / 1000, y / 1000 end
  end
  _G.LibStub = function() return pinsLib end
  -- an open world map, when asked: opts.map = { width = canvas pixels, scale = zoom }
  M.hooks = {}
  _G.hooksecurefunc = function(_, method, fn) M.hooks[method] = fn end
  if opts.map then
    M.map = opts.map
    _G.WorldMapFrame = {
      GetMapID = function() return 1439 end,
      GetCanvas = function()
        return { GetWidth = function() return M.map.width end, GetHeight = function() return M.map.width end }
      end,
      GetCanvasScale = function() return M.map.scale end,
      OnMapChanged = function() end, OnCanvasScaleChanged = function() end,
    }
  else
    _G.WorldMapFrame = nil
  end

  local ns = {}
  for _, file in ipairs({ "Locales", "Util", "Layers", "Data/Transports", "Layers/Transports", "Pins", "Core" }) do
    local chunk = assert(loadfile("ForeverMap/" .. file .. ".lua"))
    chunk("ForeverMap", ns)
  end
  M.events = M.frames[#M.frames] -- Core's event frame is the last one made at load
  return ns
end

function M.fire(event, ...)
  M.events._scripts.OnEvent(M.events, event, ...)
end

-- Loads the addon and logs in.
function M.login(opts)
  local ns = M.load(opts)
  M.fire("ADDON_LOADED", "ForeverMap")
  M.fire("PLAYER_ENTERING_WORLD")
  return ns
end

return M
