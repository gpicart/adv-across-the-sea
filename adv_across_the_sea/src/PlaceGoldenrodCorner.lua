-- The GAME CORNER of Goldenrod City, on Crystal's plan: coins, the machines
-- to play them at, and what is given for them (src/CornerPrizes.lua).
local folder = (...):gsub("[^.]+$", "")
local CornerPrizes = require(folder .. "CornerPrizes")
local CornerFlip = require(folder .. "CornerFlip")
local INSIDE = 8

local FIRST_SEAT, SEATS = 6, 6
-- The machines, by their column; how lucky each one is, from the top.  Those
-- at the wall have VOLTORB FLIP.
local SIDES = { { 6, "right", "120314" }, { 7, "left", "203120" }, { 12, "right", "012203" },
  { 13, "left", "310212" }, { 18, "right" } }

local function machine(luck)
  if not luck then return CornerFlip.STEPS end
  return { { "ifItem", "ITEM_COIN_CASE", yes = {
    { "ifCoins", 1, yes = { { "slots", luck } },
      no = { { "say", "You have no coins left to play with." } } },
  }, no = { { "say", "A slot machine! But without a COIN\nCASE you can't play." } } } }
end

local function signs()
  local out = { { 11, 2, "Somebody left a drink here.\nIt smells sweet." },
    { 12, 2, "Somebody left a drink here.\nIt smells sweet." } }
  for _, side in ipairs(SIDES) do
    for seat = 1, SEATS do
      local luck = side[3] and tonumber(side[3]:sub(seat, seat))
      out[#out + 1] = { side[1], FIRST_SEAT + seat - 1, machine(luck), facing = side[2] }
    end
  end
  return out
end

local WELCOME = "Welcome! We change your coins for\nfabulous prizes!\\pWhich one would you like?"

return {
  id = "JO_GOLDENROD_GAME_CORNER",
  mapType = INSIDE,
  song = "MUS_RG_GAME_CORNER",
  room = { walls = "casino", width = 20, height = 14 },
  things = { { "coinDesk", 0, 0 }, { "prizeDesk", 14, 0 }, { "prizeShelves", 16, 0 },
    { "casinoSeatLeft", 10, 2 }, { "drinksTable", 11, 1 }, { "casinoSeatRight", 13, 2 },
    { "machineRow", 5, 5 }, { "machineRow", 11, 5 }, { "machinesAtWall", 17, 5 },
    { "casinoPlant", 0, 5 }, { "casinoPlant", 0, 7 }, { "casinoPlant", 0, 9 }, { "casinoMat", 1, 13 } },
  doors = { { 2, 13, "down", to = "JO_GOLDENROD_CITY", at = 10 } },
  people = {
    { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 3, 2, "down", name = "coins",
      talk = CornerPrizes.steps("coinOffers", "Welcome to the GAME CORNER!\nDo you want some coins?") },
    { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 15, 2, "down", name = "machines",
      talk = CornerPrizes.steps("machinePrizes", WELCOME) },
    { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 18, 2, "down", name = "mons",
      talk = CornerPrizes.steps("monPrizes", WELCOME) },
    { "OBJ_EVENT_GFX_BALDING_MAN", 17, 11, "right", talk = {
      { "say", "I always play at this one. It pays\nmore than the others, I think." },
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 8, 7, "left", talk = {
      { "say", "I just love these new machines!\nThey're harder than CELADON's." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 11, 10, "right", talk = {
      { "say", "Life is a gamble. I'm going to play\nuntil I drop!" },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 17, 6, "right", talk = {
      { "say", "I'm not leaving until I win!" },
    } },
    { "OBJ_EVENT_GFX_ROCKER", 14, 8, "left", talk = {
      { "say", "Wahahah! The coins keep rolling in!" },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 10, 4, "down", talk = {
      { "say", "I taught BLIZZARD to my POKéMON.\\pIt took me months to get the coins.\nIt was worth it!" },
    } },
    { "OBJ_EVENT_GFX_FISHER", 3, 10, "down", restless = true, talk = {
      { "say", "I lost everything in one afternoon.\\p"
        .. "I was so angry that I threw my COIN\nCASE away, down in the UNDERGROUND!" },
    } },
  },
  signs = signs(),
}
