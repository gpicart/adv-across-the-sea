-- How the mapmaker's story ends: the CHAMPION of both regions finds him by the
-- boat, on either pier, and sails with him to the middle of the sea, the only
-- spot that his map lacks.  Afterwards he waits there for a rematch.
--
--   done    what `state` is once his map is finished: 2, and 3 with Johto on it
--   news    what the PHONE says while he waits (src/PhoneWords.lua)
--   own     `state` as above, `scene` 1 on the deck,
--           `from` the pier they left (its place in `piers`), `tired` 1 after
--           a battle until the map is left; the flags `hidden` and `gave`
--   piers   where he stands beside the captain, and the battle with the party
--           of that region
--   deck    of a ship that is in no harbour (src/SeaDeck.lua)
--   babies  what his star was once, by his party's type: the prize, with the map
local PART, LEVEL = 3, 68

local FIGHT = {
  defeat = "The strongest of\nboth shores…",
  victory = "The middle of the sea\nis mine!",
}

return {
  done = 2, news = "pier",
  own = { state = 0x2FF26, scene = 0x2FF27, from = 0x2FF28, tired = 0x2FF29, hidden = 0x2F28, gave = 0x2F29 },
  person = 113,
  piers = {
    { id = "pierkanto", region = "kanto", map = "FR_VERMILION_CITY", at = { x = 37, y = 29, facing = "left" },
      part = PART, level = LEVEL, texts = FIGHT },
    { id = "pierhoenn", region = "hoenn", map = "EM_SLATEPORT_CITY", at = { x = 36, y = 41, facing = "left" },
      part = PART, level = LEVEL, texts = FIGHT },
  },
  deck = {
    lands = { x = 8, y = 9, facing = "left" }, at = { x = 6, y = 9, facing = "left" }, comes = { "right" },
    sailors = { { x = 12, y = 6, facing = "down" }, { x = 13, y = 12, facing = "down" } },
  },
  babies = { water = "SPECIES_HORSEA", fire = "SPECIES_HOUNDOUR", grass = "SPECIES_LARVITAR" },
  pierTexts = {
    ask = "{NAME}: {PLAYER}! The CHAMPION of\nKANTO and HOENN!\\p"
      .. "Look, my map is finished, except\nfor one spot: the middle of the sea.\\p"
      .. "I've kept it for the two of us.\nShall we go there together?",
    stay = "{NAME}: The sea isn't going anywhere.\nI'll be right here.",
    aboard = "{NAME}: Captain! To the middle of\nthe sea!",
    again = "{NAME}: {PLAYER}! Has our map led you\nto any legends yet?\\p"
      .. "How about a rematch?",
    tired = "{NAME}: What a battle! My POKéMON\nneed a rest.\\pCome back later, and we'll have\nanother one!",
    later = "{NAME}: See you around, {PLAYER}!\nSend me a line from the road.",
    owed = "{NAME}: {PLAYER}! I still have\nsomething of yours.",
    fightWon = "{NAME}: You're still off the scale!",
    fightLost = "{NAME}: Ha! I'm going to frame\nthis day, {PLAYER}!",
  },
  mapTexts = {
    map = "Here, the map is for you.\nI know every line of it by heart.\\p"
      .. "I've marked where the legendary\nPOKéMON of both shores live.",
    mapFull = "Your BAG is full! I'll keep the map\nfor you, by the boat.",
  },
  deckTexts = {
    here = "{NAME}: Here it is, {PLAYER}!\\p"
      .. "KANTO on one side and HOENN on the\nother, both just as far away.\\p"
      .. "I told you once that a map says how\nstrong the TRAINERS of a place are.\\p"
      .. "There's nobody here but you and me.\nSo let's find out!",
    won = "{NAME}: Then that's what I'll write\non this spot, {PLAYER}: your name!\\p"
      .. "Come here and look.\nThis is the last line…",
    lost = "{NAME}: The sea is calm, and we're in\nno hurry.\\pDo you want to try again?",
    back = "{NAME}: Then let's go back.\nWe can come here any time.",
    done = "{NAME}: KANTO and HOENN, one sheet!\nNobody had ever done it.\\p"
      .. "And I didn't do it alone.",
    prize = "And take this one too. My partner\nwas its size when we set out.\\p"
      .. "But look at its colours! In all my\ntravels I've never seen another.",
    bye = "Look for me by the boat, any time.\nI want a rematch!\\p"
      .. "And have you seen the blank to the\nwest of KANTO? I wonder…",
  },
}
