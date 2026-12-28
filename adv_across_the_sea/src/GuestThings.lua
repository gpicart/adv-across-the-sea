-- For who comes to sit in Johto's old houses: the cushions and the tray of a
-- tea ceremony, the bed of a POKéMON, and what is hung by the door after a
-- walk.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local GuestThings = {}

local INK, BEAM, STRAW = Joinery.INK, Joinery.BEAM, Joinery.GOLD
local CHINA, LEAF, RED = Joinery.CHINA, Joinery.LEAF, Joinery.RED

local CUSHION = {
  "..kkkkkkkkkk..", ".kaaaaaaaaaak.", "kaaaaaaaaaabbk", "kaabbbbbbbbbbk", "kabbbbbbbbbbck", "kabbbbbccbbbck",
  "kabbbbbacbbbck", "kabbbbbbbbbbck", "kabbbbbbbbbcck", "kbbbbbbbbbccck", "kcccccccccccck", ".kkkkkkkkkkkk.",
}

local function cushion(tones)
  return function()
    return Picture.draw(16, 16, function(c)
      c:box(Joinery.SHADOW, 3, 14, 12, 1)
      c:stamp(CUSHION, { k = INK, a = tones[1], b = tones[2], c = tones[3] }, 1, 2)
    end)
  end
end

local BOWL = { ".kkkkk.", "kgGGggk", "kkGGgkk", "kwwwwbk", "kwwwbbk", ".kkkkk." }
local WHISK = { ".ss.", ".ss.", ".SS.", "sSsS", "sSsS" }
local SWEETS = { ".rr.ww.gg.", "krRkwbkgGk", "krRkwbkgGk", "kccccccccck", ".kkkkkkkk." }

-- A lacquered tray with the bowl, its whisk and three sweets.
function GuestThings.tray()
  return Picture.draw(32, 16, function(c)
    c:box(Joinery.SHADOW, 4, 14, 26, 1)
    c:box(INK, 2, 1, 28, 13)
    Joinery.face(c, RED, 3, 2, 26, 10)
    c:box(RED[3], 3, 12, 26, 1)
    local inks = { k = INK, g = LEAF[1], G = LEAF[2], w = CHINA[1], b = CHINA[2], s = STRAW[1], S = STRAW[3],
      r = Joinery.PLUM[1], R = Joinery.PLUM[2], c = CHINA[2] }
    c:stamp(BOWL, inks, 5, 4)
    c:stamp(WHISK, inks, 13, 4)
    c:stamp(SWEETS, inks, 18, 5)
  end)
end

-- Wide, round and soft, for one who sleeps in a circle.
local function bed(tones)
  return function()
    return Picture.draw(48, 32, function(c)
      c:box(Joinery.SHADOW, 12, 19, 28, 2)
      Joinery.disc(c, { tones[3] }, 24, 11, 17, 9, INK)
      Joinery.disc(c, { tones[1], tones[2], tones[2] }, 24, 9, 17, 9, INK)
      Joinery.disc(c, { tones[2] }, 24, 9, 12, 5, tones[3])
      for _, spot in ipairs({ { 14, 8 }, { 33, 8 }, { 23, 13 } }) do c:box(tones[1], spot[1], spot[2], 2, 1) end
    end)
  end
end

local function hat(c, x, y, ribbon)
  Joinery.disc(c, { STRAW[1], STRAW[2] }, x, y, 7, 6, INK)
  Joinery.disc(c, { STRAW[1], STRAW[2], STRAW[3] }, x, y, 3, 3, ribbon)
  c:box(ribbon, x + 1, y + 6, 2, 4)
end

-- Two straw hats and two sticks, still wet from the path.
function GuestThings.hats()
  return Picture.draw(32, 48, function(c)
    for _, x in ipairs({ 14, 18 }) do
      c:box(INK, x - 1, 10, 3, 30)
      c:box(BEAM[1], x, 11, 1, 28)
    end
    c:box(INK, 1, 9, 30, 3)
    c:box(BEAM[1], 2, 10, 28, 1)
    hat(c, 7, 17, Joinery.PLUM[2])
    hat(c, 25, 17, Joinery.INDIGO[3])
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GuestThings.add(pieces)
  pieces.guestCushion = { draw = cushion(Joinery.PLUM), high = 1, flat = true }
  pieces.hostCushion = { draw = cushion(RED), high = 1, flat = true }
  pieces.teaTray = { draw = GuestThings.tray, high = 1, flat = true, solid = { "##" } }
  pieces.dawnBed = { draw = bed(Joinery.PLUM), high = 2, flat = true, solid = { "#.#", "..." } }
  pieces.duskBed = { draw = bed(Joinery.INDIGO), high = 2, flat = true, solid = { "#.#", "..." } }
  pieces.strawHats = { draw = GuestThings.hats, high = 3, flat = true }
  return pieces
end

return GuestThings
