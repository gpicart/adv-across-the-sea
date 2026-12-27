-- The GYM of Ecruteak: a floor that is not seen (src/GhostFloor.lua), those
-- who talk with ghosts, and MORTY.
local folder = (...):gsub("[^.]+$", "")
local DeepFall = require(folder .. "DeepFall")
local GhostFloor = require(folder .. "GhostFloor")
local HoleFloor = require(folder .. "HoleFloor")
local ID = "JO_ECRUTEAK_GYM"

-- What stands on the two floors.
local function things()
  local out = { { "ghostFloor", 0, 0 }, { "gymMat", 12, 19 }, { "ghostLantern", 11, 2 }, { "ghostLantern", 14, 2 },
    { "ghostLantern", 11, 16 }, { "ghostLantern", 14, 16 } }
  for _, cell in ipairs(GhostFloor.CANDLES) do out[#out + 1] = { "candle", cell[1], cell[2] } end
  return out
end

local GIVES = {
  { "say", "MORTY: Take this one, too. It has the\ndark inside." },
  { "item", "ITEM_TM30" },
  { "set", "MORTY_TM" },
  { "say", "MORTY: It's SHADOW BALL. It hurts, and\nsometimes it leaves them without\\lSP. DEF." },
}

local WON = {
  { "say", "MORTY: I'm not good enough yet…\\pVery well. This BADGE is yours." },
  { "got", "{PLAYER} received the\nFOGBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "FOG_BADGE" },
  { "say", "MORTY: With it your POKéMON can use\nSURF whenever you want." },
}
for _, step in ipairs(GIVES) do WON[#WON + 1] = step end

return {
  id = ID,
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { open = HoleFloor.COLOR, width = 26, height = 21 },
  things = things(),
  doors = {
    { 12, 19, "down", to = "JO_ECRUTEAK_CITY", at = 3 },
    { 13, 19, "down", to = "JO_ECRUTEAK_CITY", at = 3, aside = true },
  },
  people = {
    { "morty", 13, 3, "down", hidden = "MORTY_OFF_GYM", trainer = "morty", won = WON, talk = {
      { "ifSet", "MORTY_TM", yes = {
        { "say", "MORTY: So you've seen more of the\nworld than I have. I envy you.\\p"
          .. "One day the one with the colors of\nthe rainbow will come down here, too." },
      }, no = GIVES },
    } },
    { "OBJ_EVENT_GFX_CHANNELER", 15, 7, "left", name = "martha", trainer = "martha", sight = 1, talk = {
      { "say", "Whoever wants to win the most, wins.\nI must have looked away." },
    } },
    { "sage", 11, 15, "right", name = "ping", trainer = "ping", sight = 1, talk = {
      { "say", "We only have GHOST POKéMON here.\nNORMAL-type moves don't touch them." },
    } },
    { "OBJ_EVENT_GFX_CHANNELER", 15, 11, "left", name = "grace", trainer = "grace", sight = 1, talk = {
      { "say", "The floor? The way is right in front\nof your eyes. Look at the sparks!" },
    } },
    { "sage", 10, 9, "right", name = "jeffrey", trainer = "jeffrey", sight = 1, talk = {
      { "say", "I've won and I've lost, spring after\nspring. My POKéMON never left me." },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 15, 17, "down", name = "guide", talk = {
      { "ifSet", "FOG_BADGE", yes = {
        { "say", "You did it! I was trembling in the\ncorner the whole time." },
      }, no = {
        { "say", "Everybody here has a secret, and a\nGHOST. NORMAL moves do nothing!\\p"
          .. "And watch the floor. If you fall,\nyou start over. Look for the sparks." },
      } },
    } },
    { "OBJ_EVENT_GFX_OLD_WOMAN", 12, 16, "down", name = "granny", hidden = "BEASTS_GONE", talk = {
      { "say", "MORTY isn't here. He's gone to the\nBURNED TOWER with a friend.\\p"
        .. "You'll have to come back later.\nHo ho ho ho." },
    } },
  },
  signs = {
    { 11, 17, "ECRUTEAK CITY POKéMON GYM\nLEADER: MORTY" },
    { 14, 17, "ECRUTEAK CITY POKéMON GYM\nLEADER: MORTY" },
  },
  scenes = { DeepFall.scene(GhostFloor.FLOOR, ID, 12, 17) },
}
