-- The WHIRL ISLANDS by the buttons: the whirlpools of Route 41, the ways
-- between the islands, the falls, the feather of the DIRECTOR, and LUGIA.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/whirl_islands.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, look = J.Kit, J.flag, J.look
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local SEA, ISLAND = "JO_ROUTE_41", "JO_WHIRL_ISLAND_"
local STILL, SURF = 30, 57 -- frames for a picture to settle, and the number of a move
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE" }

local function setUp()
  J.begin(SEA, 12, 18)
  for _, badge in ipairs(BADGES) do Kit.setFlag(J.flagId(badge)) end
  M.Session.party[1].moves[1] = { id = SURF, pp = 15, ppUps = 0 }
end

local function give(item)
  M.Bag.add(M.Session.bag, require("mods.adv_across_the_sea.src.JohtoItems").numbers()[item], 1)
end

local function swimAt(place, x, y, way)
  Kit.go(place, x, y, way)
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
end

local function whirlpool()
  swimAt(SEA, 23, 14, "up")
  Kit.shot("sea")
  swimAt(SEA, 22, 13, "up")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("Nobody could swim"), "the whirlpool closes the way")
  Kit.finish("a")
  give("ITEM_SEA_CHARM")
  Kit.setFlag(J.flagId("GLACIER_BADGE"))
  Kit.tap("a", 60)
  Kit.shot("whirlpool")
  Kit.finish("a")
  Kit.check(flag("ROUTE_41_CALM_1"), "the SEA CHARM calms it")
  U.wait(STILL)
  Kit.shot("calm")
end

local function islands()
  local mouths = { { 12, 18, "NW" }, { 36, 20, "NE" }, { 12, 38, "SW" }, { 36, 46, "SE" } }
  for _, at in ipairs(mouths) do
    Kit.go(SEA, at[1], at[2], "up")
    U.wait(STILL)
    Kit.shot("mouth-" .. at[3])
    J.through(SEA, at[1], at[2], "up", ISLAND .. at[3], "into the island of the " .. at[3])
    Kit.shot("inside-" .. at[3])
    Kit.step("down")
    Kit.waitFor(function() return M.Map.current == SEA and not M.Warp._busy end, 300)
    Kit.equal(Kit.where(), ("%s %d,%d"):format(SEA, at[1], at[2]), "and out of it")
  end
end

-- Every ladder: from beside it, onto it, and to its other end.
local LADDERS = { { "NW", 4, 3, "right", "B1F" }, { "NW", 4, 15, "left", "SW" }, { "NW", 6, 15, "right", "CAVE" },
  { "NE", 17, 4, "up", "B1F" }, { "NE", 12, 11, "right", "B1F" }, { "SW", 16, 3, "right", "B1F" },
  { "SW", 4, 3, "left", "B1F" }, { "SW", 16, 15, "right", "B2F" }, { "SE", 5, 4, "up", "B1F" },
  { "CAVE", 6, 5, "right", "CAVE" }, { "B1F", 17, 22, "up", "CAVE" }, { "B1F", 24, 21, "right", "B2F" },
  { "B1F", 12, 27, "right", "B2F" }, { "B2F", 10, 5, "right", "B1F" }, { "B2F", 6, 12, "right", "B1F" },
  { "B2F", 12, 31, "right", "SW" }, { "B2F", 7, 26, "up", "CHAMBER" }, { "B1F", 30, 29, "right", "SE" } }
local function ladders()
  for _, row in ipairs(LADDERS) do
    if row[1] ~= row[5] then
      J.through(ISLAND .. row[1], row[2], row[3], row[4], ISLAND .. row[5], row[1] .. " to " .. row[5])
    end
  end
end

local function light() Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_USE_FLASH) end

local function floors()
  light()
  look(ISLAND .. "B1F", { { 5, 7 }, { 10, 15 }, { 24, 8 }, { 34, 15 }, { 4, 22 }, { 18, 25 }, { 24, 29 }, { 33, 28 } },
    "b1f")
  look(ISLAND .. "B2F", { { 9, 5 }, { 8, 12 }, { 7, 27 }, { 11, 31 } }, "b2f")
  look(ISLAND .. "SW", { { 5, 4 }, { 5, 14 } }, "sw")
end

local function falls()
  light()
  swimAt(ISLAND .. "B2F", 12, 11, "down")
  Kit.shot("falls-top")
  for _ = 1, 3 do Kit.step("down") end
  Kit.waitFor(function() return M.Player.cellY >= 26 end, 600)
  U.wait(60)
  Kit.shot("falls-foot")
  Kit.check(M.Player.cellY >= 26, "down the falls to " .. Kit.where())
end

local function director()
  Kit.setFlag(J.flagId("FALSE_DIRECTOR_OFF"))
  Kit.setFlag(J.flagId("DIRECTOR_OFF_OFFICE"), false)
  J.meets("JO_RADIO_TOWER_5F", "directorSeated", "director-before")
  Kit.equal(J.has("ITEM_SILVER_WING"), 0, "nothing for who is no CHAMPION")
  Kit.setFlag(J.flagId("CHAMPION"))
  J.meets("JO_RADIO_TOWER_5F", "directorSeated", "director")
  Kit.equal(J.has("ITEM_SILVER_WING"), 1, "the SILVER WING")
  Kit.check(not flag("LUGIA_OFF_ISLANDS"), "LUGIA is under the islands")
end

local function lugia()
  Story.setLevel(M.Session.party[1], 100)
  Kit.setFlag(J.flagId("LUGIA_OFF_ISLANDS"))
  Kit.go(ISLAND .. "CHAMBER", 9, 12, "up")
  U.wait(STILL)
  Kit.shot("chamber-empty")
  Kit.setFlag(J.flagId("LUGIA_OFF_ISLANDS"), false)
  swimAt(ISLAND .. "CHAMBER", 9, 8, "up")
  Kit.shot("chamber")
  swimAt(ISLAND .. "CHAMBER", 9, 6, "up")
  Kit.tap("a", 60)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(400)
  Kit.shot("lugia")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  Kit.check(flag("LUGIA_MET") and flag("LUGIA_OFF_ISLANDS"), "beaten, it is gone")
  Kit.shot("after")
end

local PARTS = { whirlpool = whirlpool, islands = islands, ladders = ladders, floors = floors, falls = falls,
  director = director, lugia = lugia }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("whirl islands", only and { setUp, only }
  or { setUp, whirlpool, islands, ladders, floors, falls, director, lugia })
