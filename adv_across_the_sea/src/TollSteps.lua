-- The gate of Route 43 while TEAM ROCKET is in it: 1000 for each way, or
-- whatever the player has.  Once the hideout is empty, the officer is back.
local WayLists = require((...):gsub("[^.]+$", "") .. "WayLists")

local TollSteps = {}

local PRICE, MIDDLE = 1000, 5 -- the row where they stop the player
local HIS_X = 5 -- his column, in the row above
local THANKS = { "say", "Thank you very much! Come again!\nHeh heh heh!" }

local function pay(steps)
  local out = {}
  for _, step in ipairs(steps) do out[#out + 1] = step end
  out[#out + 1] = THANKS
  return out
end

-- He puts himself in front of whoever comes by a column, and goes back.  The
-- ROCKETS' song sounds until he is in his place again.
local function ask(x)
  local cells = HIS_X - x
  return {
    { "song", "MUS_RG_ENCOUNTER_ROCKET" },
    { "walk", "watcher", "look right", "!" },
    WayLists.step({ "walk", "taker", "look down", "!", "wait" }, WayLists.times(cells, "left"), "look down"),
    { "walk", "player", "look up" },
    { "say", "Stop right there, kid!\\pTo go through here you pay ¥1000." },
    { "ifMoney", PRICE, yes = pay({ { "pay", PRICE } }), no = pay({
      { "say", "What, you haven't got that much?\\pThen give us all you have." },
      { "pay" },
    }) },
    WayLists.step({ "walk", "taker" }, WayLists.times(cells, "right"), "look down"),
    { "song" },
  }
end

local OFFICER = {
  { "ifSet", "SLUDGE_BOMB_GIVEN", yes = {
    { "say", "With this gate you don't have to walk\nthrough the grass." },
  }, no = {
    { "say", "Some thugs in black threw me out of\nmy post, and they left this here.\\p"
      .. "It gives me the creeps. Would you\ntake it away?" },
    { "item", "ITEM_TM36" },
    { "set", "SLUDGE_BOMB_GIVEN" },
    { "say", "It says SLUDGE BOMB on it. Yuck." },
  } },
}

function TollSteps.people()
  return {
    { "OBJ_EVENT_GFX_POLICEMAN", 1, 5, "right", name = "officer", hidden = "TOLL_OFFICER_AWAY", talk = OFFICER },
    { "OBJ_EVENT_GFX_ROCKET_M", 5, 4, "down", name = "taker", hidden = "HIDEOUT_GONE", talk = {
      { "say", "Heh heh heh! What a business.\\p"
        .. "Everybody wants to see what's going\non at the LAKE OF RAGE." },
    } },
    { "OBJ_EVENT_GFX_ROCKET_M", 1, 5, "right", name = "watcher", hidden = "HIDEOUT_GONE", talk = {
      { "say", "The officer? He's… on holiday.\nHeh heh!" },
    } },
  }
end

function TollSteps.scenes()
  local scenes = {}
  for x = 3, HIS_X do scenes[#scenes + 1] = { cells = { { x, MIDDLE } }, var = "TOLL", is = 0, steps = ask(x) } end
  return scenes
end

return TollSteps
