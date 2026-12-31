-- The insides of Routes 27 and 26: three houses, and the gate of the LEAGUE,
-- which leads to Route 28 too.
local INSIDE = 8

local function home(id, town, at, mats, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_FUCHSIA", things = things, people = people, signs = signs,
    room = { walls = "old", width = 10, height = 8, mats = mats },
    doors = { { 4, 7, "down", to = town, at = at } } }
end

local SANDSTORM = {
  { "ifSet", "SANDSTORM_GIVEN", yes = {
    { "say", "It's SANDSTORM. The sand stings friend\nand foe, so think before you use it.\\pGood luck!" },
  }, no = {
    { "say", "Where are you going with your POKéMON?\nTo the LEAGUE?\\p"
      .. "And do they trust you enough for that?\nLet me look at the first one…" },
    { "ifFond", 150, yes = {
      { "say", "Oh! It trusts you with its eyes\nclosed!\\p"
        .. "It does my heart good to meet such a\nTRAINER. Take this for the road." },
      { "item", "ITEM_TM37" },
      { "set", "SANDSTORM_GIVEN" },
    }, no = {
      { "say", "It doesn't know you well yet, and up\nthere that could cost you.\\p"
        .. "Walk with it a while, and come back." },
    } },
  } },
}

local WEEK = {
  { "ask", "There's a letter on the table.\nRead it?", yes = {
    { "say", "Dear brothers and sisters:\\pBe good to TRAINERS. If one speaks to\nyou, give them something useful!\\p"
      .. "With love, MONICA" },
    { "ask", "There's a list, too. Read on?", yes = {
      { "say", "Monday: MONICA, ROUTE 40\nTuesday: TUSCANY, ROUTE 29\\p"
        .. "Wednesday: WESLEY, LAKE OF RAGE\nThursday: ARTHUR, ROUTE 36\\p"
        .. "Friday: FRIEDA, ROUTE 32\nSaturday: SANTOS, BLACKTHORN CITY\\p"
        .. "Sunday: SUNNY, ROUTE 37" },
    } },
  } },
}

local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE", "RISING_BADGE" }

-- `yes` for who has the eight.
local function ifBadges(yes, no)
  for i = #BADGES, 1, -1 do yes = { { "ifSet", BADGES[i], yes = yes, no = no } } end
  return yes
end

-- The way to MT. SILVER is for the CHAMPION of the three regions
-- (src/SilverPass.lua).
local SILVER_PASS = {
  { "call", "silverPass", cases = { {
    { "say", "Hold on… {PLAYER}? The CHAMPION of\nHOENN, KANTO and JOHTO?\\p"
      .. "PROF. OAK called about you! He says\nyou can take care of yourself.\\p"
      .. "Then the way to MT. SILVER is open.\nVery strong POKéMON live there!" },
    { "ifFacing", "down", yes = { { "walk", "player", "right", "look left" } } },
    { "walk", "west", "up", "look right" },
    { "set", "SILVER_ROAD_OPEN" },
    { "clear", "SILVER_GUARD_ASIDE_OFF" },
  } }, no = {
    { "say", "That way is MT. SILVER, and it's far\ntoo dangerous.\\p"
      .. "Only who is CHAMPION in HOENN, KANTO\nand JOHTO may go." },
  } },
}

return {
  home("JO_ROUTE_27_HOUSE", "JO_ROUTE_27", 1, { 0, 4, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "roundWindow", 3, 0 }, { "chinaCupboard", 6, 0 }, { "smallPine", 9, 6 },
    { "quiltTable", 1, 4 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_WOMAN", 6, 4, "down", name = "granny", talk = SANDSTORM },
  }, { { 0, 1, "A shelf of books about friendship." }, { 1, 1, "A shelf of books about friendship." } }),
  home("JO_ROUTE_26_HEAL_HOUSE", "JO_ROUTE_26", 2, { 0, 4, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "paperWindow", 3, 0 }, { "oldTelevision", 6, 0 }, { "clayStove", 7, 0 },
    { "oldDrawers", 9, 0 }, { "lowTable", 1, 4 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_WOMAN_2", 7, 4, "down", name = "host", talk = {
      { "say", "Your POKéMON look a bit tired. Let\nthem rest here for a while." },
      { "rest" },
      { "say", "There, good as new! Up you go!" },
    } },
  }, { { 0, 1, "Books about POKéMON, read many times." }, { 1, 1, "Books about POKéMON, read many times." } }),
  home("JO_ROUTE_26_WEEK_HOUSE", "JO_ROUTE_26", 3, { 2, 3, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "oldBooks", 2, 0 }, { "paperWindow", 5, 0 }, { "oldDrawers", 9, 0 },
    { "lowTable", 3, 3 }, { "smallPine", 9, 6 }, { "entrance", 3, 7 },
  }, {}, { { 4, 4, WEEK }, { 5, 4, WEEK } }),
  {
    id = "JO_LEAGUE_GATE",
    mapType = INSIDE,
    like = "FR_ROUTE_22_NORTH_ENTRANCE",
    west = 5,
    doors = { { 8, 10, "down", to = "JO_ROUTE_26", at = 1 }, { 8, 1, "up", to = "JO_VICTORY_ROAD", at = 1 },
      { 1, 5, "left", to = "JO_ROUTE_28", at = 2 } },
    people = {
      { "OBJ_EVENT_GFX_POLICEMAN", 8, 2, "down", name = "guard", hidden = "LEAGUE_GATE_OPEN", talk = ifBadges({
        { "say", "Let me count your BADGES…\nEight BADGES of JOHTO!\\p"
          .. "You've earned the right to go through\nVICTORY ROAD, up to the LEAGUE.\\p"
          .. "Go on! And come back CHAMPION!" },
        { "ifFacing", "left", yes = { { "walk", "player", "down", "look up" } } },
        { "walk", "guard", "right", "look down" },
        { "set", "LEAGUE_GATE_OPEN" },
        { "clear", "LEAGUE_GUARD_ASIDE_OFF" },
      }, { { "say", "Only TRAINERS with the eight BADGES of\nJOHTO go on from here." } }) },
      { "OBJ_EVENT_GFX_POLICEMAN", 9, 2, "down", name = "aside", hidden = "LEAGUE_GUARD_ASIDE_OFF", talk = {
        { "say", "VICTORY ROAD is right ahead, and then\nthe LEAGUE.\\p"
          .. "Strong ones live in there. Take care!" },
      } },
      { "OBJ_EVENT_GFX_POLICEMAN", 2, 5, "right", name = "west", hidden = "SILVER_ROAD_OPEN", talk = SILVER_PASS },
      { "OBJ_EVENT_GFX_POLICEMAN", 2, 4, "right", name = "westAside", hidden = "SILVER_GUARD_ASIDE_OFF", talk = {
        { "say", "MT. SILVER is that way. Trust in your\nPOKéMON, and don't go too far alone." },
      } },
      { "OBJ_EVENT_GFX_POLICEMAN", 14, 5, "left", name = "east", talk = {
        { "say", "That way are VIRIDIAN CITY and the\nrest of KANTO. The way is closed." },
      } },
    },
    signs = {},
    scenes = {},
  },
}
