-- The order of the items of the bag by what they are for: their numbers, kind
-- by kind, and in each kind from the least to the most, or by the games' own
-- order.  { from, to } is a run of numbers.
local PadBagKinds = {}

-- What the other mods add goes by its number too: 700 to 740 are Advance
-- Items', 800 to 802 Advance Learning's and 900 to 902 Advance Pokédex's;
-- 950 to 976 are ours (src/JohtoItems.lua).  What is not here goes last.
local KINDS = {
  { 13, 22, 21, 20, 19, 26, 27, 28, 29, 44, 30, 31 }, -- HP
  { 14, 18, 17, 15, 16, 23, 38, 32, 39, 40, 41 }, -- status
  { 24, 25, 33, 45 }, -- fainted
  { { 34, 37 } }, -- PP
  { 86, 83, 84, 43, 42, 85, 80, 81 }, -- the way: REPELS, FLUTES, ESCAPE ROPE, DOLLS
  { 75, 76, 77, 79, 78, 74, 73 }, -- a battle
  { 68, 63, 64, 65, 67, 70, 66, 69, 71 }, -- training
  { 95, 97, 96, 98, 94, 93, 201, 218 }, -- evolution
  { 182, 197, 189, 184, 181, 190, 194, 195 }, -- held: outside a battle
  { 200, 219, 721, 186, 704, 705, 703, 702, 700, 701, 198, 722, 187, 183, 179, 221 }, -- held: every turn
  { 196, 708, 706, 707, 709, 711, 712, 180, 185, 720, { 713, 719 } }, -- held: at its moment
  { 217, 215, 209, 220, 208, 205, 212, 207, 211, 203, 210, 214, 188, 204, 213, 216, 206, 199, 710 }, -- held: a type
  { 202, { 222, 225 }, { 191, 193 } }, -- held: a species
  { { 723, 740 }, { 700, 750 }, { 254, 258 } }, -- held: Berries, later ones, SCARVES
  { 103, 104, 106, 107, 108, 109, 110 }, -- to sell
  { 111, { 48, 51 }, 46, 47, { 967, 973 } }, -- to exchange
  { { 121, 132 } }, -- MAIL
  { 4, 3, 2, 1, 12, 11, { 6, 10 }, 5, { 960, 966 } }, -- BALLS
  { 259, 272, 360, { 262, 264 }, 261, 362, 268, 951, 279, 350, 288, 359, 954 }, -- key: tools
  { { 800, 802 }, { 900, 902 }, 950, 361, 363, 366 }, -- key: helps
  { 260, 273, 364, 365, 372, 270, 976 }, -- key: cases
  { 975, 265, 266, 367, 368, 275, 370, 371, 376 }, -- key: tickets
  { 271, { 281, 285 }, 351, 355, 356 }, -- key: keys
  { 286, 287, 357, 358, 354 }, -- key: fossils
}

local places, count = {}, 0

local function add(number)
  if places[number] then return end
  count = count + 1
  places[number] = count
end

for _, kind in ipairs(KINDS) do
  for _, entry in ipairs(kind) do
    if type(entry) == "table" then
      for number = entry[1], entry[2] do add(number) end
    else
      add(entry)
    end
  end
end

-- Where an item goes, by its number.
function PadBagKinds.place(number)
  number = tonumber(number) or 0
  return places[number] or count + 1 + number
end

return PadBagKinds
