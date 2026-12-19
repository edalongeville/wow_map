local H = require("spec.helpers")

describe("transport data", function()
  local ns = H.load()
  local layer = ns.Layer("transports")
  local kinds = {}
  for _, k in ipairs(layer.KINDS) do kinds[k] = true end

  it("has well-formed stops", function()
    assert.is_true(#layer.points > 0)
    for i, s in ipairs(layer.points) do
      local where = ("stop %d (%s)"):format(i, tostring(s.name))
      assert.is_number(s.map, where)
      assert.is_true(s.x > 0 and s.x < 100 and s.y > 0 and s.y < 100, where .. ": position in percent")
      assert.is_true(kinds[s.kind], where .. ": kind")
      assert.is_true(s.side == "A" or s.side == "H" or s.side == "N", where .. ": side")
      assert.is_string(s.name, where)
      assert.is_not_nil(layer.Art(s), where .. ": art")
      assert.is_true(#s.to > 0, where .. ": destinations")
      for _, r in ipairs(s.to) do
        assert.is_number(r.map, where .. ": destination map")
        assert.is_string(r.name, where .. ": destination fallback name")
      end
    end
  end)

  it("has no two stops at the same place", function()
    local seen = {}
    for _, s in ipairs(layer.points) do
      local key = ("%d:%.2f:%.2f"):format(s.map, s.x, s.y)
      assert.is_nil(seen[key], key)
      seen[key] = true
    end
  end)
end)

describe("transport filters", function()
  local ns = H.load()
  local layer = ns.Layer("transports")
  local settings = ns.InitDB({}).settings
  local ls = settings.layers.transports
  local alliance = { side = "A", skyborne = false }

  it("shows Skyborne-only stops to Skyborne, or to everyone when asked", function()
    local s = { kind = "portal", side = "A", skyborne = true }
    assert.is_false(ns.IsVisible(layer, s, settings, alliance))
    assert.is_true(ns.IsVisible(layer, s, settings, { side = "A", skyborne = true }))
    ls.skyborneAll = true
    assert.is_true(ns.IsVisible(layer, s, settings, alliance))
    ls.skyborneAll = false
  end)

  it("hides a kind that is switched off", function()
    ls.kinds.tram = false
    assert.is_false(ns.IsVisible(layer, { kind = "tram", side = "N" }, settings, alliance))
    ls.kinds.tram = true
  end)
end)

describe("transport tooltip", function()
  local function circuit(ns)
    for _, s in ipairs(ns.Layer("transports").points) do
      if s.map == 1439 and s.next then return s end
    end
  end

  it("lists the destinations with the game's place names, in French", function()
    local ns = H.load({ locale = "frFR" })
    local lines = ns.TooltipLines(ns.Layer("transports"), circuit(ns))
    assert.are.equal("Auberdine", lines[1][1])
    assert.are.equal("Alliance", lines[2][1])
    assert.are.equal("Bateau vers Port de Menethil", lines[3][1])
    assert.are.equal("Les Paluns", lines[3].right)
    assert.are.equal("Escale suivante : Austrivage", lines[4][1])
    assert.are.equal(" ", lines[5][1])
    assert.are.equal("Sombrivage", lines[6][1])
    assert.are.equal("Clic droit : placer un point de navigation", lines[7][1])
  end)

  it("falls back to the English name when the game has none", function()
    local ns = H.load()
    local layer = ns.Layer("transports")
    local s = { map = 1, x = 1, y = 1, kind = "zeppelin", side = "H", area = 999999, name = "Undercity",
      to = { { area = 999998, name = "Orgrimmar", map = 2 }, { name = "Grom'gol", map = 3 } }, tower = true }
    local lines = ns.TooltipLines(layer, s)
    assert.are.equal("Undercity zeppelin tower", lines[1][1])
    assert.are.equal("Zeppelin to Orgrimmar", lines[3][1])
    assert.are.equal("Zeppelin to Grom'gol", lines[4][1])
    assert.are.equal("Undercity zeppelin tower", ns.WaypointName(layer, s))
    s.to = { s.to[1] }
    assert.are.equal("Zeppelin to Orgrimmar", ns.WaypointName(layer, s))
  end)

  it("says when a stop is for Skyborne only", function()
    local ns = H.load()
    local s = { map = 1, x = 1, y = 1, kind = "portal", side = "A", name = "Citadel", skyborne = true,
      to = { { name = "Stormwind City", map = 2 } } }
    assert.are.equal("Skyborne only", ns.TooltipLines(ns.Layer("transports"), s)[3][1])
  end)
end)

describe("/fmap transports try", function()
  it("replaces a kind's icon, keeps the case of an atlas name, and goes back to the default", function()
    local ns = H.login()
    local layer = ns.Layer("transports")
    local boat
    for _, s in ipairs(layer.points) do
      if s.kind == "boat" then boat = s break end
    end
    local default = layer.Art(boat)
    SlashCmdList.FOREVERMAP("transports try boat 123456")
    assert.are.equal(123456, layer.Art(boat))
    SlashCmdList.FOREVERMAP("Transports Try Boat TaxiNode_Neutral")
    assert.are.equal("TaxiNode_Neutral", layer.Art(boat))
    assert.is_true(#H.pins.world > 0)
    SlashCmdList.FOREVERMAP("transports try boat")
    assert.are.equal(default, layer.Art(boat))
  end)

  it("prints its help for an unknown kind", function()
    H.login()
    SlashCmdList.FOREVERMAP("transports try ship 1")
    assert.matches("transports try <boat", H.printed[#H.printed], 1, true)
  end)
end)
