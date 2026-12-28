-- The DEPT. STORE of Goldenrod City: inside it is the one of the region across
-- the sea, with other people and other things for sale.
local folder = (...):gsub("[^.]+$", "")
local JohtoTrades = require(folder .. "JohtoTrades")
local StoreLift = require(folder .. "StoreLift")
local TOWN, INSIDE = "JO_GOLDENROD_CITY", 8
local LIFT = "JO_GOLDENROD_STORE_LIFT"
local ROOF = "FR_CELADON_CITY_DEPARTMENT_STORE_ROOF"
local CLERK = "OBJ_EVENT_GFX_CLERK"

local function id(floor) return "JO_GOLDENROD_STORE_" .. floor end

-- The last of its `doors` is the lift's; `board`: what the one between the
-- stairs says, and where.  `copies`: src/CopiedCells.lua.
local function floor(name, doors, people, board, copies)
  doors[#doors + 1] = { 6, 1, "door", to = LIFT, at = 1, aside = true }
  return { id = id(name), mapType = INSIDE, song = "MUS_RG_CELADON", doors = doors, people = people, copies = copies,
    like = "FR_CELADON_CITY_DEPARTMENT_STORE_" .. name,
    signs = { { board[1], 1, board[2] } } }
end

local GIFT = {
  { "ifSet", "STORE_GIFT_GIVEN", yes = {
    { "say", "Give your POKéMON something to hold,\nand you'll battle in new ways." },
  }, no = {
    { "say", "Soon we'll sell things for POKéMON to\nhold. Here, one to try!" },
    { "item", "ITEM_QUICK_CLAW" },
    { "set", "STORE_GIFT_GIVEN" },
  } },
}

return {
  floor("1F", {
    { 2, 14, "down", to = TOWN, at = 8 },
    { 10, 14, "down", to = TOWN, at = 9 },
    { 4, 2, "stairsLeft", to = id("2F"), at = 1 },
  }, {
    { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 6, 10, "down", talk = {
      { "say", "Welcome to the DEPT. STORE of\nGOLDENROD CITY!" },
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 11, 12, "left", talk = {
      { "say", "They have nearly everything. What you\ncan't find here is at the GAME CORNER." },
    } },
    { "OBJ_EVENT_GFX_WOMAN_2", 2, 6, "right", restless = true, talk = {
      { "say", "I was here yesterday. And the day\nbefore. And tomorrow, too!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 3, 6, "left", talk = {
      { "say", "Mum always finds it cheaper.\nAlways. It takes all day." },
    } },
  }, { 8, "1F RECEPTION\n2F FOR TRAINERS\\l3F FOR BATTLES\\l4F STONES, VITAMINS\\l5F MACHINES\\lROOF TO REST" }),
  floor("2F", {
    { 3, 2, "stairsLeft", to = id("1F"), at = 3 },
    { 9, 2, "stairsUp", to = id("3F"), at = 1 },
  }, {
    { CLERK, 1, 8, "right", name = "heals", talk = { { "shop", "storeHeals" } } },
    { CLERK, 1, 6, "right", name = "balls", talk = { { "shop", "storeBalls" } } },
    { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 6, 6, "down", name = "gift", talk = GIFT },
    { "OBJ_EVENT_GFX_YOUNGSTER", 9, 10, "down", restless = true, talk = {
      { "say", "I won my ABRA at the GAME CORNER, and\nnow it's my best friend!" },
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 4, 14, "up", talk = {
      { "say", "A shop like this one! Now I believe\nthat GOLDENROD is a big city." },
    } },
  }, { 4, "2F  FOR TRAINERS\nWhat you need on the road" }),
  floor("3F", {
    { 9, 2, "stairsUp", to = id("2F"), at = 2 },
    { 3, 2, "stairsLeft", to = id("4F"), at = 1 },
  }, {
    { CLERK, 10, 9, "up", talk = { { "shop", "storeBattle" } } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 4, 9, "up", talk = {
      { "say", "I can't wait, I can't wait!\\pWith X SPEED my POKéMON goes first.\nI can't wait!" },
    } },
    { "OBJ_EVENT_GFX_ROCKER", 5, 13, "right", restless = true, talk = {
      { "say", "Do you use X SPECIAL in battle?\nTry it, and hold on to something!" },
    } },
  }, { 8, "3F  FOR BATTLES\nFor those who want to win" }),
  floor("4F", {
    { 3, 2, "stairsLeft", to = id("3F"), at = 2 },
    { 9, 2, "stairsUp", to = id("5F"), at = 1 },
  }, {
    { CLERK, 3, 13, "up", talk = { { "shop", "storeVitamins" } } },
    { CLERK, 5, 13, "up", name = "stones", talk = { { "shop", "storeStones" } } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 6, 6, "right", restless = true, talk = {
      { "say", "PROTEIN is for ATTACK, and IRON for\nDEFENSE. I give mine both.\\p"
        .. "And with a stone from the other clerk,\nsome POKéMON evolve on the spot!" },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 10, 11, "down", restless = true, talk = {
      { "say", "There are POKéMON that evolve only if\nyou trade them.\\p"
        .. "I know four: MACHOKE, KADABRA,\nHAUNTER and… GRAVELER!" },
    } },
  }, { 4, "4F  STONES AND VITAMINS\nFor POKéMON that grow" },
    { { 3, 11, 5, 11 }, { 3, 12, 5, 12 } }),
  floor("5F", {
    { 9, 2, "stairsUp", to = id("4F"), at = 2 },
    { 3, 2, "stairsLeft", to = id("ROOF"), at = 1 },
  }, {
    { CLERK, 1, 7, "right", talk = { { "shop", "storeMachines" } } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 9, 10, "down", restless = true, talk = {
      { "say", "There's a TM made for your POKéMON.\nYou only have to find out which!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 6, 8, "down", talk = {
      { "say", "On Sundays a lady comes and looks at\neverybody's POKéMON." },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 4, 6, "down", restless = true, talk = {
      { "say", "A POKéMON from a trade keeps its name.\\p"
        .. "That's how its first TRAINER loved it.\nIt wouldn't be right to change it." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 11, 6, "left", name = "mike", talk = JohtoTrades.steps("MUSCLE", {
      offer = "MIKE: I collect POKéMON. Do you have\nan ABRA?\\pDo you want to trade it for my\nMACHOP?",
      no = "MIKE: You don't want to trade? Aww…",
      wrong = "MIKE: Huh? That's not an ABRA.\nWhat a letdown…",
      done = "MIKE: Yay! I got myself an ABRA!\nThanks!",
      after = "MIKE: Hi, how's my old MUSCLE?",
    }) },
  }, { 8, "5F  MACHINES\nMake your POKéMON your own" }),
  {
    id = id("ROOF"),
    mapType = INSIDE,
    like = ROOF,
    doors = { { 15, 6, "right", to = id("5F"), at = 2 } },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_1", 6, 4, "down", restless = true, talk = {
        { "say", "Phew! When I'm tired of shopping, I\ncome up here for some air." },
      } },
      { "OBJ_EVENT_GFX_FISHER", 9, 7, "up", talk = {
        { "say", "From here you can see the road. Two\nTRAINERS are battling!\\p"
          .. "Look at all those leaves in the air.\nNow I want to battle, too!" },
      } },
      { "OBJ_EVENT_GFX_BUG_CATCHER", 12, 6, "up", talk = {
        { "say", "POKéMON like what's in these machines\nas much as we do. Try it!" },
      } },
    },
    signs = {
      { 14, 3, "ROOF  TO REST\nPlease don't feed the PIDGEY." },
      { 10, 3, same = { ROOF, 2 } }, { 11, 3, same = { ROOF, 3 } }, { 12, 3, same = { ROOF, 4 } },
    },
  },
  {
    id = LIFT,
    mapType = INSIDE,
    like = "FR_CELADON_CITY_DEPARTMENT_STORE_ELEVATOR",
    doors = { { 2, 5, "down", to = id("1F"), at = 4, lift = true },
      { 2, 6, "down", to = id("1F"), at = 4, lift = true } },
    signs = { { 0, 2, StoreLift.steps() } },
  },
}
