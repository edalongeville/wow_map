local H = require("spec.helpers")

describe("layer registry", function()
  it("registers the transports layer", function()
    local ns = H.load()
    assert.are.equal("transports", ns.layers[1].id)
    assert.are.equal(ns.layers[1], ns.Layer("transports"))
  end)

  it("refuses a second layer with the same id, or one without its functions", function()
    local ns = H.load()
    assert.has_error(function()
      ns.RegisterLayer({ id = "transports", points = {}, Art = print, Title = print, Lines = print })
    end)
    assert.has_error(function() ns.RegisterLayer({ id = "x", points = {} }) end)
    assert.has_no_error(function() ns.RegisterLayer({ id = "y", points = {}, Title = print, Lines = print }) end)
  end)

  it("gives every layer the shared settings, and keeps its own", function()
    local ns = H.load()
    ns.RegisterLayer({ id = "vendors", order = 20, points = {}, Art = print, Title = print, Lines = print,
      defaults = { onlyMine = true } })
    local s = ns.InitDB({}).settings
    for _, id in ipairs({ "transports", "vendors" }) do
      for k, v in pairs(ns.SHARED_DEFAULTS) do assert.are.equal(v, s.layers[id][k], id .. "." .. k) end
    end
    assert.is_true(s.layers.vendors.onlyMine)
    assert.is_true(s.layers.transports.kinds.boat)
    assert.are.equal("vendors", ns.layers[2].id)
  end)

  it("does not share the defaults' tables between saved settings", function()
    local ns = H.load()
    local a = ns.InitDB({}).settings
    a.layers.transports.kinds.boat = false
    local b = ns.InitDB({}).settings
    assert.is_true(b.layers.transports.kinds.boat)
  end)
end)

describe("shared visibility", function()
  local ns = H.load()
  local layer = ns.Layer("transports")
  local settings = ns.InitDB({}).settings
  local ls = settings.layers.transports
  local alliance = { side = "A", skyborne = false }
  local function stop(t)
    t.kind = t.kind or "boat"
    return t
  end

  it("shows both factions' and own faction's points, hides the other faction's", function()
    assert.is_true(ns.IsVisible(layer, stop({ side = "N" }), settings, alliance))
    assert.is_true(ns.IsVisible(layer, stop({ side = "A" }), settings, alliance))
    assert.is_false(ns.IsVisible(layer, stop({ side = "H" }), settings, alliance))
  end)

  it("shows the other faction's points when asked, per layer", function()
    ls.otherFaction = true
    assert.is_true(ns.IsVisible(layer, stop({ side = "H" }), settings, alliance))
    ls.otherFaction = false
  end)

  it("hides everything of a disabled layer", function()
    ls.enabled = false
    assert.is_false(ns.IsVisible(layer, stop({ side = "N" }), settings, alliance))
    ls.enabled = true
  end)
end)

describe("locales", function()
  it("has a French string for every English one", function()
    local ns = H.load()
    for k in pairs(ns.LOCALES.enUS) do assert.is_string(ns.LOCALES.frFR[k], k) end
    for k in pairs(ns.LOCALES.frFR) do assert.is_string(ns.LOCALES.enUS[k], "unknown key " .. k) end
  end)

  it("keeps the same placeholders in French", function()
    local ns = H.load()
    for k, en in pairs(ns.LOCALES.enUS) do
      local _, a = en:gsub("%%s", "")
      local _, b = ns.LOCALES.frFR[k]:gsub("%%s", "")
      assert.are.equal(a, b, k)
    end
  end)

  it("has every layer's label and help", function()
    local ns = H.load()
    for _, layer in ipairs(ns.layers) do
      assert.is_string(ns.LOCALES.enUS[layer.label], layer.id)
      if layer.help then assert.is_string(ns.LOCALES.enUS[layer.help], layer.id) end
    end
  end)
end)
