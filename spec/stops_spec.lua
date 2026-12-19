local H = require("spec.helpers")

describe("stop data", function()
  local ns = H.load()
  local kinds = {}
  for _, k in ipairs(ns.KINDS) do kinds[k] = true end

  it("has well-formed stops", function()
    assert.is_true(#ns.STOPS > 0)
    for i, s in ipairs(ns.STOPS) do
      local where = ("stop %d (%s)"):format(i, tostring(s.name))
      assert.is_number(s.map, where)
      assert.is_true(s.x > 0 and s.x < 100 and s.y > 0 and s.y < 100, where .. ": position in percent")
      assert.is_true(kinds[s.kind], where .. ": kind")
      assert.is_true(s.side == "A" or s.side == "H" or s.side == "N", where .. ": side")
      assert.is_string(s.name, where)
      assert.is_true(#s.to > 0, where .. ": destinations")
      for _, r in ipairs(s.to) do
        assert.is_number(r.map, where .. ": destination map")
        assert.is_string(r.name, where .. ": destination fallback name")
      end
    end
  end)

  it("has no two stops at the same place", function()
    local seen = {}
    for _, s in ipairs(ns.STOPS) do
      local key = ("%d:%.2f:%.2f"):format(s.map, s.x, s.y)
      assert.is_nil(seen[key], key)
      seen[key] = true
    end
  end)
end)

describe("locales", function()
  it("has a French string for every English one", function()
    local ns = H.load()
    for k in pairs(ns.LOCALES.enUS) do
      assert.is_string(ns.LOCALES.frFR[k], k)
    end
    for k in pairs(ns.LOCALES.frFR) do
      assert.is_string(ns.LOCALES.enUS[k], "unknown key " .. k)
    end
  end)

  it("keeps the same placeholders in French", function()
    local ns = H.load()
    for k, en in pairs(ns.LOCALES.enUS) do
      local _, a = en:gsub("%%s", "")
      local _, b = ns.LOCALES.frFR[k]:gsub("%%s", "")
      assert.are.equal(a, b, k)
    end
  end)
end)

describe("visibility", function()
  local ns = H.load()
  local settings = ns.InitDB({}).settings
  local alliance = { side = "A", skyborne = false }
  local function stop(t)
    t.kind = t.kind or "boat"
    return t
  end

  it("shows both factions' and own faction's stops, hides the other faction's", function()
    assert.is_true(ns.IsVisible(stop({ side = "N" }), settings, alliance))
    assert.is_true(ns.IsVisible(stop({ side = "A" }), settings, alliance))
    assert.is_false(ns.IsVisible(stop({ side = "H" }), settings, alliance))
  end)

  it("shows the other faction's stops when asked", function()
    settings.otherFaction = true
    assert.is_true(ns.IsVisible(stop({ side = "H" }), settings, alliance))
    settings.otherFaction = false
  end)

  it("shows Skyborne-only stops to Skyborne, or to everyone when asked", function()
    local s = stop({ side = "A", skyborne = true })
    assert.is_false(ns.IsVisible(s, settings, alliance))
    assert.is_true(ns.IsVisible(s, settings, { side = "A", skyborne = true }))
    settings.skyborneAll = true
    assert.is_true(ns.IsVisible(s, settings, alliance))
    settings.skyborneAll = false
  end)

  it("hides a kind that is switched off", function()
    settings.kinds.tram = false
    assert.is_false(ns.IsVisible(stop({ side = "N", kind = "tram" }), settings, alliance))
    settings.kinds.tram = true
  end)
end)

describe("tooltip", function()
  local function circuit(ns)
    for _, s in ipairs(ns.STOPS) do
      if s.map == 1439 and s.next then return s end
    end
  end

  it("lists the destinations with the game's place names, in French", function()
    local ns = H.load({ locale = "frFR" })
    local lines = ns.TooltipLines(circuit(ns))
    assert.are.equal("Auberdine", lines[1][1])
    assert.are.equal("Bateau vers Port de Menethil", lines[3][1])
    assert.are.equal("Les Paluns", lines[3].right)
    assert.are.equal("Escale suivante : Austrivage", lines[4][1])
    assert.are.equal("Nouveauté de WoW: Forever", lines[5][1])
  end)

  it("falls back to the English name when the game has none", function()
    local ns = H.load()
    local s = { map = 1, x = 1, y = 1, kind = "zeppelin", side = "H", area = 999999, name = "Undercity",
      to = { { area = 999998, name = "Orgrimmar", map = 2 } }, tower = true }
    local lines = ns.TooltipLines(s)
    assert.are.equal("Undercity zeppelin tower", lines[1][1])
    assert.are.equal("Zeppelin to Orgrimmar", lines[3][1])
    assert.are.equal("Zeppelin to Orgrimmar", ns.WaypointName(s))
  end)
end)
