-- The PC in the POKéPAD: its menus, the items kept in it and the MAILBOX,
-- with the buttons.  Fails where the drawing is not ours, and where an item or
-- a letter does not end where it should.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padpc.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local POTION, SUPER_POTION, REPEL, ANTIDOTE, CANDY, ORAN = 13, 22, 86, 14, 68, 139
local LETTERS = { { 121, "MAY" }, { 122, "WALLY" }, { 125, "LYRA" }, { 128, "ATLAS" }, { 131, "SCOTT" },
  { 130, "BRENDAN" }, { 124, "MOM" } }
local HALL = 0x864 -- FLAG_SYS_GAME_CLEAR
local WORDS = { 0x0a00, 0x1003, 0x0c02, 0x1405, 0x0e01, 0x1202, 0x1006, 0x0c08, 0x0a04 }
local SCREENS = { "PadPcScreen", "PadBagScreen", "PadMailScreen", "PadPartyScreen" }

local function ui(name) return require("src.ui.game3." .. name) end
local function menu() return ui("pc_menu") end
local function store() return ui("rse.item_storage") end
local function box() return ui("rse.mailbox") end
local function mail() return require("src.core.game3.mail") end
local function kept() return require("src.core.game3.storage").ensure(Kit.session()).items end

local drawn -- which of our screens, in this frame
local function watch()
  for path, found in pairs(package.loaded) do
    for _, name in ipairs(SCREENS) do
      if tostring(path):find("%." .. name .. "$") then
        local draw = found.draw
        function found.draw(...)
          drawn = name
          return draw(...)
        end
      end
    end
  end
end

local function shot(what, screen)
  drawn = nil
  Kit.shot("padpc-" .. what)
  return equal(drawn, screen, what .. " is drawn by")
end

local function letters()
  local pool = mail().pool(Kit.session())
  for index, each in ipairs(LETTERS) do
    local place = pool[mail().PARTY_SIZE + index]
    place.itemId, place.playerName, place.species = each[1], each[2], 25
    for word = 1, #WORDS do place.words[word] = WORDS[(word + index) % #WORDS + 1] end
  end
end

local function setup()
  local session = Kit.session()
  M.Party.giveMon(session, 25, 30)
  M.Party.giveMon(session, 133, 28)
  Kit.setFlag(0x860)
  Kit.setFlag(0x861)
  local items = kept()
  for index = #items, 1, -1 do items[index] = nil end
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  watch()
end

local function open(options)
  options = options or {}
  options.session = Kit.session()
  menu().show(options)
  U.wait(30)
end

local function shut()
  Kit.press("b", function() return not menu().open end, 20)
  U.wait(10)
end

-- To the row `id` of the list the PC is on, and in.
local function choose(cursor, frames)
  Kit.press("down", function() return menu().cursor == cursor end, 9)
  Kit.tap("a", frames or 12)
end

local function menus()
  open()
  shot("root-1", "PadPcScreen")
  Kit.setFlag(HALL)
  U.wait(4)
  for row = 2, #menu()._rootEntries() do
    Kit.tap("down", 6)
    shot("root-" .. row, "PadPcScreen")
  end
  Kit.tap("down", 6)
  choose(1)
  equal(menu().mode, "storage_menu", "A opens the POKéMON's")
  for row = 1, #menu()._storageOptions() do
    shot("mons-" .. row, "PadPcScreen")
    Kit.tap("down", 6)
  end
  Kit.tap("b", 6)
  equal(menu().mode, "root", "and B goes back")
  shut()
end

local function empty()
  open({ startMode = "player_pc", bedroom = true })
  for row = 1, 4 do
    shot("room-" .. row, "PadPcScreen")
    Kit.tap("down", 6)
  end
  choose(2)
  shot("no-mail", "PadPcScreen")
  Kit.tap("a", 6)
  choose(1)
  for row = 1, 4 do
    shot("items-" .. row, "PadPcScreen")
    Kit.tap("down", 6)
  end
  choose(1)
  shot("no-items", "PadPcScreen")
  Kit.tap("a", 6)
  equal(menu().mode, "item_storage", "after the words, the list")
  shut()
end

local function fill()
  local items = kept()
  for _, each in ipairs({ { POTION, 12 }, { SUPER_POTION, 1 }, { REPEL, 5 }, { ANTIDOTE, 30 }, { CANDY, 2 },
    { ORAN, 9 }, { 23, 4 }, { 24, 7 }, { 34, 3 } }) do
    items[#items + 1] = { id = each[1], qty = each[2] }
  end
end

local function taking()
  fill()
  open({ startMode = "player_pc" })
  choose(1)
  choose(1)
  check(store().open, "WITHDRAW ITEM opens")
  shot("take-1", "PadBagScreen")
  Kit.tap("a", 8)
  Kit.tap("up", 6)
  Kit.tap("up", 6)
  shot("take-2-many", "PadBagScreen")
  Kit.tap("a", 8)
  shot("take-3-done", "PadBagScreen")
  Kit.tap("a", 8)
  equal(kept()[1].qty, 9, "three POTIONS left the PC")
  equal(M.Bag.get(Kit.session().bag, POTION), 3, "and are in the BAG")
  Kit.tap("select", 8)
  for _ = 1, 3 do Kit.tap("down", 6) end
  shot("take-4-move", "PadBagScreen")
  Kit.tap("a", 8)
  equal(kept()[3].id, POTION, "SELECT moves it")
  for _ = 1, 9 do Kit.tap("down", 6) end
  shot("take-5-cancel", "PadBagScreen")
  Kit.tap("a", 10)
  check(not store().open and menu().mode == "item_storage", "CANCEL goes back")
end

local function tossing()
  choose(3)
  shot("toss-1", "PadBagScreen")
  Kit.tap("down", 6)
  Kit.tap("a", 8)
  Kit.tap("a", 8)
  shot("toss-2-sure", "PadBagScreen")
  Kit.tap("right", 8)
  equal(store().yesCursor, 2, "right goes to NO")
  Kit.tap("left", 8)
  equal(store().yesCursor, 1, "and left to YES")
  Kit.tap("a", 8)
  shot("toss-3-done", "PadBagScreen")
  Kit.tap("a", 8)
  equal(kept()[2].qty, 4, "one REPEL less")
  Kit.tap("b", 10)
end

local function storing()
  choose(2, 2)
  shot("store-1-first", "PadBagScreen")
  U.wait(20)
  shot("store-2", "PadBagScreen")
  Kit.press("b", function() return not ui("bag_menu").open end, 5)
  U.wait(4)
  shot("store-3-back", "PadPcScreen")
  shut()
end

local function reading()
  letters()
  open({ startMode = "player_pc" })
  choose(2)
  shot("mail-1", "PadMailScreen")
  Kit.tap("down", 6)
  shot("mail-2", "PadMailScreen")
  Kit.tap("a", 8)
  shot("mail-3-what", "PadMailScreen")
  Kit.tap("a", 40)
  check(ui("rse.mail").open, "READ opens the letter")
  shot("mail-4-letter", nil)
  Kit.tap("a", 40)
  shot("mail-5-back", "PadMailScreen")
end

local function moving()
  Kit.tap("a", 8)
  Kit.tap("down", 6)
  Kit.tap("a", 8)
  shot("mail-6-lost", "PadMailScreen")
  Kit.tap("a", 8)
  shot("mail-7-sure", "PadMailScreen")
  Kit.tap("right", 6)
  equal(box().yesCursor, 2, "right goes to NO")
  Kit.tap("left", 6)
  Kit.tap("a", 8)
  shot("mail-8-bag", "PadMailScreen")
  Kit.tap("a", 8)
  equal(M.Bag.get(Kit.session().bag, 122), 1, "its paper is in the BAG")
  equal(box().count(), #LETTERS - 1, "one letter less")
end

local function giving()
  Kit.tap("a", 8)
  Kit.tap("down", 6)
  Kit.tap("down", 6)
  Kit.tap("a", 3)
  shot("mail-9-team", "PadPartyScreen")
  U.wait(20)
  Kit.tap("a", 20)
  Kit.press("a", function() return not ui("party_menu").open end, 20)
  U.wait(10)
  shot("mail-10-given", "PadMailScreen")
  equal(box().count(), #LETTERS - 2, "a POKéMON took one")
  for _ = 1, 9 do Kit.tap("down", 6) end
  shot("mail-11-cancel", "PadMailScreen")
  Kit.tap("a", 10)
  check(not box().open, "CANCEL goes back")
  shot("mail-12-pc", "PadPcScreen")
  shut()
end

-- DECORATION has menus of its own, in paper boxes.
local function decorating()
  open({ startMode = "player_pc", bedroom = true })
  choose(3, 60)
  shot("room-decoration", nil)
  Kit.press("b", function() return menu().mode == "player_pc" end, 9)
  U.wait(30)
  shot("room-back", "PadPcScreen")
  shut()
end

local function option(id)
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, found in ipairs(ui("option_rows").build(ctx)) do
    if found.id == id then return found.step(ctx, 1) end
  end
  error("no option " .. id)
end

local function classic()
  option("adv_across_the_sea.screens")
  open()
  shot("classic-1", nil)
  choose(2)
  choose(1)
  choose(1)
  shot("classic-2-items", nil)
  Kit.press("b", function() return not store().open end, 5)
  shut()
  option("adv_across_the_sea.screens")
end

return Kit.run("padpc", { setup, menus, empty, taking, tossing, storing, reading, moving, giving, decorating, classic })
