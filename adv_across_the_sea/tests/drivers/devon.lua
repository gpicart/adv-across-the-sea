-- Devon's scenes about the POKéNAV: MR. STONE says where it is, and outside
-- the scientist adds MATCH CALL with no lesson; with MENU on CLASSIC both are
-- Emerald's.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/devon.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local OFFICE, STREET = "EM_RUSTBORO_CITY_DEVON_CORP_3F", "EM_RUSTBORO_CITY"
local POKENAV, HAS_CALLS, ADDED, SCIENTIST_GONE = 0x862, 303, 304, 844
local CITY, OFFICE_SCENE, LEAVING, DONE = 16474, 16527, 6, 7
local READ, TAPS = 320, 2500
local WHERE, ASKS, FEATURE = "the rest is in CONTESTS", "see your POKéPAD", "MATCH CALL"
local ITS_OWN = "Please select the POKéNAV" -- Emerald's, to whoever opens something else

local function menu() return require("src.ui.game3.start_menu") end

local function var(id, value)
  if value then M.Flags.setVar(M.Space.store, nil, id, value) end
  return M.Flags.getVar(M.Space.store, nil, id)
end

local function hears(text, shot)
  check(Kit.press("a", function() return Kit.wasSaid(text) end, TAPS), "it is said: " .. text)
  U.wait(READ)
  if shot then Kit.shot(shot) end
end

-- A text is heard whole from its first page.
local function turnPages(count, shot)
  for page = 1, count do
    Kit.tap("a", READ)
    Kit.shot(("%s-%d"):format(shot, page))
  end
end

local function turnMenu(to)
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do
    if row.id == "adv_across_the_sea.menu" then
      row.step(ctx, 1)
      equal(row.value(ctx), to, "MENU goes to")
    end
  end
end

local function before()
  Kit.finish("a")
  for _, flag in ipairs({ POKENAV, HAS_CALLS, ADDED, SCIENTIST_GONE }) do Kit.setFlag(flag, false) end
  var(OFFICE_SCENE, 0)
  Kit.go(OFFICE, 4, 5, "left") -- where the lift leaves whoever comes
end

local function outside()
  equal(var(CITY), LEAVING, "the scientist waits outside")
  local door
  for _, warp in ipairs(Kit.game.data.maps[STREET].warps) do
    if (warp.destMap or warp.map or ""):find("DEVON_CORP_1F") then door = door or warp end
  end
  if not check(door, "DEVON's door") then return end
  Kit.go(STREET, door.x, door.y + 1, "down")
end

local function given()
  before()
  hears(WHERE, "devon-1-stone")
  check(Kit.finish("a"), "MR. STONE's scene goes on to its end")
  check(Kit.flag(POKENAV), "with the POKéNAV given")
end

local function taught()
  outside()
  hears(ASKS, "devon-2-asks")
  turnPages(2, "devon-2-asks")
  hears(FEATURE, "devon-3-feature")
  turnPages(2, "devon-3-feature")
  check(Kit.press("a", function() return menu().open or Kit.wasSaid("get back to work") end, TAPS), "it goes on")
  check(not menu().open, "with no lesson")
  check(Kit.finish("a"), "to its end")
  check(Kit.flag(HAS_CALLS) and Kit.flag(ADDED) and Kit.flag(SCIENTIST_GONE), "MATCH CALL is there, and he is gone")
  equal(var(CITY), DONE, "the city's story goes on")
end

local function called()
  Kit.tap("start", 30)
  local ids = {}
  for _, entry in ipairs(menu().ENTRIES) do ids[entry.id] = entry end
  check(ids.phone and ids.map and ids.contests, "PHONE, MAP and CONTESTS are in the POKéPAD")
  Kit.shot("devon-5-pad")
  if ids.phone then ids.phone.onSelect() end
  U.wait(40)
  Kit.shot("devon-6-phone")
  Kit.tap("start", 20)
  Kit.tap("b", 20)
end

local function classic()
  turnMenu("CLASSIC")
  before()
  hears("indispensable tool")
  check(not Kit.wasSaid(WHERE), "with MENU on CLASSIC, MR. STONE says no more than in Emerald")
  Kit.finish("a")
  outside()
  hears(FEATURE)
  check(not Kit.wasSaid(ASKS), "the scientist has his own words")
  check(Kit.press("a", function() return menu().open end, TAPS), "and gives his lesson")
  U.wait(30)
  Kit.shot("devon-7-classic")
  check(menu()._tutorial and not Kit.wasSaid(ITS_OWN), "on Emerald's list")
end

return Kit.run("devon", { given, taught, called, classic })
