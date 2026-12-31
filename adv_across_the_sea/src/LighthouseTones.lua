-- The colours of what stands and hangs inside of Olivine City's lighthouse:
-- white and blue as its walls, brass, wood of ships and the red of a buoy.
-- Each row goes from the light to the shade.
local folder = (...):gsub("[^.]+$", "")
local T = require(folder .. "StudioTones")

return {
  INK = T.INK, WHITE = T.WHITE, GOLD = T.GOLD, GLASS = T.GLASS,
  LIME = { { 255, 255, 255 }, { 240, 241, 249 }, { 216, 220, 237 }, { 184, 191, 219 } },
  BLUE = { { 128, 180, 238 }, { 88, 143, 218 }, { 62, 108, 184 }, { 46, 78, 146 } },
  RED = { { 250, 142, 118 }, { 224, 88, 80 }, { 168, 54, 72 } },
  WOOD = { { 217, 166, 112 }, { 184, 128, 88 }, { 140, 92, 74 }, { 98, 64, 66 } },
  ROPE = { { 246, 226, 176 }, { 220, 190, 136 }, { 170, 134, 98 } },
  IRON = { { 170, 178, 200 }, { 116, 124, 156 }, { 78, 84, 118 } },
  PAPER = { { 252, 244, 218 }, { 238, 224, 188 }, { 206, 186, 152 } },
  DARK = { { 82, 86, 124 }, { 50, 54, 90 }, { 28, 30, 56 } },
  SKY = { { 110, 178, 240 }, { 142, 200, 248 }, { 182, 222, 252 }, { 220, 241, 255 } },
  SEA = { { 60, 116, 202 }, { 78, 140, 220 }, { 170, 214, 250 } },
}
