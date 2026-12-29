-- The MOOMOO FARM inside: the barn, where a MILTANK is ill until it has had
-- seven BERRIES, and the house of its owners, who sell its milk again then.
local ROAD, INSIDE = "JO_ROUTE_39", 8
local ENOUGH = 7
-- Those that grow in Johto, the plain ones first.
local BERRIES = { "ORAN", "CHERI", "CHESTO", "PECHA", "RAWST", "ASPEAR", "PERSIM", "LEPPA", "SITRUS" }

-- How it is after each one.
local function better()
  return {
    { "more", "MILTANK" },
    { "ifIs", "MILTANK", 3, yes = { { "say", "MILTANK looks a little better." } } },
    { "ifIs", "MILTANK", 5, yes = { { "say", "MILTANK looks much better!" } } },
    { "ifIs", "MILTANK", ENOUGH, yes = {
      { "cry", "MILTANK" },
      { "got", "MILTANK is well again!", "MUS_RG_HEAL" },
    } },
  }
end

local function gives(berry)
  local out = { { "take", "ITEM_" .. berry .. "_BERRY" },
    { "say", "{PLAYER} gave MILTANK a\n" .. berry .. " BERRY." } }
  for _, step in ipairs(better()) do out[#out + 1] = step end
  return out
end

-- The first of them that is in the bag.
local function feed(from)
  local berry = BERRIES[from]
  if not berry then return { { "say", "There isn't a single BERRY in the\nBAG…" } } end
  return { { "ifItem", "ITEM_" .. berry .. "_BERRY", yes = gives(berry), no = feed(from + 1) } }
end

local SICK = {
  { "ifIs", "MILTANK", ENOUGH, yes = {
    { "cry", "MILTANK" },
    { "say", "MILTANK: Mooo!" },
  }, no = {
    { "cry", "MILTANK", "weak" },
    { "say", "MILTANK: …Moo…\\pIt hardly has a voice." },
    { "ask", "Give MILTANK a BERRY?", yes = feed(1), no = {
      { "say", "MILTANK looks at you sadly." },
    } },
  } },
}

local FARMER = {
  { "ifIs", "MILTANK", ENOUGH, yes = {
    { "say", "Our MOOMOO MILK is the pride of this\nhouse. It gives a POKéMON its HP back." },
    { "shop", "farm" },
  }, no = {
    { "say", "My best MILTANK won't give any milk.\\pEverybody asks for it, you know, and\n"
      .. "I've none to sell.\\p"
      .. "If somebody fed it a good lot of\nBERRIES, I bet it would be fine." },
  } },
}

local WIFE = {
  { "ifSet", "FACADE_GIVEN", yes = {
    { "say", "It's called FACADE. The worse your\nPOKéMON is, the harder it hits.\\p"
      .. "Burnt, poisoned or numb, it won't\ngive in. Like our MILTANK!" },
  }, no = { { "ifIs", "MILTANK", ENOUGH, yes = {
    { "say", "You made our MILTANK well again!\nTake this, for your trouble." },
    { "item", "ITEM_TM42" },
    { "set", "FACADE_GIVEN" },
    { "say", "That's FACADE. Think well about who\nyou teach it to." },
  }, no = {
    { "say", "They buy our milk even in KANTO. If\nMILTANK gives none, what will we do?" },
  } } } },
}

return {
  {
    id = "JO_MOOMOO_BARN",
    mapType = INSIDE,
    song = "MUS_RG_ROUTE24",
    room = { walls = "oldClay", width = 12, height = 9 },
    things = {
      { "straw", 0, 1 }, { "straw", 8, 1 }, { "trough", 5, 2 }, { "doorstep", 5, 8 },
    },
    doors = { { 6, 8, "down", to = ROAD, at = 1 } },
    people = {
      { "miltank", 6, 4, "down", name = "miltank", talk = SICK },
      { "OBJ_EVENT_GFX_LITTLE_GIRL", 4, 4, "right", name = "girl", talk = {
        { "ifIs", "MILTANK", ENOUGH, yes = { { "say", "MOOMOO is well! Thank you, thank you!" } }, no = {
          { "say", "We're giving MOOMOO her food." },
        } },
      } },
      { "OBJ_EVENT_GFX_LITTLE_BOY", 8, 4, "left", name = "boy", talk = {
        { "say", "She likes BERRIES better than\nanything." },
      } },
    },
    signs = {},
  },
  {
    id = "JO_MOOMOO_FARMHOUSE",
    mapType = INSIDE,
    song = "MUS_RG_ROUTE24",
    room = { walls = "oldClay", width = 11, height = 8, mats = { 5, 3, 6, 3 } },
    things = {
      { "oldSink", 0, 0 }, { "oldIcebox", 2, 0 }, { "paperWindow", 4, 0 }, { "clayStove", 7, 0 },
      { "oldBooks", 9, 0 }, { "mealTable", 6, 3 }, { "smallPine", 0, 6 }, { "entrance", 4, 7 },
    },
    doors = { { 5, 7, "down", to = ROAD, at = 2 } },
    people = {
      { "OBJ_EVENT_GFX_OLD_MAN_1", 4, 3, "down", name = "farmer", talk = FARMER },
      { "OBJ_EVENT_GFX_OLD_WOMAN", 9, 5, "left", name = "wife", talk = WIFE },
    },
    signs = { { 9, 1, "“A happy MILTANK, a full bucket”,\nand forty years of accounts." } },
  },
}
