-- The whirlpools of Johto's seas: each of their pictures is whole and like no
-- other, and on the map they turn, a picture each few steps of the engine's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnPictures = Kit.module("Johto"), Kit.module("OwnPictures")
local SIZE, TURNS, COLORS, LOOP = 32, 8, 15, 40 -- the last, steps of a whole turn
local FIRST = 1000

local numbers = {}
for i, name in ipairs(Johto.drawn.order) do numbers[name] = i end
local pictures = OwnPictures.new(Johto.drawn, FIRST)

-- The pictures of one, and that none of them reaches the sheet's sides on the
-- side of what is beside it.
local function checkSheet(name, firstColumn)
  local sheet, seen, colors, many = pictures:walk(name), {}, {}, 0
  local length = SIZE * SIZE * 4
  t.equal(#sheet, TURNS * length, name .. " has all its pictures")
  for turn = 0, TURNS - 1 do
    local one = sheet:sub(turn * length + 1, (turn + 1) * length)
    t.check(not seen[one], name .. " moves in picture " .. turn)
    seen[one] = true
    for at = 0, SIZE * SIZE - 1 do
      local pixel = one:sub(at * 4 + 1, at * 4 + 4)
      if pixel:byte(4) > 0 then
        t.check(at % SIZE >= firstColumn, name .. " keeps off what is on its left")
        if not colors[pixel] then colors[pixel], many = true, many + 1 end
      end
    end
  end
  t.check(many <= COLORS, name .. " has the colours of a sheet")
end
checkSheet("whirlpool", 0)
checkSheet("smallWhirlpool", 9)

-- On the map, beside somebody who is no whirlpool.
local whirlpool, below, friend = { graphicsId = FIRST + numbers.whirlpool, cellY = 4 },
  { graphicsId = FIRST + numbers.whirlpool, cellY = 5 }, { graphicsId = FIRST + numbers.friend, cellY = 4 }
local objects = { forDraw = function() return { whirlpool, below, friend } end }
local animation = { step = function() return "stepped" end }
pictures:keep(objects, animation)
local first, seen, many = nil, {}, 0
for step = 1, LOOP do
  t.equal(animation.step(), "stepped", "the engine's step still works")
  t.equal(#objects.forDraw(), 3, "and everybody is drawn")
  local frame = whirlpool.customFrame
  first = first or frame
  if not seen[frame] then seen[frame], many = true, many + 1 end
  t.check(below.customFrame ~= frame, "two together do not turn as one, step " .. step)
end
t.equal(many, TURNS, "all its pictures are seen")
animation.step()
objects.forDraw()
t.equal(whirlpool.customFrame, first, "and it begins again")
t.check(whirlpool.hideReflection and whirlpool.fixedPriority, "it lies in the water, under everybody")
t.check(friend.customFrame == nil and friend.fixedPriority == nil, "and nobody else does")
t.finish()
