-- Teachy TV and the Fame Checker inside Emerald: every lesson to its end, and
-- the Fame Checker's people.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/lessons.lua
--
-- DRIVER_SHARDS=2 plays half of the lessons in each run.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check = Kit.U, Kit.M, Kit.check

local TEACHY_TV, FAME_CHECKER, LESSONS, PEOPLE, FACTS, KNOWN = 366, 363, 4, 16, 6, 2

local function closed() return not M.Stack.top() end

local function use(item, frames)
  local session = Kit.session()
  M.Bag.add(session.bag, item, 1)
  require("src.core.game3.item_use").useField(session, session.bag, item)
  U.wait(frames)
end

local function people()
  local checker = require("src.core.game3.fame_checker")
  for person = 0, PEOPLE - 1 do
    for fact = 0, FACTS - 1 do checker.setFlavorText(person, fact) end
    checker.updatePickState(person, KNOWN)
  end
  use(FAME_CHECKER, 90)
  Kit.shot("lessons-fame-list")
  for _, button in ipairs({ "a", "start", "a" }) do Kit.tap(button, 60) end
  Kit.shot("lessons-fame-person")
  check(Kit.press("b", closed, 30), "the Fame Checker closes")
end

-- One lesson, with its battle; it ends on the list again.
local function lesson(row)
  local tv = require("src.ui.game3.teachy_tv")
  for _ = 1, LESSONS do Kit.tap("up", 15) end
  for _ = 1, row do Kit.tap("down", 15) end
  Kit.tap("a", 60)
  local pictured, done = false, false
  for _ = 1, 1500 do
    Kit.tap("a", 10)
    if M.Battle._st and tv.suspended and not pictured then
      pictured = true
      U.wait(200)
      Kit.shot("lessons-" .. row)
    end
    done = tv.state == "list" and tv.open and not tv.suspended
    if done then break end
  end
  check(done, "lesson " .. row .. " ends")
end

local function lessons()
  local shard, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  use(TEACHY_TV, 150)
  for row = 0, LESSONS - 1 do
    if row % of == tonumber(shard) then lesson(row) end
  end
  check(Kit.press("b", closed, 30), "Teachy TV closes")
end

return Kit.run("lessons", { function() Kit.go("FR_VIRIDIAN_CITY", 26, 27) end, people, lessons })
