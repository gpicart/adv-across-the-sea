-- The gears of Olivine City's GYM (src/GymGears.lua, src/FoundryWorks.lua):
-- they fit in one another while they turn, and nothing covers them by halves.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local GymGears, FoundryFloor = Kit.module("GymGears"), Kit.module("FoundryFloor")
local FoundryWorks, GymRoom = Kit.module("FoundryWorks"), Kit.module("GymRoom")
local Picture = Kit.module("Picture")
local GEARS = FoundryFloor.GEARS

-- The pixels of a gear, by y * 1000 + x.
local function spots(gear, more)
  local out = {}
  GymGears.draw({ dot = function(_, rgb, x, y) if rgb then out[y * 1000 + x] = true end end }, gear, more)
  return out
end

local pairsMet = 0
for i, one in ipairs(GEARS) do
  for j = i + 1, #GEARS do
    local other = GEARS[j]
    local far = math.sqrt((one.x - other.x) ^ 2 + (one.y - other.y) ^ 2)
    if far < GymGears.reach(one) + GymGears.reach(other) then
      local what = ("gears %d and %d"):format(i, j)
      pairsMet = pairsMet + 1
      t.check(math.abs(far - GymGears.apart(one, other)) < 1, what .. " are as far as they fit")
      t.equal(one.way, -other.way, what .. " turn one against the other")
      for part = 0, 7 do
        local first, shared = spots(one, part / 8), 0
        for spot in pairs(spots(other, part / 8)) do shared = shared + (first[spot] and 1 or 0) end
        t.check(shared < 8, ("%s share %d pixels at part %d"):format(what, shared, part))
      end
    end
  end
end
t.equal(pairsMet, 8, "the gears that touch another")

for i, gear in ipairs(GEARS) do
  local still, turned, off = spots(gear, 0), spots(gear, GymGears.period(gear)), 0
  for spot in pairs(still) do off = off + (turned[spot] and 0 or 1) end
  t.check(off < 6, ("gear %d looks the same after a period (%d)"):format(i, off))
end

local layers = FoundryWorks.layers()
local mark = Picture.color({ 255, 0, 255 })
local open, dark, other = 0, 0, 0
for _, color in pairs(layers.marks) do
  local red, green, blue = color % 32, math.floor(color / 32) % 32, math.floor(color / 1024)
  if color == mark then open = open + 1
  elseif color == GymRoom.darker(mark, GymRoom.DEEP_SHADE) then dark = dark + 1
  elseif green == 0 and red > 5 and blue > 5 then other = other + 1 end
end
t.check(open > 20000 and dark > 300, "the gears are seen, and some in the shade")
t.equal(other, 0, "no other shade falls on them")
t.finish()
