-- AUTOSAVE with the buttons: the copy after a change of map and after a
-- battle, the row in the title's menu, continuing from the copy and from the
-- save, in Hoenn and in Kanto.  Fails where the player's save changes.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/autosave.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local TREECKO, LONGEST = 277, 0.1 -- seconds that a copy may take
local SaveData, options

local function onDisk() return SaveData.readSlotSource("emerald", SaveData.activeSlot("emerald")) end

local function find(ending)
  for path, found in pairs(package.loaded) do
    if tostring(path):find(ending .. "$") then return found end
  end
end

local copies, slowest = 0, 0
local function watch()
  SaveData = require("src.core.SaveData")
  local AutoSave, Options = find("src.AutoSave"), find("src.RegionOptions")
  local keep, get = AutoSave.keep, Options.get
  function AutoSave.keep(self, ...)
    local from = love.timer.getTime()
    local ok = keep(self, ...)
    slowest = math.max(slowest, love.timer.getTime() - from)
    copies = copies + (ok and 1 or 0)
    return ok
  end
  function Options.get(self, ...)
    options = self
    return get(self, ...)
  end
end

local function setOption(value)
  for _, row in ipairs(options.ROWS) do
    if row.key == "autosave" and options:get("autosave") ~= value then options:step(row, 1) end
  end
end

-- A save tells its time in seconds.
local function nextSecond()
  local now = os.time()
  Kit.waitFor(function() return os.time() > now + 1 end, 9000)
end

-- To the title and its menu, by START.
local function toMenu()
  local Boot, Modules = require("src.ui.game3.boot"), require("src.ui.game3.boot_modules")
  Kit.game.softResetRequested = true
  Kit.atTitle()
  Modules.enterTitle(Boot, Kit.game.boot)
  local function title() return Kit.game.boot.custom.title end
  Kit.waitFor(function() return title() and title().phase == "phase3" end, 900)
  U.wait(4)
  Kit.tap("start", 8)
  Kit.waitFor(function() return Kit.game.boot.custom.menu end, 300)
  U.wait(40)
  return Kit.game.boot.custom.menu
end

local function choose(row, name)
  local menu = toMenu()
  equal(menu.items[2], "AUTOSAVE", "the menu has AUTOSAVE")
  equal(menu.cursor, 1, "with the cursor on CONTINUE")
  for _ = 2, row do Kit.tap("down", 10) end
  Kit.shot("autosave-" .. name)
  Kit.tap("a", 5)
  check(Kit.waitFor(function() return Kit.game.phase == "field" and M.Map.current end, 900), "and the game goes on")
  U.wait(60)
end

local function begin()
  watch()
  SaveData.setActiveSlot("emerald", SaveData.createSlot("emerald"))
  Kit.session().meta.playthroughId = nil
  M.Party.giveMon(Kit.session(), TREECKO, 50)
  Kit.go("EM_LITTLEROOT_TOWN", 10, 10)
  Kit.finish()
  U.wait(30)
end

local function withoutSave()
  check(copies > 0, "a new game is kept before the first SAVE")
  equal(onDisk(), nil, "which leaves no save")
  local menu = toMenu()
  equal(menu.items[1], "AUTOSAVE", "the title offers it")
  Kit.shot("autosave-alone")
  Kit.tap("a", 5)
  Kit.waitFor(function() return Kit.game.phase == "field" and M.Map.current end, 900)
  U.wait(60)
  equal(M.Map.current, "EM_LITTLEROOT_TOWN", "and it goes on there")
end

-- Walks into `map`, and continues from the copy and then from the save.
local function onMap(map, x, y, name)
  Kit.game:saveGame()
  local before, from, had = onDisk(), M.Map.current, copies
  nextSecond()
  Kit.go(map, x, y)
  Kit.finish()
  U.wait(30)
  check(copies > had, "a copy is made in " .. map)
  check(onDisk() == before, "and the save is the same, byte for byte")
  choose(2, name)
  equal(M.Map.current, map, "AUTOSAVE goes on in the new map")
  check(onDisk() == before, "and the save is still the same")
  choose(1, name .. "-continue")
  equal(M.Map.current, from, "CONTINUE goes on where it was saved")
end

local function hoenn() onMap("EM_ROUTE102", 10, 10, "hoenn") end
local function kanto() onMap("FR_PALLET_TOWN", 8, 12, "kanto") end
local function johto() onMap("JO_NEW_BARK_TOWN", 12, 10, "johto") end

local function afterBattle()
  local had = copies
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = 288, level = 2 }, {})
  check(Kit.waitFor(M.Battle.isActive, 600), "a battle")
  U.wait(60)
  equal(copies, had, "nothing is kept during it")
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 600)
  Kit.finish()
  U.wait(30)
  check(copies > had, "a battle leaves a copy")
end

local function afterSave()
  nextSecond()
  Kit.game:saveGame()
  equal(toMenu().items[2], "NEW_GAME", "after SAVE there is nothing newer to offer")
  Kit.tap("a", 5)
  Kit.waitFor(function() return Kit.game.phase == "field" and M.Map.current end, 900)
  U.wait(60)
end

local function off()
  setOption("off")
  local had = copies
  Kit.go("EM_ROUTE101", 10, 10)
  Kit.finish()
  U.wait(30)
  equal(copies, had, "OFF makes no copies")
  setOption("on")
end

-- With all the boxes full, which is when a save is longest.
local function full()
  local Storage, mon = require("src.core.game3.storage"), Kit.session().party[1]
  for _, box in ipairs(Storage.ensure(Kit.session()).boxes) do
    for place = 1, 30 do box.mons[place] = mon end
  end
  local had = copies
  Kit.go("EM_ROUTE102", 10, 10)
  Kit.finish()
  U.wait(30)
  check(copies > had, "a copy with the boxes full")
  check(slowest < LONGEST, ("does not stop the game: %.3f s"):format(slowest))
end

local PARTS = { battle = afterBattle, full = full, johto = johto }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("autosave", only and { begin, only }
  or { begin, withoutSave, hoenn, kanto, Kit.inJohto(johto), afterBattle, afterSave, off, full })
