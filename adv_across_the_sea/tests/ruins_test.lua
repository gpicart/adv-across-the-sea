-- The RUINS OF ALPH: from Route 36, Route 32 and Union Cave one gets to all of
-- it, its puzzles can be done and free their letters, and its words are
-- written with letters there are.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local Johto, RoomBlocks = Kit.module("Johto"), Kit.module("RoomBlocks")
local RuinPuzzle, RuinSecrets = Kit.module("RuinPuzzle"), Kit.module("RuinSecrets")
local HALL, OUTSIDE = "JO_RUINS_INNER_CHAMBER", "JO_RUINS_OF_ALPH"

-- A place's letters with its doors open: those on a high floor (`u`) are.
local function opened(place)
  local rows = {}
  for row in place.grid:gmatch("%S+") do rows[#rows + 1] = row end
  for _, door in ipairs(place.doors) do
    local row = rows[door[2] + 1]
    if row:sub(door[1] + 1, door[1] + 1) ~= "u" then
      rows[door[2] + 1] = row:sub(1, door[1]) .. "." .. row:sub(door[1] + 2)
    end
  end
  return table.concat(rows, "\n")
end

-- A room as a map of letters, with everything in it open.
local function gridOf(place)
  if place.grid then return opened(place) end
  if not place.room then return nil end
  local blocks, rows = RoomBlocks.new(place), {}
  for y = 0, blocks.grid.height - 1 do
    rows[y + 1] = ""
    for x = 0, blocks.grid.width - 1 do rows[y + 1] = rows[y + 1] .. (blocks:cell(x, y).coll == 0 and "." or "#") end
  end
  return table.concat(rows, "\n")
end

local maps = {}
for _, place in ipairs(Johto.places) do
  if place.id:find("^JO_RUINS_") or place.id:find("^JO_UNION_CAVE") then
    maps[place.id] = { id = place.id, grid = gridOf(place), people = place.people, doors = place.doors,
      signs = place.signs }
    maps[place.id].dry = { grid = maps[place.id].grid and maps[place.id].grid:gsub("[oO]", "#") }
  end
end

-- `seen` keeps the cells of each map, on foot or `surf`ing.
local function explore(id, x, y, seen, surf)
  local map, own = maps[id], seen[id] or {}
  seen[id] = own
  if own[x .. "," .. y] then return seen end
  own[x .. "," .. y] = true
  if map.grid then
    for cell in pairs(Reach.reached(surf and map or map.dry, x, y)) do own[cell] = true end
  else
    for _, door in ipairs(map.doors) do own[door[1] .. "," .. door[2]] = true end
  end
  for _, door in ipairs(map.doors) do
    if maps[door.to] and own[door[1] .. "," .. door[2]] and door[3] ~= "landing" then
      local to = maps[door.to].doors[door.at]
      explore(door.to, to[1], to[2], seen, surf)
    end
  end
  return seen
end

local function arrives(seen, id) return next(seen[id] or {}) ~= nil end

local walked = explore(OUTSIDE, 9, 5, {})
local cave = explore("JO_UNION_CAVE_1F", 7, 24, {}, true)
local swum = explore("JO_UNION_CAVE_1F", 7, 24, explore(OUTSIDE, 9, 5, {}, true), true)
t.check(arrives(walked, "JO_RUINS_KABUTO"), "the first chamber is a walk away")
t.check(arrives(walked, HALL) and arrives(walked, "JO_RUINS_RESEARCH_CENTER"), "and so are the hall and the center")
for id, map in pairs(maps) do
  if id:find("^JO_RUINS_") then
    local own = swum[id] or {}
    t.check(next(own), id .. " is reached")
    for _, door in ipairs(map.doors) do t.check(own[door[1] .. "," .. door[2]], id .. ": the way to " .. door.to) end
    if map.grid then
      for _, who in ipairs(map.people) do t.check(Reach.near(own, who[2], who[3]), id .. ": " .. who[1]) end
    end
  end
end
for _, chamber in ipairs({ "OMANYTE", "HO_OH" }) do
  t.check(arrives(cave, "JO_RUINS_" .. chamber), chamber .. ": through Union Cave")
end
t.check(arrives(explore(HALL, 14, 30, {}), OUTSIDE), "and nobody stays in the hall")

-- A puzzle: nothing in the square, and each piece carried to its place.
local puzzle = RuinPuzzle.new(math.random)
local pieces = {}
for y = 0, RuinPuzzle.SIDE - 1 do
  for x = 0, RuinPuzzle.SIDE - 1 do
    local piece = puzzle:pieceAt(x, y)
    if piece then
      pieces[piece] = { x, y }
      t.check(not RuinPuzzle.isInside(x, y), "piece " .. piece .. " begins outside")
    end
  end
end
t.equal(#pieces, 16, "there are sixteen")
local function hand(x, y)
  while puzzle.x ~= x do puzzle:move(puzzle.x < x and 1 or -1, 0) end
  while puzzle.y ~= y do puzzle:move(0, puzzle.y < y and 1 or -1) end
  return puzzle:touch()
end
t.check(not hand(1, 1), "there is nothing to take in the middle")
for piece, at in ipairs(pieces) do
  t.check(not puzzle:isDone(), "not done before piece " .. piece)
  hand(at[1], at[2])
  hand(RuinPuzzle.homeOf(piece))
end
t.check(puzzle:isDone(), "and done with all of them")
hand(1, 1)
hand(2, 1)
t.equal(puzzle.held, 2, "one put on another takes its place in the hand")
t.check(not puzzle:isDone(), "and it is not done then")
t.check(not puzzle:move(0, -1) or not puzzle:move(0, -1), "the hand stays on the board")

-- The letters.
local function free(...)
  local flags = {}
  for _, name in ipairs({ ... }) do flags["RUINS_SOLVED_" .. name] = true end
  return RuinSecrets.letters(function(flag) return flags[flag] end)
end
t.equal(#free(), 0, "no letter before the first picture")
t.equal(#free("KABUTO"), 11, "from A to K")
t.equal(free("OMANYTE")[1], 11, "from L on")
t.equal(#free("KABUTO", "OMANYTE", "AERODACTYL"), 23, "three give all but three and the signs")
t.equal(#free("KABUTO", "OMANYTE", "AERODACTYL", "HO_OH"), 28, "and the four, all of them")
-- As the engine reads it (src/core/game3/pokemon.lua, unownLetter).
local Pokemon = {}
function Pokemon.unownLetter(p)
  local function two(shift) return math.floor(p / 2 ^ shift) % 4 end
  return (two(24) * 64 + two(16) * 16 + two(8) * 4 + two(0)) % 28
end
for letter = 0, 27 do
  for _ = 1, 20 do
    t.equal(Pokemon.unownLetter(RuinSecrets.personality(letter, math.random)), letter, "letter " .. letter)
  end
end

-- Wild ones take a letter that is free, there and nowhere else.
local wrapped
local solved = {}
local engine = { Space = {}, Flags = { getFlag = function(_, _, id) return solved[id] == true end } }
RuinSecrets.new(Johto, engine):install({ wrap = function(_, _, with) wrapped = with end })
local function same(found) return found end
t.equal(wrapped(same, { species = "UNOWN" }, { mapId = HALL }), nil, "nobody in the hall at first")
t.equal(wrapped(same, { species = "NATU" }, { mapId = OUTSIDE }).personality, nil, "others are left alone")
solved[Johto.flags + Johto.story.flags.RUINS_SOLVED_HO_OH] = true
local one = wrapped(same, { species = "UNOWN" }, { mapId = HALL })
t.check(Pokemon.unownLetter(one.personality) >= 23 and Pokemon.unownLetter(one.personality) <= 25, "one of X, Y, Z")

-- With the RADIO on, those that the player has not caught.
t.equal(table.concat(RuinSecrets.missing({ 0, 1, 2 }, { [1] = true }), " "), "0 2", "the missing ones")
t.equal(#RuinSecrets.missing({ 0, 1 }, { [0] = true, [1] = true }), 2, "with none missing, any")

-- What is written on the floors fits.
local words, letters = Kit.module("RuinWords"), Kit.module("RuinLetters")
for _, name in ipairs({ "Kabuto", "Omanyte", "Aerodactyl", "HoOh" }) do
  for _, line in ipairs(words[name].floor) do
    t.check(#line <= 16, name .. ": " .. line)
    for letter in line:gmatch("%a") do t.check(letters[letter], "there is a letter " .. letter) end
  end
end

t.finish()
