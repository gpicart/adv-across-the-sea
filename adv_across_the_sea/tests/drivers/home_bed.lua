-- The bed of the player's houses with Advance Day, by the buttons: it asks
-- until when to sleep as the one of the player's room; with DAY LENGTH on
-- REAL it is a rest.  With the folder of adv_day (gpicart/adv-day):
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_bed.lua <adv_day>
--
-- SHOT_DIR gets pictures of the question and of waking up.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local Choice = require("src.ui.game3.choice")
local MENU = "MORNING DAY NIGHT CANCEL"
local CANCEL = 3

local function day() return Kit.game.mods.exports.adv_day end
local function isMenu() return Choice.active and table.concat(Choice.options, " ") == MENU or false end
local function isFree() return not M.Message.isOpen() and not Choice.active end

local function hurt()
  if #Kit.session().party == 0 then M.Party.giveMon(Kit.session(), 25, 30) end
  Kit.session().party[1].hp = 1
end

local function lieDown(bed)
  hurt()
  Kit.go(bed.map, bed.x, bed.y, bed.facing)
  Kit.finish("a") -- the note of the first visit
  Kit.tap("a", 60)
end

-- `index`: the answer's, from 0; nil to leave with B.
local function answer(index)
  for _ = 1, index or 0 do Kit.tap("down", 8) end
  Kit.tap(index and "a" or "b", 30)
end

local function asks(bed)
  local name = bed.name
  day().setTime(7)
  lieDown(bed)
  Kit.check(isMenu(), name .. ": it asks until when")
  Kit.shot(name .. "-asks")
  answer(2)
  Kit.check(Kit.waitFor(function() return M.Message.isOpen() end, 1500), name .. ": one wakes up")
  U.wait(90)
  Kit.shot(name .. "-woke")
  Kit.finish("a")
  Kit.equal(day().hour(), 20, name .. ": at the hour chosen")
  Kit.check(Kit.session().party[1].hp > 1, name .. ": healed")
  Kit.check(not Kit.wasSaid("Do you want to rest"), name .. ": and asked only once")
  Kit.step(bed.away)
  Kit.check(Kit.where() ~= ("%s %d,%d"):format(bed.map, bed.x, bed.y), name .. ": and walks away")
end

local function leaves(bed, how, index)
  day().setTime(7)
  lieDown(bed)
  Kit.check(isMenu(), "it asks")
  answer(index)
  U.wait(30)
  Kit.check(isFree(), bed.name .. ": " .. how .. " leaves")
  Kit.equal(day().hour(), 7, "the hour as it was")
  Kit.equal(Kit.session().party[1].hp, 1, "and nobody slept")
end

local function rests(bed)
  local before = day().option("dayLength")
  day().setOption("dayLength", "real")
  lieDown(bed)
  Kit.check(not isMenu() and Kit.wasSaid("Do you want to rest"), bed.name .. ": with REAL, a rest")
  Kit.finish("b")
  day().setOption("dayLength", before)
end

local function tryBed(bed)
  return function()
    asks(bed)
    leaves(bed, "B", nil)
    leaves(bed, "CANCEL", CANCEL)
    rests(bed)
  end
end

return Kit.run("home_bed", {
  tryBed({ name = "celadon", map = "FR_CELADON_HOME", x = 2, y = 2, facing = "left", away = "down" }),
  Kit.inJohto(tryBed({ name = "route40", map = "JO_ROUTE_40_HOME", x = 10, y = 2, facing = "right", away = "down" })),
})
