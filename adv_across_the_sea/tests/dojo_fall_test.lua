-- The waterfall of CIANWOOD's GYM: it comes down under the people without a
-- jump, and what stands before it stays where it is.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local NativePack = require("src.import.gba.native_pack")
local BlockFiles, RoomBlocks = Kit.module("BlockFiles"), Kit.module("RoomBlocks")
local DojoFall, Furniture = Kit.module("DojoFall"), Kit.module("Furniture")
local gym = Kit.module("PlaceCianwoodGym")
local SIZE, DOWN, FOAM = 256, 2, 108 -- pixels: of a block, from a picture to the next, and the line its foam begins at

local fall, room = Furniture.pieces.dojoFall, Furniture.pieces.rockDojo.draw()
local first = fall.draw(0)
local wide = first.width

local isSame = true
for at, color in pairs(first.pixels) do isSame = isSame and room.pixels[at] == color end
t.check(isSame, "it begins as the room is painted")

for frame = 1, DojoFall.FRAMES do
  local before, now = fall.draw(frame - 1).pixels, fall.draw(frame % DojoFall.FRAMES).pixels
  local seen, moved, isFalling = 0, 0, true
  for at, color in pairs(before) do
    local below = at + DOWN * wide
    if below < FOAM * wide and now[below] then
      seen, isFalling = seen + 1, isFalling and now[below] == color
      if now[at] ~= color then moved = moved + 1 end
    end
  end
  t.check(isFalling and seen > 20000, "all of it comes down as much in picture " .. frame)
  t.check(moved > 1000, "and that is seen")
end

-- Kanto's tiles, all see-through.
local tiles = { MOVING = {}, sheet = function() return { layer = function() return {} end } end }
local files = BlockFiles.of(RoomBlocks.new(gym), tiles)
local banks = assert(loadstring(files["anim_manifest.lua"]))().banks
local under, over = banks[1], banks[2]
t.equal(#over.overMids, 0, "nothing of it goes over the people")
t.equal(#files[under.file], #under.mids * DojoFall.FRAMES * SIZE, "each block in each picture")
local still, file, isStill = NativePack.decodeIdx(files["mids.idx"]), files[under.file], true
for i, mid in ipairs(under.mids) do
  for at = 1, SIZE do
    isStill = isStill and still.pixels[mid * SIZE + at] == file:byte((i - 1) * SIZE + at)
  end
end
t.check(isStill, "and begins as it is painted")

t.finish()
