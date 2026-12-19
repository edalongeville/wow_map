-- Saved settings, the player's faction and race, events and the /fmap command.
local ADDON, ns = ...
local L = ns.L

local DEFAULT_SCALE = 1.4
ns.MIN_SCALE, ns.MAX_SCALE = 0.5, 3

-- Puts `defaults` into `t` where `t` has nothing of the same type (recursively).
local function Fill(t, defaults)
  for k, v in pairs(defaults) do
    if type(v) == "table" then
      if type(t[k]) ~= "table" then t[k] = {} end
      Fill(t[k], v)
    elseif type(t[k]) ~= type(v) then
      t[k] = v
    end
  end
end

-- Fills the missing settings with their defaults; drops values of the wrong type.
-- settings = { scale, layers = { [layer id] = { enabled, minimap, continent, otherFaction, <layer's own> } } }
function ns.InitDB(saved)
  local db = type(saved) == "table" and saved or {}
  local s = type(db.settings) == "table" and db.settings or {}
  if type(s.scale) ~= "number" or s.scale < ns.MIN_SCALE or s.scale > ns.MAX_SCALE then s.scale = DEFAULT_SCALE end
  if type(s.style) ~= "number" or s.style < 0 or s.style > ns.STYLES then s.style = 1 end
  if type(s.layers) ~= "table" then s.layers = {} end
  for _, layer in ipairs(ns.layers) do
    if type(s.layers[layer.id]) ~= "table" then s.layers[layer.id] = {} end
    Fill(s.layers[layer.id], ns.SHARED_DEFAULTS)
    if layer.defaults then Fill(s.layers[layer.id], layer.defaults) end
  end
  db.settings = s
  ns.settings = s
  return db
end

local player = { side = nil, skyborne = false }
function ns.Player() return player end

local function UpdatePlayer()
  local faction = ns.Try(UnitFactionGroup, "player")
  player.side = (faction == "Alliance" and "A") or (faction == "Horde" and "H") or nil
  local _, raceFile = ns.Try(UnitRace, "player")
  player.skyborne = type(raceFile) == "string" and raceFile:find("Skyborne", 1, true) ~= nil
end

local function OnOff(v) return v and L["on"] or L["off"] end

-- /fmap <layer> <word>: the switches every layer has.
local SHARED_COMMANDS = {
  minimap = { key = "minimap", label = "Minimap icons" },
  continent = { key = "continent", label = "Continent maps" },
  faction = { key = "otherFaction", label = "Other faction's points" },
}

local function Help(layer)
  if layer and layer.help then
    ns.Print(L[layer.help])
    return
  end
  local ids = {}
  for _, l in ipairs(ns.layers) do ids[#ids + 1] = l.id end
  ns.Print(L["HELP"]:format(table.concat(ids, ", ")))
end

-- Returns whether a setting changed.
local function LayerCommand(layer, arg)
  local word, rest = arg:match("^(%S*)%s*(.-)$")
  word = word:lower()
  local ls = ns.settings.layers[layer.id]
  local name = L[layer.label]
  local shared = SHARED_COMMANDS[word]
  if word == "" then
    ls.enabled = not ls.enabled
    ns.Print(L["%s: %s."]:format(name, OnOff(ls.enabled)))
  elseif shared then
    ls[shared.key] = not ls[shared.key]
    ns.Print(L["%s: %s."]:format(name .. " - " .. L[shared.label], OnOff(ls[shared.key])))
  elseif layer.commands and layer.commands[word] then
    ns.Print(name .. " - " .. layer.commands[word](ls, rest))
  else
    Help(layer)
    return false
  end
  return true
end

function ns.Command(msg)
  local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  local layer = ns.Layer(cmd)
  if layer then
    if not LayerCommand(layer, arg) then return end
  elseif cmd == "scale" then
    local n = tonumber(arg)
    if not n or n < ns.MIN_SCALE or n > ns.MAX_SCALE then
      ns.Print(L["Icon scale must be between %s and %s."]:format(ns.MIN_SCALE, ns.MAX_SCALE))
      return
    end
    ns.settings.scale = n
    ns.Print(L["Icon scale set to %s."]:format(n))
  elseif cmd == "style" then
    local n = tonumber(arg)
    if not n or n ~= math.floor(n) or n < 0 or n > ns.STYLES then
      ns.Print(L["Icon style must be between 0 and %d."]:format(ns.STYLES))
      return
    end
    ns.settings.style = n
    ns.Print(L["Icon style %d."]:format(n))
  elseif cmd == "reset" then
    ForeverMapDB = ns.InitDB({})
    ns.Print(L["Settings reset."])
  else
    Help()
    return
  end
  ns.RefreshPins()
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" then
    if name ~= ADDON then return end
    ForeverMapDB = ns.InitDB(ForeverMapDB)
    frame:UnregisterEvent("ADDON_LOADED")
  elseif event == "PLAYER_ENTERING_WORLD" then
    UpdatePlayer()
    ns.RefreshPins()
  end
end)

SLASH_FOREVERMAP1 = "/fmap"
SlashCmdList.FOREVERMAP = ns.Command
