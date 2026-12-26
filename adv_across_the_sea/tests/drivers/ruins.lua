-- The RUINS OF ALPH by the buttons: the two ways in, a puzzle and the fall
-- under it, the UNOWN and those who study them, the walls that open, and
-- LAPRAS below Union Cave.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/ruins.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, look = J.Kit, J.flag, J.look
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local SOURCE = "mods.adv_across_the_sea.src."
local OUTSIDE, HALL, ROOM = "JO_RUINS_OF_ALPH", "JO_RUINS_INNER_CHAMBER", "JO_RUINS_"
local STILL, UNOWN, FRIDAY = 30, 201, 6

local function setUp() J.begin(OUTSIDE, 14, 17) end

local function give(item)
  M.Bag.add(M.Session.bag, require(SOURCE .. "JohtoItems").numbers()[item] or
    M.Constants.of("emerald").items.byName[item], 1)
end

local function gates()
  J.through("JO_ROUTE_36", 47, 12, "down", ROOM .. "NORTH_GATE", "the gate of Route 36")
  U.wait(STILL)
  Kit.shot("north-gate")
  J.through(ROOM .. "NORTH_GATE", 4, 8, "down", OUTSIDE, "into the ruins")
  U.wait(STILL)
  Kit.shot("north")
  J.through("JO_ROUTE_32", 9, 4, "left", ROOM .. "EAST_GATE", "the gate of Route 32")
  J.through(ROOM .. "EAST_GATE", 2, 5, "left", OUTSIDE, "into the ruins, by the east")
  U.wait(STILL)
  Kit.shot("east")
  J.through(OUTSIDE, 14, 22, "right", ROOM .. "EAST_GATE", "and out")
end

local function outside()
  look(OUTSIDE, { { 9, 7 }, { 17, 9 }, { 19, 15 }, { 13, 19 }, { 6, 23 }, { 8, 32 }, { 17, 37 } }, "outside")
  J.meets(OUTSIDE, "scholar", "scholar-outside")
  for _, door in ipairs({ { 16, 8, "KABUTO" }, { 4, 32, "OMANYTE" }, { 18, 36, "AERODACTYL" }, { 4, 20, "HO_OH" },
    { 12, 16, "INNER_CHAMBER" }, { 19, 14, "RESEARCH_CENTER" } }) do
    J.through(OUTSIDE, door[1], door[2], "up", ROOM .. door[3], "into " .. door[3])
    U.wait(STILL)
    Kit.shot("in-" .. door[3])
  end
  J.beat(OUTSIDE, "nathan")
end

local function rooms()
  for _, name in ipairs({ "KABUTO", "OMANYTE", "AERODACTYL", "HO_OH" }) do
    look(ROOM .. name .. "_ITEMS", { { 2, 8 } }, "items-" .. name)
    look(ROOM .. name .. "_WORDS", { { 9, 9 } }, "words-" .. name)
  end
  look(HALL, { { 9, 4 }, { 9, 17 }, { 9, 28 } }, "hall")
  J.through(HALL, 9, 17, "up", OUTSIDE, "up the ladder")
  J.through(ROOM .. "KABUTO_ITEMS", 2, 3, "up", ROOM .. "KABUTO_WORDS", "up to the words")
  J.through(ROOM .. "KABUTO_WORDS", 15, 11, "right", HALL, "and down the hole")
  U.wait(STILL)
  Kit.shot("fallen")
end

-- The hand of the puzzle that is on the screen, to a cell.
local function hand(puzzle, x, y)
  while puzzle.x ~= x do Kit.tap(puzzle.x < x and "right" or "left", 4) end
  while puzzle.y ~= y do Kit.tap(puzzle.y < y and "down" or "up", 4) end
  Kit.tap("a", 4)
end

local function solve(puzzle, name)
  local Puzzle = require(SOURCE .. "RuinPuzzle")
  for y = 0, Puzzle.SIDE - 1 do
    for x = 0, Puzzle.SIDE - 1 do
      local piece = not Puzzle.isInside(x, y) and puzzle:pieceAt(x, y)
      if piece then
        hand(puzzle, x, y)
        if piece == 6 then Kit.shot(name .. "-held") end
        hand(puzzle, Puzzle.homeOf(piece))
      end
    end
  end
end

-- Up to a panel, and what is on it put together.
local function puzzle(chamber)
  local Screen, seen = require(SOURCE .. "RuinPuzzleScreen"), nil
  local new = Screen.new
  Screen.new = function(...)
    seen = new(...)
    return seen
  end
  Kit.go(ROOM .. chamber, 2, 4, "up")
  U.wait(STILL)
  Kit.shot("before-" .. chamber)
  Kit.tap("a", 60)
  Kit.press("a", function() return seen end, 600)
  Screen.new = new
  U.wait(60)
  Kit.shot("puzzle-" .. chamber)
  solve(seen.puzzle, "puzzle-" .. chamber)
  U.wait(20)
  Kit.shot("whole-" .. chamber)
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(60)
  Kit.shot("shaking-" .. chamber)
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == HALL and not M.Warp._busy end, 900)
  Kit.equal(M.Map.current, HALL, chamber .. ": down to the hall")
  Kit.check(flag("RUINS_SOLVED_" .. chamber), "and it is done")
  U.wait(60)
  Kit.shot("down-" .. chamber)
  J.through(ROOM .. chamber, 2, 5, "up", HALL, "the hole stays open")
end

local function puzzles()
  puzzle("KABUTO")
  puzzle("AERODACTYL")
end

local function morePuzzles()
  puzzle("OMANYTE")
  puzzle("HO_OH")
end

-- What the engine rolls in the hall.
local function rolls(count)
  local Encounters, out = require("src.core.game3.encounters"), {}
  for _ = 1, count do
    local found = Encounters.onStep(HALL, "land", { enterFromOther = false })
    if found then out[#out + 1] = found end
  end
  return out
end

local function unown()
  for _, chamber in ipairs({ "KABUTO", "OMANYTE", "AERODACTYL", "HO_OH" }) do
    M.Flags.setFlag(M.Space.store, nil, J.flagId("RUINS_SOLVED_" .. chamber), false)
  end
  Kit.go(HALL, 9, 21, "down")
  require("src.core.game3.field_semantics").setVar(M.Session, "repelSteps", 0)
  Kit.equal(#rolls(400), 0, "nobody in the hall before a picture is whole")
  Kit.setFlag(J.flagId("RUINS_SOLVED_OMANYTE"))
  local found = rolls(400)
  Kit.check(#found > 0, #found .. " came out then")
  for _, one in ipairs(found) do
    local letter = require("src.core.game3.pokemon").unownLetter(one.personality)
    if one.species ~= UNOWN or letter < 11 or letter > 17 then Kit.check(false, "from L to R, not " .. letter) end
  end
  for _ = 1, 200 do
    if M.Battle.isActive() then break end
    Kit.step("left")
    Kit.step("right")
  end
  Kit.check(M.Battle.isActive(), "one comes out while walking")
  U.wait(400)
  Kit.shot("unown")
  Story.settle(Kit.game, { limit = 20000 })
end

local function giveUnown(letter)
  M.Party.giveMon(M.Session, UNOWN, 5, nil,
    { fixedPersonality = require(SOURCE .. "RuinSecrets").personality(letter, math.random) })
end

local function research()
  Kit.go(HALL, 9, 17, "up")
  giveUnown(3)
  J.through(HALL, 9, 17, "up", OUTSIDE, "out with one of them")
  U.wait(60)
  Kit.step("down")
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(60)
  Kit.shot("scholar")
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == ROOM .. "RESEARCH_CENTER" and M.Message.isOpen() end, 1500)
  U.wait(60)
  Kit.shot("center")
  Kit.finish("a")
  Kit.equal(J.var("RUINS"), 2, "the center knows")
  Kit.check(flag("RUINS_SCHOLAR_OFF") and not flag("RUINS_VISITORS_OFF"), "and the news go round")
  J.meets(ROOM .. "RESEARCH_CENTER", "counter", "count-one")
  M.Session.party = { M.Session.party[1] }
  local boxes = M.Session.storage.boxes
  local mons = {}
  for letter = 0, 27 do
    mons[#mons + 1] = { species = UNOWN, level = 5,
      personality = require(SOURCE .. "RuinSecrets").personality(letter, math.random) }
  end
  local first = next(boxes)
  boxes[first].mons = mons
  J.meets(ROOM .. "RESEARCH_CENTER", "counter", "count-all")
  Kit.equal(J.has("ITEM_RARE_CANDY"), 3, "the prize for all of them")
  boxes[first].mons = {}
  look(HALL, { { 3, 9 }, { 12, 17 }, { 9, 22 } }, "visitors")
end

local function secret(chamber, name)
  Kit.go(ROOM .. chamber, 3, 2, "up")
  Kit.tap("a", 60)
  Kit.shot(name)
  Kit.finish("a")
  return flag("RUINS_WALL_" .. chamber)
end

local function secrets()
  for _, row in ipairs({ { "KABUTO", function() give("ITEM_ESCAPE_ROPE") end },
    { "OMANYTE", function() give("ITEM_WATER_STONE") end },
    { "AERODACTYL", function() M.Session.party[1].moves[1] = 148 end },
    { "HO_OH", function() M.Session.party[1].species = 250 end } }) do
    Kit.check(not secret(row[1], "wall-" .. row[1]), row[1] .. ": shut")
    row[2]()
    Kit.check(secret(row[1], "opens-" .. row[1]), row[1] .. ": open")
    U.wait(STILL)
    Kit.shot("open-" .. row[1])
    J.through(ROOM .. row[1], 3, 2, "up", ROOM .. row[1] .. "_ITEMS", "behind the wall")
  end
  Kit.equal(J.has("ITEM_ESCAPE_ROPE"), 0, "the rope stayed there")
end

local function lapras()
  local date = os.date
  rawset(os, "date", function(format, at)
    local out = date(format, at)
    if type(out) == "table" then out.wday = FRIDAY end
    return out
  end)
  look("JO_UNION_CAVE_B1F", { { 9, 4 }, { 8, 18 } }, "b1f")
  Kit.go("JO_UNION_CAVE_B2F", 16, 4, "down")
  Kit.check(not flag("LAPRAS_AWAY"), "it sings on FRIDAYS")
  Kit.go("JO_UNION_CAVE_B2F", 10, 31, "right")
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
  Kit.shot("lapras")
  Kit.press("a", M.Battle.isActive, 900)
  U.wait(300)
  Kit.shot("lapras-battle")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  Kit.go("JO_UNION_CAVE_B1F", 17, 30, "down")
  Kit.go("JO_UNION_CAVE_B2F", 16, 4, "down")
  Kit.check(flag("LAPRAS_AWAY"), "and once each of them")
  rawset(os, "date", date)
  if os.date("*t").wday ~= FRIDAY then
    J.setVar("LAPRAS_DAY", 0)
    M.Flags.setFlag(M.Space.store, nil, J.flagId("LAPRAS_AWAY"), false)
    Kit.go("JO_UNION_CAVE_B1F", 17, 30, "down")
    Kit.go("JO_UNION_CAVE_B2F", 16, 4, "down")
    Kit.check(flag("LAPRAS_AWAY"), "and on no other day")
  end
end

-- Emerald asks what is walked on: somebody has to come out in each cave and
-- each tower of Johto, on foot.
local function floorOf(Encounters)
  for y = 0, 40 do
    for x = 0, 40 do
      if Encounters.encounterTypeAt(x, y) == 1 then return { x = x, y = y } end
    end
  end
end

local function caves()
  require("src.core.game3.field_semantics").setVar(M.Session, "repelSteps", 0)
  local Encounters = require("src.core.game3.encounters")
  for id, wild in pairs(require(SOURCE .. "Johto").wilds) do
    if wild.inside and id ~= HALL then
      Kit.go(id, 5, 5, "down")
      local found, at = 0, floorOf(Encounters)
      for _ = 1, 600 do
        if Encounters.onStep(id, nil, { x = at.x, y = at.y }) then found = found + 1 end
      end
      Kit.check(found > 0, ("%s: %d come out"):format(id, found))
    end
  end
end

local PARTS = { gates = gates, outside = outside, rooms = rooms, puzzles = puzzles, morePuzzles = morePuzzles,
  unown = unown, research = research, secrets = secrets, caves = caves, lapras = lapras }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("ruins", only and { setUp, only }
  or { setUp, gates, outside, rooms, puzzles, morePuzzles, unown, research, secrets, caves, lapras })
