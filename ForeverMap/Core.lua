-- Saved settings, the player's faction and race, events and the /fmap command.
local ADDON, ns = ...
local L = ns.L

local DEFAULTS = {
  minimap = true,
  continent = true,
  otherFaction = false,
  skyborneAll = false,
  scale = 1.4,
  kinds = { boat = true, zeppelin = true, skycutter = true, tram = true, portal = true },
}
ns.MIN_SCALE, ns.MAX_SCALE = 0.5, 3

local function Copy(t)
  local c = {}
  for k, v in pairs(t) do c[k] = type(v) == "table" and Copy(v) or v end
  return c
end

-- Fills the missing settings with their defaults; drops values of the wrong type.
function ns.InitDB(saved)
  local db = type(saved) == "table" and saved or {}
  local s = type(db.settings) == "table" and db.settings or {}
  for k, v in pairs(DEFAULTS) do
    if type(s[k]) ~= type(v) then s[k] = type(v) == "table" and Copy(v) or v end
  end
  for kind, v in pairs(DEFAULTS.kinds) do
    if type(s.kinds[kind]) ~= "boolean" then s.kinds[kind] = v end
  end
  if s.scale < ns.MIN_SCALE or s.scale > ns.MAX_SCALE then s.scale = DEFAULTS.scale end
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

local TOGGLES = {
  minimap = { key = "minimap", label = "Minimap icons" },
  continent = { key = "continent", label = "Continent maps" },
  faction = { key = "otherFaction", label = "Other faction's routes" },
  skyborne = { key = "skyborneAll", label = "Skyborne routes on every character" },
}

function ns.Command(msg)
  local cmd, arg = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  local s = ns.settings
  local toggle = TOGGLES[cmd]
  if toggle then
    s[toggle.key] = not s[toggle.key]
    ns.Print(L["%s: %s."]:format(L[toggle.label], OnOff(s[toggle.key])))
  elseif s.kinds[cmd] ~= nil then
    s.kinds[cmd] = not s.kinds[cmd]
    ns.Print(L["%s: %s."]:format(L[ns.KIND_LABEL[cmd]], OnOff(s.kinds[cmd])))
  elseif cmd == "scale" then
    local n = tonumber(arg)
    if not n or n < ns.MIN_SCALE or n > ns.MAX_SCALE then
      ns.Print(L["Icon scale must be between %s and %s."]:format(ns.MIN_SCALE, ns.MAX_SCALE))
      return
    end
    s.scale = n
    ns.Print(L["Icon scale set to %s."]:format(n))
  elseif cmd == "reset" then
    ForeverMapDB = ns.InitDB({})
    ns.Print(L["Settings reset."])
  else
    ns.Print(L["HELP"])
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
