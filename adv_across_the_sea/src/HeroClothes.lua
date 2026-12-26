-- Ethan and Lyra on the map.  A hero has a head of their own, drawn by us
-- (src/JohtoHeroes.lua), and does everything with Red's body, read from the
-- player's own FireRed and dressed in the hero's clothes when it is needed:
-- this file only says which colour goes where.  The bicycle and the fishing
-- rod are whatever Red's sheet and Leaf's have in common.
local HeroClothes = {}

local SIZE = 32 -- a frame of a hero, both ways: Lyra's pigtails need the room
local EMPTY = "\0\0\0\0"
local HEAD = 24 -- a head's rows are drawn this wide
local FACE = 11 -- its lines down to the chin, where the body begins
HeroClothes.FACE = FACE
local ROD = 5 -- and the first ones a rod is seen behind
local LEGS, SHOES = 4, 1 -- lines over the lowest one

-- What each colour of Red's sheet is, by a letter.
local PART = {
  [0x000000] = "a", [0xC53A3A] = "b", [0xFF6B4A] = "c", [0x6B2929] = "d", [0x7B4242] = "e", [0x3A3A7B] = "f",
  [0xDE9473] = "g", [0xB5B5D6] = "h", [0xEFEFFF] = "i", [0xFFC594] = "j", [0xBD9C3A] = "k", [0xFFDE5A] = "l",
  [0x73A5C5] = "m", [0xAD7B42] = "n", [0x4242D6] = "o",
}
local CAP = { b = true, c = true, d = true }
local SKIN = { g = true, j = true, e = true, n = true }

-- By sheet and frame, from 0: which head, and where in Red's frame its first
-- line goes.
local F, B, S = "front", "back", "side"
local HEADS = {
  NORMAL = {
    { F, -4, 12 }, { B, -4, 12 }, { S, -4, 12 }, { F, -4, 13 }, { F, -4, 13 }, { B, -4, 13 }, { B, -4, 13 },
    { S, -4, 13 }, { S, -4, 13 }, { F, -4, 12 }, { F, -4, 13 }, { F, -4, 13 }, { B, -4, 12 }, { B, -4, 13 },
    { B, -4, 13 }, { S, -4, 12 }, { S, -4, 13 }, { S, -4, 13 }, { F, -4, 12 }, { F, -4, 12 },
  },
  SURF = {
    { F, -4, 12 }, { B, -4, 12 }, { S, -4, 12 }, { F, -4, 12 }, { F, -4, 12 }, { B, -4, 12 }, { B, -4, 12 },
    { S, -4, 12 }, { S, -4, 12 }, { F, -4, 12 }, { B, -4, 12 }, { S, -4, 12 },
  },
  FIELD_MOVE = {
    { F, -4, 12 }, { F, -5, 13 }, { F, -4, 12 }, { F, -4, 12 }, { F, -5, 12 }, { F, -4, 12 }, { F, -4, 12 },
    { F, -5, 12 }, { F, -5, 12 },
  },
  BIKE = {
    { F, 4, 11 }, { B, 4, 10 }, { S, 4, 10 }, { F, 3, 11 }, { F, 5, 11 }, { B, 3, 10 }, { B, 5, 10 }, { S, 4, 10 },
    { S, 5, 10 },
  },
  FISH = {
    { S, 6, 13 }, { S, 12, 12 }, { S, 9, 13 }, { S, 12, 12 }, { B, 3, 8 }, { B, 3, 14 }, { B, 4, 11 }, { B, 4, 11 },
    { F, 5, 10 }, { F, 5, 4 }, { F, 5, 6 }, { F, 4, 3 },
  },
  VS_SEEKER_BIKE = {
    { F, 4, 11 }, { F, 3, 12 }, { F, 4, 11 }, { F, 4, 11 }, { F, 3, 11 }, { F, 3, 11 },
  },
}
HEADS.VS_SEEKER = HEADS.FIELD_MOVE

-- A hand held up beside the head, and what is in it: { x, y, width, height }.
local HANDS = {
  FIELD_MOVE = {
    [3] = { hand = { 3, 21, 5, 4 }, holds = { 4, 22, 3, 3 }, ball = true },
    [4] = { hand = { 12, 20, 4, 4 }, holds = { 12, 20, 3, 4 }, ball = true },
    [5] = { hand = { 12, 16, 4, 7 }, holds = { 12, 16, 3, 4 }, ball = true },
    [6] = { hand = { 3, 21, 5, 4 }, holds = { 3, 21, 5, 4 } },
    [7] = { hand = { 11, 20, 5, 5 }, holds = { 11, 20, 5, 5 } },
    [8] = { hand = { 11, 15, 5, 8 }, holds = { 11, 15, 5, 6 } },
    [9] = { hand = { 11, 14, 5, 9 }, holds = { 11, 14, 5, 6 } },
  },
  VS_SEEKER_BIKE = {
    [3] = { hand = { 11, 20, 5, 4 }, holds = { 11, 20, 5, 4 } },
    [4] = { hand = { 19, 19, 5, 5 }, holds = { 19, 19, 5, 5 } },
    [5] = { hand = { 19, 14, 5, 8 }, holds = { 19, 14, 5, 6 } },
    [6] = { hand = { 19, 13, 5, 9 }, holds = { 19, 13, 5, 6 } },
  },
}
HANDS.VS_SEEKER = HANDS.FIELD_MOVE
local RIDES = { BIKE = true, VS_SEEKER_BIKE = true }

local function inside(area, x, y)
  return area and x >= area[1] and x < area[1] + area[3] and y >= area[2] and y < area[2] + area[4]
end

-- The pixel of a frame from 0; nil where there is nothing.
local function pixel(sheet, frame, x, y)
  local at = ((frame * sheet.height + y) * sheet.width + x) * 4
  local bytes = sheet.pixels:sub(at + 1, at + 4)
  if #bytes == 4 and bytes:byte(4) > 0 then return bytes end
end

local function partOf(bytes)
  local r, g, b = bytes:byte(1, 3)
  return PART[r * 65536 + g * 256 + b] or "a"
end

-- What Red and Leaf both have, in the sheets where they hold something long.
local function shared(looks, frame, x, y, bytes)
  return looks.leaf ~= nil and pixel(looks.leaf, frame, x, y) == bytes and not SKIN[partOf(bytes)]
end

local function lowest(looks, frame)
  for y = looks.red.height - 1, 0, -1 do
    for x = 0, looks.red.width - 1 do
      local bytes = pixel(looks.red, frame, x, y)
      if bytes and not (looks.leaf and pixel(looks.leaf, frame, x, y) == bytes) then return y end
    end
  end
  return 0
end

-- The letter of the hero's colours for a part of Red's body.
local function clothes(hero, part, view, over, rides)
  local wears = hero.wears
  if over <= SHOES and not rides and wears.shoes[part] then return wears.shoes[part] end
  if view == S and wears.side[part] then return wears.side[part] end
  return (over < LEGS and wears.legs or wears.top)[part] or "#"
end

-- What the hero has at a pixel of Red's: its own colour when it is a thing in
-- their hands (and then true too), or that of their clothes; nil for nothing.
local function dressed(looks, frame, x, y, bytes)
  local head, held = looks.heads[frame + 1], looks.hands and looks.hands[frame + 1] or {}
  local chin, part, up = head[3] + FACE, partOf(bytes), y < head[3] + FACE
  if inside(held.holds, x, y) and not SKIN[part] and part ~= "d" and (held.ball or not CAP[part]) then
    return bytes, true
  end
  if shared(looks, frame, x, y, bytes) then
    local beside = x < head[2] + 5 or x >= head[2] + 19 or y < head[3] + ROD
    if not up or beside and not looks.rides then return bytes end
    return nil
  end
  if up and not (inside(held.hand, x, y) and not (CAP[part] and y < chin - 2)) then return nil end
  return looks.hero.ink[clothes(looks.hero, part, head[1], looks.foot - y, looks.rides)]
end

-- One frame of Red's, dressed, on `canvas`: its pixels by their place.  Gives
-- how far to the right Red's frame is put.
local function body(canvas, looks, frame)
  local red, middle = looks.red, (SIZE - looks.red.width) / 2
  looks.foot = lowest(looks, frame)
  for y = 0, red.height - 1 do
    for x = 0, red.width - 1 do
      local bytes, at = pixel(red, frame, x, y), y * SIZE + x + middle
      if bytes then canvas[at], canvas.item[at] = dressed(looks, frame, x, y, bytes) end
    end
  end
  return middle
end

local function wear(canvas, hero, head, middle)
  for i, row in ipairs(hero.head[head[1]]) do
    local y = head[3] + i - 1
    for column = 1, HEAD do
      local letter, x = row:sub(column, column), head[2] + column - 1 + middle
      if letter ~= "." and x >= 0 and x < SIZE and y < SIZE and not canvas.item[y * SIZE + x] then
        canvas[y * SIZE + x] = hero.ink[letter]
      end
    end
  end
end

local function inks(colors)
  local out = {}
  for letter, rgb in pairs(colors) do out[letter] = string.char(rgb[1], rgb[2], rgb[3], 255) end
  return out
end

-- The hero in one of the player's sheets.  `what`: the end of its name in
-- FireRed.  `red` and `leaf`: theirs, { width, height, frameCount, pixels }.
function HeroClothes.dress(drawing, what, red, leaf)
  local hero = { head = drawing.head, wears = drawing.wears, ink = inks(drawing.colors) }
  local looks = { hero = hero, red = red, leaf = red.width == SIZE and leaf or nil, heads = HEADS[what],
    hands = HANDS[what], rides = RIDES[what] }
  local out = {}
  for frame = 0, #looks.heads - 1 do
    local canvas = { item = {} }
    wear(canvas, hero, looks.heads[frame + 1], body(canvas, looks, frame))
    for at = 0, SIZE * SIZE - 1 do out[#out + 1] = canvas[at] or EMPTY end
  end
  return { width = SIZE, height = SIZE, frameCount = #looks.heads, pixels = table.concat(out) }
end

local FULL, LIGHTER = 31, 8 -- a colour of the GBA goes from 0 to 31

-- The hero's colours as the notes of a sheet have them, and the ones of
-- their reflection in the water, as much lighter as Red's.
function HeroClothes.palettes(drawing)
  local letters, own, reflected = {}, { [0] = 0 }, { [0] = 0 }
  for letter in pairs(drawing.colors) do letters[#letters + 1] = letter end
  table.sort(letters)
  local function packed(rgb, more)
    local out, place = 0, 1
    for channel = 1, 3 do
      out = out + math.min(FULL, math.floor(rgb[channel] * FULL / 255 + 0.5) + more) * place
      place = place * (FULL + 1)
    end
    return out
  end
  for i = 1, 15 do
    local rgb = drawing.colors[letters[i] or letters[1]]
    own[i], reflected[i] = packed(rgb, 0), packed(rgb, LIGHTER)
  end
  return own, reflected
end

return HeroClothes
