-- The ground floor of the BURNED TOWER, for what is drawn there and for where
-- one walks: the first two rows are wall.
--
--   .  floor   %  a heap of what the fire left   L  a lantern of stone
--   =  what is left of a row of posts            |  a beam that lies away from us
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")

return HoleFloor.new({
  "WWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWW",
  "L........%%....L",
  "%%..%%...%%%..%%",
  ".%..%....%%...%.",
  "....==%.%%==%...",
  "....|.%....|%...",
  "%.%%|.%%%%.|%%..",
  "%..%|..%%..|.%..",
  "...%|.%%%%.|....",
  "...%|......|....",
  "%.%%|.....%%%..%",
  "%..%======%.%..%",
  "%%..%%%%....%%..",
  ".....%.......%..",
  "%%.............%",
  "%..............%",
  "WWWWWWWWWWWWWWWW",
}, ".")
