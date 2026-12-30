-- The colours of the hall in the DRAGON'S DEN's shrine, all of them, shared by
-- its walls, its dragons and its things: as clear as those of the halls of
-- Kanto and Hoenn, and as few.  Tones go from the light to the shade.
local ShrineTones = {
  INK = { 57, 57, 90 },
  -- Boards: light, wood, grain, seam, and what a shadow makes of the seam.
  WOOD = { { 222, 189, 148 }, { 206, 165, 123 }, { 181, 140, 107 }, { 148, 107, 90 }, { 115, 82, 74 } },
  LIT = { { 255, 239, 189 }, { 247, 214, 156 }, { 222, 181, 132 } },
  RED = { { 247, 132, 99 }, { 214, 82, 74 }, { 165, 57, 66 } },
  PANEL = { { 189, 99, 82 }, { 148, 74, 74 } },
  GOLD = { { 255, 239, 140 }, { 239, 189, 82 }, { 181, 123, 57 } },
  SILVER = { { 247, 247, 255 }, { 206, 214, 231 }, { 156, 165, 198 }, { 107, 115, 156 } },
  CLOTH = { { 181, 156, 231 }, { 140, 115, 206 }, { 107, 82, 165 } },
  STRAW = { { 239, 231, 156 }, { 214, 198, 115 } },
  SEAT = { { 148, 198, 115 }, { 99, 156, 90 } },
  SCALE = { { 198, 239, 255 }, { 123, 198, 239 }, { 82, 156, 214 }, { 57, 115, 181 } },
}
ShrineTones.WHITE = ShrineTones.SILVER[1]

return ShrineTones
