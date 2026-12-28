-- The mapmaker's story once Johto is open: he draws three regions on his
-- sheet, not two.  `join` takes Mapmaker.lua's story and gives one with his
-- meetings in Johto, and with the words that spoke of two shores told again.
local MapmakerJohto = {}

-- A copy with some of it changed.
local function with(row, changes)
  local out = {}
  for name, value in pairs(row) do out[name] = value end
  for name, value in pairs(changes) do out[name] = value end
  return out
end

local PLAN = "I'm {NAME}. I'm drawing JOHTO,\nKANTO and HOENN on one big sheet.\\p"
  .. "The three of them, and all the sea\nin between. Nobody has done it yet!\\p"
local LANDED = "One day all the shores will be on\nthe same sheet.\\p"
  .. "There are eight BADGES here, too.\nI'll see you on the road!"
local LAST_WORDS = "When you've won the three LEAGUES,\nlook for me by the boat.\\p"
  .. "There's a spot on the map that I\ncan't draw on my own…"
local FIGHT = {
  defeat = "The strongest of\nall three shores…",
  victory = "The middle of the sea\nis mine!",
}

-- What changes in the rows of the other two regions, by their id; of a
-- landing, by its region.  `story` is Mapmaker.lua's.
local function retold(story)
  local hello = { hello = story.firstWords(PLAN) }
  return {
    route2 = { texts = hello }, route104 = { texts = hello },
    route4 = { bye = "Do you know what comes after\nVERMILION CITY? The sea!\\p"
      .. "A captain sails from its pier with\nwhoever has three BADGES.\\p"
      .. "JOHTO, HOENN… I'm going to draw\nevery shore he takes me to!" },
    slateport = { bye = "Did you see all that water?\nIt's still blank on my map!\\p"
      .. "A captain sails from the pier here\nwith whoever has three BADGES.\\p"
      .. "JOHTO, KANTO… I'm going to draw\nevery shore he takes me to!" },
    kanto = { bye = LANDED }, hoenn = { bye = LANDED },
    route23 = { bye = LAST_WORDS }, evergrande = { bye = LAST_WORDS },
    pierkanto = { texts = FIGHT }, pierhoenn = { texts = FIGHT },
  }
end

-- What he says in Johto is said nowhere else.
local FIRST = {
  id = "route30", region = "johto", map = "JO_ROUTE_30", stage = 0,
  at = { x = 6, y = 14, facing = "left" },
  -- North of the ledge that only the grass goes around.
  spots = {
    { x = 4, y = 17, walk = { "left", "left", "down", "down" }, turn = "up" },
    { x = 5, y = 17, walk = { "left", "down", "down" }, turn = "up" },
  },
  leaves = { "up", "up", "left", "left", "up", "up", "up", "up", "up" },
  level = 7,
  texts = {
    hello = "Careful, I just drew that grass!\nThe ink is still wet.\\p"
      .. "Kidding! I'm {NAME}, a mapmaker.\nI began with JOHTO this morning.\\p"
      .. "KANTO and HOENN come next. All\nthree on one sheet, with the sea!\\p"
      .. "People say it can't be done. That's\nwhy I brought so much paper!\\p"
      .. "And who are you? {PLAYER}? Good,\nthat fits in the margin.\\p"
      .. "I put the TRAINERS I meet on it.\nShow me how big to write you!",
    defeat = "There goes my\nbottle of ink!",
    victory = "A neat line,\nfrom start to end!",
    won = "{NAME}: I'll need a thicker pen for\nyou, {PLAYER}!",
    lost = "{NAME}: Cheer up! In pencil, you're\nalready on the map, {PLAYER}.",
  },
  rest = "Here, have some of my BERRIES.\nThere's enough for your whole team.",
  bye = "After ROUTE 31 comes VIOLET CITY.\nThey say its tower sways!\\p"
    .. "I want to draw it standing still.\nWish me luck!",
}

local SECOND = {
  id = "route34", region = "johto", map = "JO_ROUTE_34", stage = 1,
  at = { x = 16, y = 7, facing = "down" },
  spots = {
    { x = 14, y = 10, walk = { "left", "left", "down", "down" }, turn = "up" },
    { x = 15, y = 10, walk = { "left", "down", "down" }, turn = "up" },
    { x = 16, y = 10, walk = { "down", "down" }, turn = "up" },
    { x = 17, y = 10, walk = { "right", "down", "down" }, turn = "up" },
  },
  leaves = { "right", "right", "up", "up", "up", "up", "up", "up" },
  level = 19,
  texts = {
    hello = "{NAME}: Look at you, {PLAYER}! Full\nof leaves from ILEX FOREST!\\p"
      .. "I got lost in there for two days.\nMy map of it is just one big tree.\\p"
      .. "But I learned something: with the\nright weather, nobody stops us!\\p"
      .. "Do you have time before GOLDENROD?\nMy POKéMON want to stretch!",
    defeat = "Clear skies for you,\nclouds for me!",
    victory = "Everything went\nas I drew it!",
    won = "{NAME}: I'm drawing a little crown\nnext to your name, {PLAYER}!",
    lost = "{NAME}: That was one bad turn on a\nlong road, {PLAYER}. Keep walking!",
  },
  rest = "Let's sit by the water for a bit.\nThe waves will do them good.",
  bye = "GOLDENROD is so big that I'll need\na sheet just for its shops.\\p"
    .. "After it, look for OLIVINE. Its boat\ntakes whoever has three BADGES.\\p"
    .. "KANTO and HOENN are out there, and\nI've got two blank corners to fill!",
}

local LANDINGS = {
  {
    region = "johto", map = "JO_NEW_BARK_TOWN",
    at = { x = 31, y = 15, facing = "down" },
    walk = { "down", "down" }, turn = "left",
    leaves = { "down", "down", "down", "down", "down", "down" },
    words = {
      friend = "{NAME}: Over here, {PLAYER}! You look\nlike you slept on the boat!",
      stranger = "Welcome ashore! My name is {NAME},\nand I draw maps.",
      show = "The wind here smells of new leaves.\nI had to draw it right away. Look!",
    },
    bye = "Only the first town, and I've used\na whole pencil!\\p"
      .. "JOHTO's road is long, with eight\nBADGES on it. See you at a bend!",
  },
}

local HALF_JOHTO = {
  hello = "{NAME}: Stop, {PLAYER}! Do you smell\nthat? Milk, and the sea!\\p"
    .. "A good map has every MILTANK of the\nfarm. But they won't stand still!\\p"
    .. "So I'll draw something easier: you,\nin the middle of a battle!",
  defeat = "Now the MILTANK are\nlaughing at me!",
  victory = "That one was for\nyou, MILTANK!",
  won = "{NAME}: I'll have to write your name\non the next sheet, too, {PLAYER}!",
  lost = "{NAME}: Have some MOOMOO MILK! It\nworks wonders, {PLAYER}.",
}

local READY_JOHTO = {
  hello = "{NAME}: You made it! I've been here\nsince breakfast, {PLAYER}.\\p"
    .. "Eight BADGES shine a lot, you know.\nI saw you from the last bend!\\p"
    .. "I came to draw the road that every\nCHAMPION of JOHTO walked.\\p"
    .. "It's missing some footprints. Yours?\nOne battle, and I'll know!",
  defeat = "Yes! Those are the\nfootprints of a CHAMPION!",
  victory = "The road is steep,\nisn't it?",
  won = "{NAME}: I'm saving the red ink for\nthe day you win, {PLAYER}.",
  lost = "{NAME}: I lost my way here three\ntimes. Get up and go on, {PLAYER}!",
}

local ROAD = {
  {
    id = "route39", region = "johto", map = "JO_ROUTE_39", badges = 4, part = 1, level = 30,
    own = { var = 0x2FF2A, hidden = 0x2F2A },
    at = { x = 11, y = 34, facing = "right" },
    spots = {
      { x = 12, y = 36, walk = { "right", "down" }, turn = "up" },
      { x = 13, y = 36, walk = { "right", "right", "down" }, turn = "up" },
      { x = 14, y = 36, walk = { "right", "right", "right", "down" }, turn = "up" },
      { x = 15, y = 36, walk = { "right", "right", "right", "right", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "up", "up", "up" },
    texts = HALF_JOHTO,
    rest = "Let's stop here for a while. The\ngrass is soft, and smells sweet.",
    bye = "OLIVINE is down there. From its\nLIGHTHOUSE I can see half of JOHTO.\\p"
      .. "The other half has the LEAGUE in it.\nLet's see who finds it first!",
  },
  {
    id = "route26", region = "johto", map = "JO_ROUTE_26", badges = 8, part = 2, level = 48,
    own = { var = 0x2FF2B, hidden = 0x2F2B },
    at = { x = 12, y = 16, facing = "right" },
    spots = {
      { x = 14, y = 20, walk = { "right", "right", "down", "down", "down" }, turn = "up" },
      { x = 15, y = 20, walk = { "right", "right", "right", "down", "down", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "up", "left", "left", "up", "up", "up", "up" },
    texts = READY_JOHTO,
    rest = "Wait, you can't go up like that!\nLet me patch up your team first.",
    bye = "One day you'll have won in JOHTO, in\nKANTO and in HOENN. I know it.\\p"
      .. "On that day, come to the boat. I'll\nbe there, with one spot still blank.",
  },
}

local function pier(like_)
  return { id = "pierjohto", region = "johto", map = "JO_OLIVINE_CITY", at = { x = 26, y = 24, facing = "left" },
    part = like_.part, level = like_.level, texts = FIGHT }
end

-- `more`, `added`: for who finished the map of two regions before Johto was
-- there.
local PIER_TEXTS = {
  ask = "{NAME}: {PLAYER}! The CHAMPION of\nJOHTO, KANTO and HOENN!\\p"
    .. "Look, my map is finished, except\nfor one spot: the middle of the sea.\\p"
    .. "I've kept it for the two of us.\nShall we go there together?",
  more = "{NAME}: {PLAYER}! Do you remember\nthe blank to the west of KANTO?\\p"
    .. "It was JOHTO! And now you're its\nCHAMPION, too!\\p"
    .. "I've drawn every road of it.\nCome here and look!",
  added = "{NAME}: JOHTO, KANTO and HOENN, one\nsheet! Nobody had ever done it.\\p"
    .. "Your map has it all now, and where\nthe legends of JOHTO live, too.",
}
local MAP_TEXTS = {
  map = "Here, the map is for you.\nI know every line of it by heart.\\p"
    .. "I've marked where the legendary\nPOKéMON of the three shores live.",
}
local DECK_TEXTS = {
  here = "{NAME}: Here it is, {PLAYER}!\\p"
    .. "JOHTO and KANTO to the north, HOENN\nto the south, all just as far away.\\p"
    .. "I told you once that a map says how\nstrong the TRAINERS of a place are.\\p"
    .. "There's nobody here but you and me.\nSo let's find out!",
  done = "{NAME}: JOHTO, KANTO and HOENN, one\nsheet! Nobody had ever done it.\\p"
    .. "And I didn't do it alone.",
  bye = "Look for me by the boat, any time.\nI want a rematch!\\p"
    .. "And have you seen it? The sea goes\non past the edge. I wonder…",
}

local function finale(old, piers)
  return with(old, { done = 3, news = "threeLeagues", piers = piers, pierTexts = with(old.pierTexts, PIER_TEXTS),
    mapTexts = with(old.mapTexts, MAP_TEXTS), deckTexts = with(old.deckTexts, DECK_TEXTS) })
end

function MapmakerJohto.join(story)
  local again, battles, added = retold(story), { unpack(story.battles) }, #story.battles
  -- The number of a battle is in the saves: the new ones go after all the others.
  local function joined(list, more)
    local out = {}
    for i, row in ipairs(list) do
      local new = again[row.id or row.region] or {}
      out[i] = with(row, { bye = new.bye or row.bye, texts = new.texts and with(row.texts, new.texts) or row.texts })
      for number = 1, #story.battles do
        if battles[number] == row then battles[number] = out[i] end
      end
    end
    for _, row in ipairs(more) do
      out[#out + 1] = row
      if row.texts then added = added + 1; battles[added] = row end
    end
    return out
  end
  local out = with(story, { battles = battles })
  out.meetings, out.landings = joined(story.meetings, { FIRST, SECOND }), joined(story.landings, LANDINGS)
  out.road = joined(story.road, ROAD)
  local piers = story.finale.piers
  out.finale = finale(story.finale, joined(piers, { pier(piers[1]) }))
  return out
end

return MapmakerJohto
