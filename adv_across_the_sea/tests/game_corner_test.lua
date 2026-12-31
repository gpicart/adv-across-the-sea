-- Goldenrod City's GAME CORNER: its lists of prizes, and a seat at every
-- machine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, CornerPrizes = Kit.module("Johto"), Kit.module("CornerPrizes")
local RoomBlocks, OwnScripts = Kit.module("RoomBlocks"), Kit.module("OwnScripts")
local Corner = Kit.module("PlaceGoldenrodCorner")

local vars, learning = {}, nil
local engine = { Multichoice = { LISTS = {} }, Space = {},
  Flags = { getVar = function(_, _, var) return vars[var] end,
    setVar = function(_, _, var, value) vars[var] = value end } }
local handlers = CornerPrizes.new(Johto, engine, function() return learning end):handlers()
for name in pairs(CornerPrizes.LISTS) do
  t.equal(handlers[name](), false, name .. " does not wait")
  local labels = engine.Multichoice.LISTS[Johto.lists + OwnScripts.MENU].labels
  t.equal(#labels, #CornerPrizes.LISTS[name] + 1, "a line for each, and one to leave")
  t.equal(labels[#labels], "CANCEL", "which is the last")
end

local function owns(number)
  vars[OwnScripts.ARGUMENT] = number
  handlers.ownsMachine()
  return vars[Kit.module("OwnCalendar").RESULT]
end
t.equal(owns(25), 0, "without Advance Learning a machine is used up")
learning = { exports = { ownsTm = function(item) return item == 313 end } }
t.equal(owns(25), 1, "with it, one is enough")
t.equal(owns(14), 0, "of each")

local room, seats = RoomBlocks.new(Corner), 0
for _, sign in ipairs(Corner.signs) do
  if sign.facing then
    local seat = sign[1] + (sign.facing == "left" and 1 or -1)
    t.equal(room:cell(seat, sign[2]).coll, 0, ("a seat at %d,%d"):format(seat, sign[2]))
    t.check(room:cell(sign[1], sign[2]).coll ~= 0, "nobody walks over the machine")
    seats = seats + 1
  end
end
t.equal(seats, 30, "as many machines as in Crystal")

t.finish()
