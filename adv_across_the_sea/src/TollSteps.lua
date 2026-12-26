-- The gate of Route 43 while TEAM ROCKET is in it: 1000 for each way, or
-- whatever the player has.  Once the hideout is empty, the officer is back.
local TollSteps = {}

local PRICE, MIDDLE = 1000, 5 -- the row where they stop the player
local ENDS = { { "say", "Thank you very much! Come again!\nHeh heh heh!" }, { "walk", "taker", "look down" } }

local function pay(steps)
  local out = {}
  for _, step in ipairs(steps) do out[#out + 1] = step end
  for _, step in ipairs(ENDS) do out[#out + 1] = step end
  return out
end

local ASK = {
  { "walk", "taker", "look left", "!", "wait" },
  { "say", "Stop right there, kid!\\pTo go through here you pay ¥1000." },
  { "ifMoney", PRICE, yes = pay({ { "pay", PRICE } }), no = pay({
    { "say", "What, you haven't got that much?\\pThen give us all you have." },
    { "pay" },
  }) },
}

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
  return { { cells = { { 3, MIDDLE }, { 4, MIDDLE }, { 5, MIDDLE } }, var = "TOLL", is = 0, steps = ASK } }
end

return TollSteps
