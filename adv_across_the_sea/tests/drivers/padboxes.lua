-- The BOXES of POKéMON in the POKéPAD, with the buttons: taking out, storing,
-- moving one and several, the items they hold, the box's name and wallpaper,
-- letting one go, and the game's own on CLASSIC.  Fails where the drawing is
-- not ours, and where a POKéMON or an item does not end where it should.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padboxes.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ORAN, CHARCOAL, ORANGE_MAIL = 139, 215, 121
local BOXED = { 16, 19, 25, 180, 52, 74, 41, 95, 181, 133, 143, 183, 194, 43 }
local TEAM = { 155, 25, 130 }

local function ui(name) return require("src.ui.game3." .. name) end
local function boxes() return ui("box_storage_ui") end
local function storage() return require("src.core.game3.storage").ensure(Kit.session()) end
local function monAt(slot, box) return storage().boxes[box or 1].mons[slot] end
local function kindAt(slot, box)
  local mon = monAt(slot, box)
  return mon and require("src.core.game3.pokemon").speciesOf(mon)
end
local function party() return Kit.session().party end

local drawn -- whether our screen drew, in this frame
local function watch()
  for path, found in pairs(package.loaded) do
    if tostring(path):find("%.PadBoxScreen$") then
      local draw = found.draw
      function found.draw(...)
        draw(...)
        drawn = true
      end
    end
  end
end

local function shot(what, isTheirs)
  drawn = false
  Kit.shot("padboxes-" .. what)
  return equal(drawn, not isTheirs, what .. " is ours")
end

local function setup()
  local session = Kit.session()
  Kit.setFlag(0x860)
  Kit.setFlag(0x861)
  for slot, kind in ipairs(BOXED) do
    M.Party.giveMon(session, kind, 10 + slot)
    storage().boxes[1].mons[slot] = table.remove(party())
  end
  for _, kind in ipairs(TEAM) do M.Party.giveMon(session, kind, 30) end
  monAt(3).heldItem, monAt(3).item = ORAN, ORAN
  monAt(9).heldItem, monAt(9).item = CHARCOAL, CHARCOAL
  monAt(5).heldItem, monAt(5).item = ORANGE_MAIL, ORANGE_MAIL
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  ui("pc_menu").show({ session = session })
  U.wait(30)
  Kit.tap("a", 12)
  watch()
end

-- The PC's row for the BOXES: 1 takes out, 2 stores, 3 moves, 4 moves items.
local function open(row)
  Kit.press("down", function() return ui("pc_menu").cursor == row end, 6)
  Kit.tap("a", 20)
  return check(boxes().open, "row " .. row .. " opens the BOXES")
end

local function shut()
  Kit.press("b", function() return not boxes().open end, 6)
  U.wait(8)
end

local function to(slot)
  local now = boxes().cursorSlot
  for _ = 1, math.abs(math.floor((slot - 1) / 6) - math.floor((now - 1) / 6)) do
    Kit.tap(slot > now and "down" or "up", 3)
  end
  now = boxes().cursorSlot
  for _ = 1, math.abs(slot - now) do Kit.tap(slot > now and "right" or "left", 3) end
  equal(boxes().cursorSlot, slot, "the cursor goes to")
end

local function takingOut()
  open(1)
  shot("out-1")
  to(9)
  shot("out-2")
  Kit.tap("a", 8)
  shot("out-3-what")
  Kit.tap("a", 8)
  equal(#party(), 4, "one more in the team")
  equal(kindAt(9), nil, "and its place is free")
  shot("out-4-empty")
  Kit.tap("up", 4)
  Kit.tap("up", 4)
  shot("out-5-title")
  Kit.tap("up", 4)
  equal(boxes().mode, "party_drawer", "over the name is the team")
  shot("out-6-team")
  Kit.tap("left", 4)
  equal(boxes().partyCursor, 6, "its places go round")
  Kit.tap("up", 4)
  equal(boxes().cursorSlot, 30, "and over the team is the last row of the box")
  shut()
end

local function storing()
  open(2)
  shot("in-1")
  for _ = 1, 3 do Kit.tap("right", 4) end
  shot("in-2")
  Kit.tap("a", 6)
  shot("in-3-what")
  Kit.tap("a", 6)
  shot("in-4-box")
  Kit.tap("down", 4)
  equal(boxes()._pickBox, 6, "down goes a row on")
  Kit.tap("up", 4)
  Kit.tap("right", 4)
  shot("in-5-box-2")
  Kit.tap("a", 8)
  equal(kindAt(1, 2), 181, "it is in BOX 2")
  shot("in-6-done")
  shut()
end

local function moving()
  open(3)
  to(2)
  Kit.tap("select", 6)
  check(boxes().holdingMon ~= nil, "SELECT takes it")
  shot("move-1-held")
  to(27)
  shot("move-2-over")
  Kit.tap("b", 6)
  shot("move-3-no")
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  equal(kindAt(27), 19, "A puts it")
  Kit.tap("r", 3)
  shot("move-4-turning")
  U.wait(20)
  shot("move-5-box-2")
  Kit.tap("l", 24)
end

local function down(times)
  for _ = 1, times do Kit.tap("down", 4) end
end

-- MOVE, down to the team, and the change of one for another.
local function toTheTeam()
  local count, other = #party(), party()[1]
  to(4)
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  local mon = boxes().holdingMon
  check(mon ~= nil, "MOVE takes it")
  shot("team-1-held")
  down(5)
  equal(boxes().partyCursor, 4, "under the last row is the team")
  Kit.tap("right", 4)
  Kit.tap("right", 4)
  shot("team-2-over")
  Kit.tap("a", 8)
  equal(#party(), count + 1, "A puts it in the team")
  equal(boxes().partyCursor, count + 1, "and the cursor goes with it")
  shot("team-3-put")
  for _ = 1, count do Kit.tap("left", 4) end
  Kit.tap("select", 6)
  equal(boxes().holdingMon, other, "SELECT takes the first of the team")
  Kit.tap("r", 24)
  equal(storage().currentBox, 2, "R turns the box from the team")
  Kit.tap("l", 24)
  Kit.tap("b", 8)
  shot("team-4-no")
  Kit.tap("a", 6)
  equal(boxes().mode, "party_drawer", "with one in the hand it stays there")
  for _ = 1, count - 1 do Kit.tap("right", 4) end
  Kit.tap("a", 8)
  equal(boxes().holdingMon, mon, "over another one they change")
  shot("team-5-change")
  Kit.tap("up", 4)
  to(4)
  Kit.tap("a", 8)
  equal(#party() .. " " .. tostring(monAt(4) == mon), count .. " true", "and back to the box")
end

local function several()
  to(7)
  Kit.tap("start", 6)
  for _, slot in ipairs({ 8, 10, 12 }) do
    to(slot)
    Kit.tap("a", 5)
  end
  shot("several-1-marked")
  Kit.tap("start", 6)
  shot("several-2-taken")
  Kit.tap("r", 24)
  to(1)
  shot("several-3-over")
  Kit.tap("a", 8)
  equal(("%s %s %s %s"):format(kindAt(2, 2), kindAt(3, 2), kindAt(4, 2), kindAt(5, 2)), "41 95 133 183",
    "the four go to BOX 2, round the one that was there")
  check(not (monAt(7) or monAt(8) or monAt(10) or monAt(12)), "and leave BOX 1")
  shot("several-4-put")
  Kit.tap("l", 24)
end

local function goodbye()
  to(1)
  Kit.tap("a", 6)
  for _ = 1, 3 do Kit.tap("down", 4) end
  shot("bye-1-what")
  Kit.tap("a", 6)
  shot("bye-2-sure")
  Kit.tap("left", 6)
  Kit.tap("a", 10)
  shot("bye-3-leaves")
  U.wait(60)
  shot("bye-4-gone")
  Kit.tap("a", 6)
  shot("bye-5-bye")
  Kit.tap("a", 6)
  equal(kindAt(1), nil, "it is gone")
end

local function theBox()
  Kit.tap("up", 5)
  Kit.tap("a", 6)
  shot("box-1-menu")
  Kit.tap("down", 5)
  Kit.tap("a", 6)
  for _ = 1, 6 do Kit.tap("down", 4) end
  shot("box-2-wallpaper")
  Kit.tap("a", 6)
  equal(storage().boxes[1].wallpaper, 7, "its wallpaper")
  Kit.tap("a", 6)
  for _ = 1, 2 do Kit.tap("down", 4) end
  Kit.tap("a", 30)
  check(ui("naming").isOpen(), "NAME opens the keyboard")
  Kit.shot("padboxes-box-3-name")
  ui("naming")._state.onDone("JOHTO")
  ui("naming").close()
  U.wait(20)
  shot("box-4-named")
  Kit.tap("a", 6)
  Kit.tap("a", 6)
  shot("box-5-jump")
  Kit.tap("b", 6)
  shut()
end

local function items()
  open(4)
  to(3)
  shot("items-1")
  Kit.tap("select", 6)
  to(4)
  shot("items-2-held")
  Kit.tap("a", 6)
  equal(("%s %s"):format(monAt(3).heldItem, monAt(4).heldItem), "nil 139", "the berry goes from one to the other")
  to(5)
  Kit.tap("select", 6)
  shot("items-3-mail")
  Kit.tap("a", 6)
  to(4)
  Kit.tap("a", 6)
  shot("items-4-what")
  Kit.tap("a", 6)
  shot("items-5-bag")
  Kit.tap("a", 6)
  equal(M.Bag.get(Kit.session().bag, ORAN), 1, "TAKE puts it in the BAG")
  shut()
end

-- From the POKéPAD, away from any PC: one is stored, and comes back healed.
local function fromPad()
  Kit.press("b", function() return not M.Stack.top() end, 20)
  local start, hurt = ui("start_menu"), party()[2]
  hurt.hp = 1
  local count = #party()
  Kit.tap("start", 30)
  start.cursor = 1
  for index, entry in ipairs(start.ENTRIES) do
    if entry.id == "box" then start.cursor = index end
  end
  Kit.shot("padboxes-pad-1-tile")
  Kit.tap("a", 20)
  check(boxes().open, "BOX opens them")
  shot("pad-2-box")
  Kit.tap("up", 5)
  Kit.tap("up", 5)
  Kit.tap("right", 5)
  shot("pad-3-team")
  for _ = 1, 3 do Kit.tap("a", 8) end
  equal(#party(), count - 1, "it is stored")
  check(hurt.hp > 1, "and healed, as in a PC")
  shut()
  equal((M.Stack.top() or {}).id, "start", "B goes back to the POKéPAD")
  Kit.shot("padboxes-pad-4-back")
  Kit.tap("b", 20)
  check(not M.Stack.top(), "and B closes it")
end

-- Six in the team, a wide one the first: how many they are is still read.
local function fullTeam()
  local GYARADOS = 130
  while #party() > 0 do table.remove(party()) end
  for _ = 1, 6 do M.Party.giveMon(Kit.session(), GYARADOS, 30) end
  open(3)
  shot("full-team")
  shut()
end

local function classic()
  local ctx = { game = Kit.game, options = Kit.session().options }
  local own
  for _, found in ipairs(ui("option_rows").build(ctx)) do
    if found.id == "adv_across_the_sea.screens" then own = found end
  end
  own.step(ctx, 1)
  open(3)
  U.wait(60)
  shot("classic", true)
  Kit.press("b", function() return not boxes().open end, 60)
  own.step(ctx, 1)
end

return Kit.run("padboxes",
  { setup, takingOut, storing, moving, toTheTeam, several, goodbye, theBox, items, fullTeam, classic, fromPad })
