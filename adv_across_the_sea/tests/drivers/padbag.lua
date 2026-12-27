-- The bag on the POKéPAD, from START: every pocket, and everything the bag
-- does on the map.  Fails on a state of the engine's bag with no drawing.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padbag.lua
--
-- With ../adv-moves/adv_items at the end there is one more pocket, HELD ITEMS.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ITEMS = { { 13, 5 }, { 22, 12 }, { 21, 4 }, { 19, 2 }, { 23, 3 }, { 24, 2 }, { 14, 3 }, { 68, 1 }, { 96, 2 },
  { 86, 6 }, { 4, 20 }, { 3, 11 }, { 2, 7 }, { 1, 1 }, { 139, 9 }, { 133, 4 }, { 142, 112 }, { 187, 1 }, { 220, 2 },
  { 259, 1 }, { 262, 1 }, { 289, 1 }, { 301, 1 }, { 312, 1 }, { 313, 1 }, { 339, 1 }, { 360, 1 }, { 42, 1 } }
local POCKETS = { "ITEMS", "POKE_BALLS", "TM_CASE", "BERRY_POUCH", "KEY_ITEMS" }
local HELD = "HELD_ITEMS"

local function bag() return require("src.ui.game3.bag_menu") end
local function start() return require("src.ui.game3.start_menu") end
local function skin() return require("src.ui.game3.rse.bag_menu") end
local function name() return (bag().list()[bag().cursor] or {}).name end
local function count(item) return M.Bag.get(Kit.session().bag, item) end

-- Every state the bag goes through has to be one of ours.
local function watch()
  local Keys, seen = nil, {}
  for path, module in pairs(package.loaded) do
    if tostring(path):find("PadBagKeys$") then Keys = module end
  end
  assert(Keys, "no PadBagKeys")
  local step = skin().handleInput
  skin().handleInput = function(...)
    step(...)
    local mode = bag().mode
    if bag().open and not seen[mode] then
      seen[mode] = true
      check(Keys.knows(bag()), "there is a drawing for " .. mode)
    end
  end
end

-- Every item of both games fits its card.
local function fits()
  local font, items = require("src.ui.game3.frlg_font"), require("src.core.game3.items_data")
  local small, long = { small = true }, {}
  local function lines(text) return select(2, font.wrap(text, 89, small):gsub("\n", "")) + 1 end
  for id = 1, 376 do
    local info = items.info(id)
    if info and not info.name:find("?", 1, true) then
      local text = items.description(id):gsub("%s*\n%s*", " ")
      local sure = ("Is it okay to throw away 999 %s(s)?"):format(info.name)
      if lines(text) > 4 or lines(sure) > 3 or font.measure(info.name:match("%S+$"), small) > 60 then
        long[#long + 1] = info.name
      end
    end
  end
  equal(table.concat(long, ", "), "", "too long for the card")
end

local function setup()
  M.Party.giveMon(Kit.session(), 25, 20)
  Kit.setFlag(0x860)
  for _, item in ipairs(ITEMS) do M.Bag.add(Kit.session().bag, item[1], item[2]) end
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  watch()
end

local function open()
  if not start().isOpen() then Kit.tap("start", 30) end
  for index, entry in ipairs(start().ENTRIES) do
    if entry.id == "bag" then start().cursor = index end
  end
  Kit.tap("a", 3)
  return check(bag().open and not M.Stack.top().fullscreen, "the BAG opens on the POKéPAD at once")
end

-- Advance Items splits what is held from ITEMS.
local function heldPocket()
  if not Kit.game.mods.exports.adv_items then return end
  table.insert(POCKETS, 2, HELD)
  local names = {}
  for index, row in ipairs(bag().list(HELD)) do names[index] = row.name end
  equal(table.concat(names, ", "), "KING'S ROCK, SEA INCENSE", "HELD ITEMS has")
end

local function pockets()
  open()
  heldPocket()
  for number, pocket in ipairs(POCKETS) do
    equal(bag().currentPocket(), pocket, "pocket " .. number)
    Kit.shot("padbag-1-" .. pocket)
    if number < #POCKETS then Kit.tap("right", 20) end
  end
  Kit.tap("right", 20)
  equal(bag().currentPocket(), POCKETS[1], "and round to the first")
end

local function cursorTo(item)
  Kit.press("up", function() return bag().cursor == 1 end, 40)
  return check(Kit.press("down", function() return name() == item end, 40), "the cursor gets to " .. item)
end

local function choose(action)
  Kit.tap("a", 4)
  local grid = skin()._st.grid
  for place, cell in ipairs(grid and grid.cells or {}) do
    if cell and cell.name == action then
      while skin()._st.gridPos + 1 ~= place do
        local at = skin()._st.gridPos
        Kit.tap((at % grid.cols) < ((place - 1) % grid.cols) and "right" or "down", 4)
        if skin()._st.gridPos == at then break end
      end
    end
  end
  equal(bag().ACTIONS[bag().actionCursor], action, "the cursor is on")
end

local function list()
  Kit.press("down", function() return bag().cursor > #bag().list() end, 30)
  Kit.shot("padbag-2-close")
  U.hold(Kit.game, "up", 90)
  check(bag().cursor < 4, "the list goes on while up is held")
  cursorTo("THUNDERSTONE")
  Kit.shot("padbag-2-long-name")
end

local function toss()
  cursorTo("SUPER POTION")
  choose("TOSS")
  Kit.shot("padbag-3-menu")
  Kit.tap("a", 4)
  for _ = 1, 4 do Kit.tap("up", 4) end
  equal(bag().tossQty, 5, "five to toss")
  Kit.shot("padbag-3-toss")
  Kit.tap("a", 4)
  Kit.shot("padbag-3-toss-sure")
  Kit.tap("right", 4)
  equal(bag().yesNoCursor, 2, "right goes to NO")
  Kit.tap("left", 4)
  equal(bag().yesNoCursor, 1, "and left to YES")
  Kit.tap("a", 4)
  Kit.shot("padbag-3-tossed")
  Kit.tap("a", 4)
  equal(count(22), 7, "are gone")
end

local function move()
  cursorTo("POTION")
  Kit.tap("select", 4)
  for _ = 1, 3 do Kit.tap("down", 4) end
  Kit.shot("padbag-4-move")
  Kit.tap("a", 4)
  equal(bag().mode, "list", "put down")
  equal(bag().list()[3].name, "POTION", "two places lower")
end

local function names()
  local out = {}
  for index, row in ipairs(bag().list()) do out[index] = row.name end
  return table.concat(out, ", ")
end

-- START puts the pocket in order: B leaves it as it was, A keeps it.
local function sort()
  local before, potions = names(), count(13)
  Kit.tap("start", 4)
  Kit.shot("padbag-9-sort-type")
  Kit.tap("down", 4)
  Kit.shot("padbag-9-sort-name")
  Kit.tap("down", 4)
  Kit.shot("padbag-9-sort-amount")
  Kit.tap("b", 4)
  check(bag().open and names() == before, "B leaves the pocket as it was")
  Kit.tap("start", 4)
  Kit.tap("a", 4)
  Kit.shot("padbag-9-sorted")
  local held = Kit.game.mods.exports.adv_items and "" or ", KING'S ROCK, SEA INCENSE"
  equal(names(), "POTION, SUPER POTION, HYPER POTION, FULL RESTORE, ANTIDOTE, FULL HEAL, REVIVE, REPEL, "
    .. "BLACK FLUTE, RARE CANDY, THUNDERSTONE" .. held, "by what they are for")
  equal(bag().cursor .. " " .. count(13), "1 " .. potions, "from the top, with all there was")
end

-- Those of Advance Items' pocket are kept among the ITEMS.
local function sortHeld()
  if not Kit.game.mods.exports.adv_items then return end
  local items = names()
  Kit.tap("right", 20)
  Kit.tap("start", 4)
  Kit.tap("down", 4)
  Kit.tap("down", 4)
  Kit.tap("a", 4)
  Kit.shot("padbag-9-sorted-held")
  equal(names(), "SEA INCENSE, KING'S ROCK", "HELD ITEMS by how many there are")
  Kit.tap("left", 20)
  equal(names(), items, "and ITEMS as it was")
end

-- Registering, and a use that is not for here.
local function keys()
  Kit.press("left", function() return bag().currentPocket() == "KEY_ITEMS" end, 6)
  U.wait(20)
  cursorTo("MACH BIKE")
  choose("SET")
  Kit.shot("padbag-5-register")
  Kit.tap("a", 4)
  equal(Kit.session().registeredItem, 259, "the bike is registered")
  Kit.shot("padbag-5-registered")
  cursorTo("OLD ROD")
  choose("USE")
  Kit.tap("a", 4)
  equal(bag().mode, "message", "it says why not")
  Kit.shot("padbag-6-message")
  Kit.press("a", function() return bag().mode == "list" end, 6)
end

local function team()
  Kit.tap("right", 20)
  equal(bag().currentPocket(), "ITEMS", "on to the items")
  cursorTo("POTION")
  choose("GIVE")
  Kit.tap("a", 60)
  check(not M.Stack.top().mod.isOpen or M.Stack.top().id ~= "bag", "GIVE opens the team")
  Kit.press("b", function() return M.Stack.top().id == "bag" end, 12)
  U.wait(10)
  Kit.shot("padbag-7-back")
  equal(bag().mode, "list", "and B comes back to the bag")
end

local function close()
  Kit.tap("b", 6)
  check(not bag().open and start().isOpen(), "B goes back to the POKéPAD")
  check(not require("src.ui.game3.fade").active, "with no fade")
  Kit.shot("padbag-8-pad")
  open()
  Kit.press("right", function() return bag().currentPocket() == "KEY_ITEMS" end, 6)
  U.wait(20)
  cursorTo("MACH BIKE")
  choose("USE")
  Kit.tap("a", 60)
  check(M.Player.biking and not M.Stack.top(), "using the bike goes back to the map")
end

return Kit.run("padbag", { setup, fits, pockets, list, toss, move, sort, sortHeld, keys, team, close })
