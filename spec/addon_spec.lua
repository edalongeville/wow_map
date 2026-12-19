local H = require("spec.helpers")

local function count(list, pred)
  local n = 0
  for _, e in ipairs(list) do
    if pred(e) then n = n + 1 end
  end
  return n
end

describe("saved settings", function()
  it("fills defaults and repairs bad values", function()
    local ns = H.load()
    local db = ns.InitDB({ settings = { minimap = "yes", scale = 99, kinds = { boat = false } } })
    assert.is_true(db.settings.minimap)
    assert.are.equal(1.4, db.settings.scale)
    assert.is_false(db.settings.kinds.boat)
    assert.is_true(db.settings.kinds.tram)
  end)
end)

describe("pins", function()
  it("puts the player's faction's and both factions' stops on the maps at login", function()
    H.login({ faction = "Alliance" })
    assert.is_true(#H.pins.world > 0)
    assert.are.equal(#H.pins.world, #H.pins.minimap)
    assert.are.equal(0, count(H.pins.world, function(p) return p.stop.side == "H" end))
    assert.are.equal(0, count(H.pins.world, function(p) return p.stop.skyborne end))
    for _, p in ipairs(H.pins.world) do
      assert.is_true(p.x > 0 and p.x < 1 and p.y > 0 and p.y < 1)
      assert.are.equal(2, p.flag) -- continent maps on by default
    end
  end)

  it("shows Skyborne-only stops to a Skyborne character", function()
    H.login({ faction = "Alliance", race = "Skyborne" })
    assert.is_true(count(H.pins.world, function(p) return p.stop.skyborne end) > 0)
  end)
end)

describe("/fmap", function()
  it("toggles the minimap icons", function()
    local ns = H.login()
    SlashCmdList.FOREVERMAP("minimap")
    assert.is_false(ns.settings.minimap)
    assert.are.equal(0, #H.pins.minimap)
    assert.is_true(#H.pins.world > 0)
  end)

  it("toggles the other faction's routes", function()
    H.login({ faction = "Alliance" })
    SlashCmdList.FOREVERMAP("faction")
    assert.is_true(count(H.pins.world, function(p) return p.stop.side == "H" end) > 0)
  end)

  it("hides a kind", function()
    H.login()
    SlashCmdList.FOREVERMAP("tram")
    assert.are.equal(0, count(H.pins.world, function(p) return p.stop.kind == "tram" end))
  end)

  it("limits the icon scale", function()
    local ns = H.login()
    SlashCmdList.FOREVERMAP("scale 9")
    assert.are.equal(1.4, ns.settings.scale)
    SlashCmdList.FOREVERMAP("scale 2")
    assert.are.equal(2, ns.settings.scale)
  end)

  it("keeps the continent setting through a reset to defaults", function()
    local ns = H.login()
    SlashCmdList.FOREVERMAP("continent")
    assert.is_false(ns.settings.continent)
    assert.are.equal(1, H.pins.world[1].flag)
    SlashCmdList.FOREVERMAP("reset")
    assert.is_true(ns.settings.continent)
    assert.is_true(ForeverMapDB.settings.continent)
  end)

  it("prints the help for an unknown command", function()
    H.login()
    SlashCmdList.FOREVERMAP("")
    assert.matches("/fmap minimap", H.printed[#H.printed], 1, true)
  end)
end)
