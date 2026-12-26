-- A room whose furniture is written with rows of letters, a cell each:
--
--   =  logs that stand side by side   |  one that lies from here to there
--   %  a heap of what a fire left     o  slats over the dark, not walked
--   U  steps up, in a box             D  steps down
--   S  a GYM's or a tower's statue    B  a bag of straw to hit
--   F  a box of flowers or leaves     W  a machine that makes wind
--   <  >  v  a gap to hop over, that way only
--   @  a plate that leads away        p  boards that go away from us
local folder = (...):gsub("[^.]+$", "")
local TowerRails = require(folder .. "TowerRails")

local RoomLetters = {}

-- The piece of each in src/Furniture.lua, and how many cells it has above.
local LETTERS = {
  ["="] = { "logsAcross", 1 }, ["|"] = { "logsDown", 0 }, o = { "slats", 0 }, U = { "boxUp", 0 },
  D = { "boxDown", 0 }, S = { "lowStatue", 1 }, B = { "strawBag", 1 }, W = { "windMachine", 1 },
  ["<"] = { "gapLeft", 0 }, [">"] = { "gapRight", 0 }, v = { "gapDown", 0 }, ["@"] = { "redPad", 0 },
  p = { "boards", 0 },
}
local DARK = { o = true, ["<"] = true, [">"] = true, v = true } -- where there is no floor
local COAL = { ["="] = { "coalAcross", 1 }, ["|"] = { "coalDown", 0 } }
local PLANTERS = 3

local function pieceOf(letter, wood, x, y)
  if letter == "%" then return "heap" .. (x * 5 + y * 3) % TowerRails.HEAPS + 1, 1 end
  if letter == "F" then return "planter" .. (x * 2 + y * 5) % PLANTERS + 1, 1 end
  local piece = wood == "coal" and COAL[letter] or LETTERS[letter]
  if piece then return piece[1], piece[2] end
end

-- The things of a room: `others`, and those of `rows`, the first of which is
-- on the room's row `top`.  `wood`: "logs", or "coal" when they are dark, or
-- "boards" when the edges of the floor are seen over the dark.
function RoomLetters.of(rows, top, wood, others)
  local out = {}
  for _, thing in ipairs(others) do out[#out + 1] = thing end
  for line, row in ipairs(rows) do
    for x = 0, #row - 1 do
      local y, letter = top + line - 1, row:sub(x + 1, x + 1)
      local name, above = pieceOf(letter, wood, x, y)
      if letter == "o" and wood == "boards" and line > 1 and not DARK[rows[line - 1]:sub(x + 1, x + 1)] then
        name = "slatsUnder"
      end
      if name then out[#out + 1] = { name, x, y - above } end
    end
  end
  return out
end

return RoomLetters
