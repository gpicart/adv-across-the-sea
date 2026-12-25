-- The mapmaker's later meetings: one halfway through each region and one
-- before its LEAGUE.  They wait for the BADGES of their own region, so that
-- the two can be played in any order.  A row is as those of Mapmaker.lua, with
--
--   badges      how many of the region's it takes
--   part        1 halfway, 2 before the LEAGUE: how much of his party comes
--   own         what the save keeps: `var` is 1 while he waits and 2 when he
--               is done, `hidden` the flag that takes him off the map
local HALF_KANTO = {
  hello = "{NAME}: {PLAYER}! Watch your step!\nI'm counting the planks.\\p"
    .. "A good map has every one of them.\nTwo hundred and six, so far!\\p"
    .. "My POKéMON have grown, too.\nWait till you see their weather!\\p"
    .. "Come on, let me measure you again!",
  defeat = "Oh, no! I lost count\nof the planks!",
  victory = "Two hundred and seven!\nI didn't lose count!",
  won = "{NAME}: You grow faster than I can\ndraw, {PLAYER}!",
  lost = "{NAME}: The sea has its bad days, too.\nTry again on a good one!",
}
local HALF_HOENN = {
  hello = "{NAME}: {PLAYER}! Did you see the\nWEATHER INSTITUTE?\\p"
    .. "They study the rain, the sun and\nthe sand, day and night.\\p"
    .. "I just ask my POKéMON!\\p"
    .. "They've grown a lot, by the way.\nDo you want to see?",
  defeat = "That wasn't in\nthe forecast!",
  victory = "Just like the\nforecast said!",
  won = "{NAME}: I should draw a storm next\nto your name, {PLAYER}!",
  lost = "{NAME}: Even the longest rain stops.\nChin up, {PLAYER}!",
}
local READY = {
  defeat = "You're ready.\nI'm sure of it now!",
  victory = "And I'm not even\nin the LEAGUE!",
  won = "{NAME}: Go on, {PLAYER}! I'll draw the\nLEAGUE when you've won it.",
  lost = "{NAME}: That was close! Rest a little\nand go on. You can win it!",
}
local LAST_WORDS = "When you're the CHAMPION of both\nregions, look for me by the boat.\\p"
  .. "There's a spot on the map that I\ncan't draw on my own…"

local function ready(hello)
  local out = { hello = hello }
  for name, text in pairs(READY) do out[name] = text end
  return out
end

return {
  {
    id = "route12", region = "kanto", map = "FR_ROUTE_12", badges = 4, part = 1, level = 32,
    own = { var = 0x2FF22, hidden = 0x2F24 },
    at = { x = 11, y = 9, facing = "up" },
    spots = {
      { x = 11, y = 6, walk = { "up", "up" }, turn = "down" },
      { x = 12, y = 6, walk = { "right", "up", "up" }, turn = "down" },
    },
    leaves = { "down", "down", "down", "right", "right", "down", "down", "down", "down" },
    texts = HALF_KANTO,
    bye = "KANTO is half done already.\\p"
      .. "Its LEAGUE is far to the west.\nI bet I get there first!",
  },
  {
    id = "route119", region = "hoenn", map = "EM_ROUTE119", badges = 5, part = 1, level = 32,
    own = { var = 0x2FF23, hidden = 0x2F25 },
    at = { x = 27, y = 23, facing = "down" },
    spots = {
      { x = 27, y = 27, walk = { "down", "down", "down" }, turn = "up" },
      { x = 28, y = 27, walk = { "down", "down", "down", "down" }, turn = "left" },
    },
    leaves = { "up", "up", "up", "up", "right", "right", "right", "right", "right", "right", "right", "right" },
    texts = HALF_HOENN,
    bye = "HOENN is half done already.\\p"
      .. "Its LEAGUE is far to the east.\nI bet I get there first!",
  },
  {
    id = "route23", region = "kanto", map = "FR_ROUTE_23", badges = 8, part = 2, level = 48,
    own = { var = 0x2FF24, hidden = 0x2F26 },
    at = { x = 13, y = 53, facing = "down" },
    spots = {
      { x = 12, y = 59, walk = { "left", "down", "down", "down", "down", "down" }, turn = "up" },
      { x = 13, y = 59, walk = { "down", "down", "down", "down", "down" }, turn = "up" },
      { x = 14, y = 59, walk = { "right", "down", "down", "down", "down", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "up", "up", "up", "up" },
    texts = ready("{NAME}: {PLAYER}! Eight BADGES!\nI knew it!\\p"
      .. "KANTO is almost done. What's left\nis VICTORY ROAD, and the LEAGUE.\\p"
      .. "Only the best get to see them.\nLet me make sure that it's you!"),
    bye = LAST_WORDS,
  },
  {
    id = "evergrande", region = "hoenn", map = "EM_EVER_GRANDE_CITY", badges = 8, part = 2, level = 48,
    own = { var = 0x2FF25, hidden = 0x2F27 },
    at = { x = 20, y = 44, facing = "left" },
    spots = { { x = 18, y = 42, walk = { "left", "left", "up" }, turn = "down" } },
    leaves = { "down", "down", "left", "left", "left", "left", "down", "down", "down", "down" },
    texts = ready("{NAME}: {PLAYER}, wait! Eight BADGES!\nI knew it!\\p"
      .. "HOENN is almost done. What's left\nis VICTORY ROAD, and the LEAGUE.\\p"
      .. "Only the best get to see them.\nLet me make sure that it's you!"),
    bye = LAST_WORDS,
  },
}
