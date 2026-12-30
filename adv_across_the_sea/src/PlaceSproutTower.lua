-- SPROUT TOWER: three floors around a pillar that sways, laid out as they
-- have always been, and the sages who train in them.  At the top is their
-- ELDER; when the player gets there Silver has just beaten him.
local folder = (...):gsub("[^.]+$", "")
local RoomLetters = require(folder .. "RoomLetters")

local TOWN = "JO_VIOLET_CITY"
local STATUE = "The figure of a POKéMON.\nIt looks very noble."
local PILLAR = { "pillar", 6, -1 }

-- `rows` begin on the first row of floor.  The pillar is before them all.
local function floor(place, rows, pillar)
  place.mapType, place.song = 8, "MUS_RG_POKE_TOWER"
  place.room = { walls = "dojo", width = 16, height = place.height or 17 }
  place.things = RoomLetters.of(rows, 2, "logs", place.things)
  for _, stairs in ipairs(place.stairs) do place.things[#place.things + 1] = stairs end
  place.things[#place.things + 1] = { "pillarHole", 6, 7 }
  place.things[#place.things + 1] = pillar
  return place
end

-- Silver, from beside the pillar, where the ELDER is seen; `x`: the player's
-- column.  He comes down to the cell above the player's.
local function silver(x)
  local come = { "walk", "silver" }
  for _ = x + 1, 8 do come[#come + 1] = "left" end
  for _ = 9, x do come[#come + 1] = "right" end
  for _ = 5, 7 do come[#come + 1] = "down" end
  return { cells = { { x, 8 } }, var = "TOWER", is = 0, steps = {
    { "walk", "player", "look up" },
    { "say", "ELDER: You fight very well, that's\ntrue. I'll give you what I promised.\\p"
      .. "But treat your POKéMON better. You\nare much too hard on them.\\p"
      .. "They aren't something to fight with…" },
    { "walk", "silver", "look down", "!", "wait" },
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    come,
    { "say", "SILVER: …Humph!\nHe calls himself ELDER, and he's weak.\\p"
      .. "Of course he is. All that nonsense\nabout being nice to POKéMON!\\p"
      .. "I only want the strong ones. The rest\nare no use to me." },
    { "dark", { "sound", "SE_WARP_IN" }, { "leave", "silver" } },
    { "set", "SILVER_LEFT_TOWER" },
    { "var", "TOWER", 1 },
    { "song" },
  } }
end

local FIRST = {
  "................",
  "..============..",
  "..|..........|..",
  "..|..........|..",
  "..|..........|..",
  "..|..........|..",
  "..|..........|..",
  "==|..........|==",
  "..|..........|..",
  "..|..........|..",
  "..|..........|..",
  "..|..........|..",
  "..====....====..",
}

local SECOND = {
  "..|..........|..",
  "..|.........==..",
  "..|.............",
  "..|...oooo......",
  "..|...oooo......",
  "..|.oo....oo....",
  "..|.oo....oo....",
  "..==oo....oo====",
  "..|.oo....oo.|..",
  "..|...oooo...|..",
  "..|...oooo...|..",
  "..|..........|..",
  "..============..",
  "................",
}

local THIRD = {
  "oo|..........|oo",
  "oo|..........|oo",
  "oo|..........|oo",
  "oo|..........|oo",
  "oo|..........|oo",
  "oo====....====oo",
  "oo...|....|...oo",
  "oooo.|....|.oooo",
  "oooo.|....|.oooo",
  "oooo.|....|.oooo",
  "oooo.|....|.oooo",
  "oo...|....|...oo",
  "oo====....====oo",
  "oo............oo",
  "oo............oo",
  "oo............oo",
}

return {
  floor({
    id = "JO_SPROUT_TOWER_1F",
    things = {
      { "fan", 1, 0 }, { "scroll", 4, 0 }, { "scroll", 11, 0 }, { "fan", 14, 0 },
      { "lowStatue", 5, 15 }, { "lowStatue", 10, 15 }, { "gymMat", 7, 16 },
    },
    stairs = { { "heldUpLeft", 2, 4 }, { "railsUpLeft", 0, 5 }, { "railsUpRight", 14, 3 } },
    doors = {
      { 7, 16, "down", to = TOWN, at = 5 },
      { 4, 5, "stairsLeft", to = "JO_SPROUT_TOWER_2F", at = 1 },
      { 1, 6, "stairsLeft", to = "JO_SPROUT_TOWER_2F", at = 2 },
      { 14, 4, "stairsUp", to = "JO_SPROUT_TOWER_2F", at = 3 },
      { 8, 16, "down", to = TOWN, at = 5, aside = true },
    },
    people = {
      { "sage", 5, 4, "down", name = "greeter", talk = {
        { "say", "At the top the ELDER waits. If he\nsees you're worthy, he'll give you\\l"
          .. "something against the dark." },
      } },
      { "sage", 4, 8, "right", talk = {
        { "say", "Climb with care. A clear mind is\nlighter than an empty one." },
      } },
      { "sage", 0, 4, "up", name = "chow", trainer = "chow", sight = 3, talk = {
        { "say", "We all live by helping one another.\nBe thankful for it, every day." },
      } },
      { "OBJ_EVENT_GFX_OLD_WOMAN", 9, 13, "left", talk = {
        { "say", "They made this tower long ago, as a\nplace to train with POKéMON." },
      } },
      { "OBJ_EVENT_GFX_WOMAN_2", 7, 10, "up", talk = {
        { "say", "See how the pillar moves? They're\ntraining upstairs!\\p"
          .. "The story goes that it was once a\nBELLSPROUT, thirty metres tall." },
      } },
      { "OBJ_EVENT_GFX_ITEM_BALL", 14, 8, "down", hidden = "TOWER_1F_ITEM", found = "ITEM_PARALYZE_HEAL" },
    },
    signs = { { 5, 16, STATUE }, { 10, 16, STATUE }, { 11, 1, "“Bend, and you won't break.”" } },
  }, FIRST, PILLAR),
  floor({
    id = "JO_SPROUT_TOWER_2F",
    things = {
      { "fan", 0, 0 }, { "scroll", 4, 0 }, { "scroll", 11, 0 }, { "fan", 14, 0 },
      { "lowStatue", 12, 15 },
    },
    height = 18, -- a row more, to walk by the stairs
    stairs = { { "wellLeft", 3, 5 }, { "wellLeft", 0, 6 }, { "wellRight", 14, 4 }, { "heldUpRight", 8, 14 } },
    doors = {
      { 4, 5, "stairsDown", to = "JO_SPROUT_TOWER_1F", at = 2 },
      { 1, 6, "stairsDown", to = "JO_SPROUT_TOWER_1F", at = 3 },
      { 14, 4, "stairsRight", to = "JO_SPROUT_TOWER_1F", at = 4 },
      { 8, 15, "stairsUp", to = "JO_SPROUT_TOWER_3F", at = 1 },
    },
    people = {
      { "sage", 7, 16, "left", name = "nico", trainer = "nico", sight = 3, talk = {
        { "say", "However hard we fight in here, the\ntower stays standing." },
      } },
      { "sage", 10, 4, "left", name = "edmond", trainer = "edmond", sight = 4, talk = {
        { "say", "The pillar gives way, and so the\ntower stands. Even earthquakes!" },
      } },
      { "OBJ_EVENT_GFX_ITEM_BALL", 1, 2, "down", hidden = "TOWER_2F_ITEM", found = "ITEM_X_ACCURACY" },
    },
    signs = { { 12, 16, STATUE } },
  }, SECOND, PILLAR),
  floor({
    id = "JO_SPROUT_TOWER_3F",
    things = {
      { "scroll", 4, 0 }, { "scroll", 11, 0 }, { "scroll", 7, 0 }, { "scroll", 8, 0 },
      { "lowStatue", 6, 1 }, { "lowStatue", 9, 1 }, { "lowStatue", 3, 15 }, { "lowStatue", 12, 15 },
    },
    height = 18,
    stairs = { { "wellRight", 8, 15 } },
    doors = { { 8, 15, "stairsRight", to = "JO_SPROUT_TOWER_2F", at = 4 } },
    people = {
      { "sage", 8, 3, "down", name = "elder", trainer = "li", won = {
        { "say", "ELDER: You and your POKéMON will use\nthis well. Take it!" },
        { "item", "ITEM_HM05" },
        { "set", "FLASH_GIVEN" },
        { "say", "ELDER: It's FLASH. It lights up even\nthe darkest place of all.\\p"
          .. "Outside a battle you'll need the\nBADGE of VIOLET's GYM." },
      }, talk = {
        { "ifSet", "FLASH_GIVEN", no = { { "item", "ITEM_HM05" }, { "set", "FLASH_GIVEN" } } },
        { "say", "ELDER: May you learn on your way,\nand grow with it." },
      } },
      { "silver", 8, 4, "up", hidden = "SILVER_LEFT_TOWER" },
      { "sage", 6, 14, "right", name = "jin", trainer = "jin", sight = 3, talk = {
        { "say", "The TRAINER grows with the POKéMON.\nNo, wait. Is it the other way?" },
      } },
      { "sage", 6, 9, "down", name = "troy", trainer = "troy", sight = 2, talk = {
        { "say", "The ELDER is only a few steps away.\nWalk them slowly." },
      } },
      { "sage", 9, 12, "left", name = "neal", trainer = "neal", sight = 3, talk = {
        { "say", "What the ELDER gives lights up the\ndark. My head does it too, a bit." },
      } },
      { "OBJ_EVENT_GFX_ITEM_BALL", 4, 15, "down", name = "ball1", hidden = "TOWER_3F_POTION", found = "ITEM_POTION" },
      { "OBJ_EVENT_GFX_ITEM_BALL", 12, 2, "down", name = "ball2", hidden = "TOWER_3F_ROPE",
        found = "ITEM_ESCAPE_ROPE" },
    },
    signs = { { 6, 2, STATUE }, { 9, 2, STATUE }, { 3, 16, STATUE }, { 12, 16, STATUE },
      { 7, 1, "A BELLSPROUT, in four strokes of ink.\nIt looks strong." },
      { 8, 1, "“First the root, and then the leaf.”" } },
    scenes = { silver(6), silver(9) },
  }, THIRD, { "pillarTop", 6, 5 }),
}
