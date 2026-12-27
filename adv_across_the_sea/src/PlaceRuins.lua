-- The RUINS OF ALPH, between Route 32 and Route 36, on Crystal's plan: four
-- chambers in the hills, two of them past the water or from under Union Cave,
-- the hall they all fall to, and the center of those who study them.
local RuinWords = require((...):gsub("[^.]+$", "") .. "RuinWords")

local function mouth(x, y, to, at) return { x, y, "opening", to = to, at = at } end

local function chamber(x, y, name) return mouth(x, y, "JO_RUINS_" .. name, 1) end

return {
  id = "JO_RUINS_OF_ALPH",
  mapType = 3, -- a road
  song = "MUS_RG_SEVII_ROUTE",
  border = "t",
  grid = [[
    tttttttttttttttttttttttt
    tttttttttttttttttttttttt
    ttttttxxxxxxxxtttttttttt
    ttttttxxxxxxxxtttttttttt
    ttttttxxxxxxx^^^^^^^tttt
    ttttttxxxxxxx^^^^^^^tttt
    ttttoooo....^^^^^^^^tttt
    ttttoooo....^^^^^^^^tttt
    ttttoooott........i,tttt
    ttttoooott........,,tttt
    tt^^oooo^^^^^^^^..xxxxtt
    tt^^oooo^^^^^^^^..xxxxtt
    tt^^oooo^^^^^^^^..xxxxtt
    tt^^oooo^^^^^^^^..xxxxtt
    tt^^oooo^^^^^^^^....i,tt
    tt^^oooo^^^^^^^^....,,tt
    tt^^^^^^^^^^,,....tttttt
    tt^^^^^^^^^^......tttttt
    tt^^^^^^^^^^..i.tttttttt
    tt^^^^^^^^^^..,,tttttttt
    tt^^,,^^^^^^..,,xxxxxxtt
    tt^^v,^^^^^^..,xxxxxxxtt
    ttgg,,,,,,^^...xxxxxxxtt
    ttgg,,,,,,^^....xxxxxxtt
    ttggtt^^^^^^^^..tttttttt
    ttggtt^^^^^^^^..tttttttt
    ttgg^^^^^^^^^^..^^^^tttt
    ttgg^^^^^^^^^^..^^^^tttt
    tt^^^^^^^^^^^^oooo^^^^tt
    tt^^^^^^^^^^^^oooo^^^^tt
    tt^^^^^^,,^^^^oooo^^^^tt
    tt^^^^^^,,^^^^oooo^^^^tt
    tt^^,,^,,,,,,^..^^^^^^tt
    tt^^,,^vvvvvv^..^^^^^^tt
    tttt,,,,,,,>,,..^^^^^^tt
    ttttvvvvvvvJ,,..^^^^^^tt
    tttt,,,,......,,....tttt
    tttt,,,,............tttt
    tttttttttttttttttttttttt
    tttttttttttttttttttttttt
  ]],
  things = {
    { "gate", 7, 5 }, { "gateLight", 8, 6 }, { "researchCenter", 18, 13 }, { "sideGate", 15, 23 },
    { "mouth", 16, 7 }, { "mouth", 4, 31 }, { "mouth", 18, 35 }, { "mouth", 4, 19 }, { "mouth", 12, 15 },
    { "mouth", 8, 21 }, { "mouth", 8, 29 },
  },
  doors = {
    { 9, 5, "opening", to = "JO_RUINS_NORTH_GATE", at = 1 },
    { 10, 5, "opening", to = "JO_RUINS_NORTH_GATE", at = 1, aside = true },
    { 15, 22, "right", to = "JO_RUINS_EAST_GATE", at = 1 },
    chamber(16, 7, "KABUTO"),
    chamber(4, 31, "OMANYTE"),
    chamber(18, 35, "AERODACTYL"),
    chamber(4, 19, "HO_OH"),
    mouth(12, 15, "JO_RUINS_INNER_CHAMBER", 1),
    { 19, 13, "door", to = "JO_RUINS_RESEARCH_CENTER", at = 1 },
    mouth(8, 21, "JO_UNION_CAVE_B1F", 1),
    mouth(8, 29, "JO_UNION_CAVE_B1F", 2),
  },
  people = {
    { "OBJ_EVENT_GFX_BOY", 6, 22, "left", name = "nathan", trainer = "nathan", sight = 1, talk = {
      { "say", "I only hear them near the big hall. A\nlittle voice for each letter." },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", 13, 17, "left", name = "scholar", hidden = "RUINS_SCHOLAR_OFF", talk = {
      { "say", "We've measured this hall five times.\nIt's empty, and yet…\\p"
        .. "The moment one of the four pictures is\nwhole, we'll know what it was for." },
    } },
    { "OBJ_EVENT_GFX_FISHER", 15, 19, "down", hidden = "RUINS_VISITORS_OFF", talk = {
      { "say", "I came to look at old stones, and one\nof them opened its eye at me!" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 16, 13, "down", hidden = "RUINS_VISITORS_OFF", talk = {
      { "say", "I want the ones of my name. I'm short\nof two!" },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 14, 8, "right", hidden = "RUINS_VISITORS_OFF", talk = {
      { "say", "Is there one for the question mark?\nThere has to be." },
    } },
  },
  signs = {
    { 18, 8, "MYSTERY STONE PANEL CHAMBER" },
    { 14, 18, "RUINS OF ALPH\nVISITORS WELCOME" },
    { 20, 14, "RESEARCH CENTER\nOF THE RUINS" },
  },
  -- Whoever comes out of the hall with one of its letters.
  scenes = {
    { cells = { { 13, 16 } }, var = "RUINS", is = 0, steps = RuinWords.met("down") },
    { cells = { { 12, 17 } }, var = "RUINS", is = 0, steps = RuinWords.met("right") },
  },
}
