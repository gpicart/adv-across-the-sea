-- Mahogany Town, home of the NINJA, between the mountains: a shop that sells
-- more than sweets, and PRYCE's GYM, where nobody gets in until the LAKE OF
-- RAGE is calm again.  The road to the east is closed until TEAM ROCKET is
-- out of the RADIO TOWER.
local HIS_ROW = 14

-- He comes to the player's row and makes them walk back one cell.
local function seller(y)
  local isBelow = y > HIS_ROW
  return {
    { "walk", "seller", "look left", "!", "wait" },
    { "walk", "seller", isBelow and "down" or "wait", "look left" },
    { "together", "player", "seller", "left" },
    { "walk", "player", "look right" },
    { "say", "Whoa there! ROUTE 44 is closed, but\nyou've come to the right place!\\p"
      .. "RAGECANDYBAR! Everybody who comes to\nMAHOGANY tastes one!\\p"
      .. "…Only that I've sold them all.\nCome back another day!" },
    { "walk", "seller", "right", isBelow and "up" or "wait", "look left" },
  }
end

local function road(y)
  return { cells = { { 18, y } }, var = "ROAD_CLOSED", is = 0,
    steps = { { "ifIs", "RADIO", 5, yes = { { "var", "ROAD_CLOSED", 1 } }, no = seller(y) } } }
end

return {
  id = "JO_MAHOGANY_TOWN",
  mapType = 2, -- a city
  song = "MUS_RG_LAVENDER",
  border = "^",
  grid = [[
    ^^^^^^^^tttttttt^^^^^^
    ^^^^^^^^tttttttt^^^^^^
    ^^^^^^^^,,,,,,tt^^^^^^
    ^^^^^^^^,,,,,,tt^^^^^^
    ^^^^^^^^,,,,,,tt^^^^^^
    ^^^^^^^^,,,,,,tt^^^^^^
    ^^^^^^^^,,,,,,tt^^^^^^
    ^^^^^^^^,,,,,btt^^^^^^
    ^^^^^^^^....,,bbtttttt
    ^^^^^^^^....,,bbtttttt
    ,,ff<,....,,,,,,,,,,,,
    fi,,Lvv.vv,,,,,,,,,,,,
    ........,,,,,,,,,,,,,,
    ........,i,,,,,,,,,,,,
    ^^,,,,................
    ^^ff,,................
    ^^f,,,,,,,..,,,,,,^^^^
    ^^,,,,,,,,..f,,,,,^^^^
    ^^,,,,,,,,..,,,,,,^^^^
    ^^v,,,,,,,v.v,,,,,^^^^
    ^^,,,,,,,,..,,,,,,^^^^
    ^^,,,,,,,,..,,,,,,^^^^
    ^^................^^^^
    ^^................^^^^
    ^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^
  ]],
  -- The trees behind the gate go on to the north, up to ROUTE 43.
  past = { { "t", 8, -12, 8, 12 } },
  connections = {
    { map = "JO_ROUTE_42", dir = "west", offset = 2 },
    { map = "JO_ROUTE_44", dir = "east", offset = 6 },
  },
  things = {
    { "gate", 7, 7 }, { "gateLight", 8, 8 }, { "souvenirs", 10, 13 }, { "ninjaHome", 16, 13 }, { "gym", 3, 21 },
    { "gymSign", 10, 21 }, { "center", 13, 21 },
  },
  doors = {
    { 11, 13, "door", to = "JO_MAHOGANY_SHOP", at = 1 },
    { 17, 13, "door", to = "JO_MAHOGANY_NINJA_HOUSE", at = 1 },
    { 15, 21, "door", to = "JO_MAHOGANY_CENTER", at = 1 },
    { 6, 21, "door", to = "JO_MAHOGANY_GYM", at = 1 },
    { 9, 7, "opening", to = "JO_MAHOGANY_GATE", at = 1 },
    { 10, 7, "opening", to = "JO_MAHOGANY_GATE", at = 1, aside = true },
  },
  people = {
    { "OBJ_EVENT_GFX_FAT_MAN", 19, 14, "left", name = "seller", talk = {
      { "ifIs", "RADIO", 5, yes = {
        { "say", "ROUTE 44? Go ahead, it's open again.\\p"
          .. "With RAGECANDYBAR in your bag you'd\nget through the ICE PATH better…\\p"
          .. "But I've sold them all. Again!" },
      }, no = {
        { "say", "RAGECANDYBAR, hot from the pan!\nTomorrow, that is. Today I'm out." },
      } },
    } },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 6, 22, "down", name = "guard", hidden = "GYM_GUARD_GONE", talk = {
      { "ifIs", "ROCKETS", 0, yes = {
        { "say", "Did you come to see the GYARADOS go\nwild at the LAKE?\\p"
          .. "PRYCE is worried, too. The GYM is\nclosed until that's over." },
      }, no = {
        { "say", "The GYM? Closed, until the LAKE OF\nRAGE is quiet again." },
      } },
    } },
    { "OBJ_EVENT_GFX_FISHER", 5, 15, "right", name = "angler", restless = true, talk = {
      { "ifSet", "HIDEOUT_GONE", yes = {
        { "say", "The MAGIKARP are back at the LAKE OF\nRAGE! That's good news for us!" },
      }, no = {
        { "say", "Since you've come all this way, go up\nnorth and see the LAKE OF RAGE." },
      } },
    } },
    { "OBJ_EVENT_GFX_LASS", 12, 14, "up", name = "lass", talk = {
      { "say", "Granny's shop has things that nobody\nelse sells. Take a look!" },
    } },
  },
  signs = {
    { 1, 11, "MAHOGANY TOWN\nWhere the NINJA hide in plain sight" },
    { 9, 13, "Did you come to MAHOGANY and leave\nwithout a RAGECANDYBAR? Oh, no!" },
    { 10, 21, "MAHOGANY TOWN POKéMON GYM\nLEADER: PRYCE\\pHe teaches how hard winter is" },
  },
  scenes = { road(HIS_ROW), road(HIS_ROW + 1) },
}
