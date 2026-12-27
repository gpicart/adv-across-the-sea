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

-- The words of the same meeting in KANTO, but for how he starts.
local function like(story, list, id, hello)
  for _, row in ipairs(story[list]) do
    if row.id == id then return with(row.texts, { hello = hello }) end
  end
end

local function first(story)
  return {
    id = "route30", region = "johto", map = "JO_ROUTE_30", stage = 0,
    at = { x = 6, y = 14, facing = "left" },
    -- North of the ledge that only the grass goes around.
    spots = {
      { x = 4, y = 17, walk = { "left", "left", "down", "down" }, turn = "up" },
      { x = 5, y = 17, walk = { "left", "down", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "left", "left", "up", "up", "up", "up", "up" },
    level = 7,
    texts = like(story, "meetings", "route2", story.firstWords(PLAN)),
    bye = "The path goes on to ROUTE 31 and\nVIOLET CITY, where the old tower is.\\p"
      .. "I'll go ahead and draw it.\nSee you on the next page!",
  }
end

local function second(story)
  return {
    id = "route34", region = "johto", map = "JO_ROUTE_34", stage = 1,
    at = { x = 16, y = 7, facing = "down" },
    spots = {
      { x = 14, y = 10, walk = { "left", "left", "down", "down" }, turn = "up" },
      { x = 15, y = 10, walk = { "left", "down", "down" }, turn = "up" },
      { x = 16, y = 10, walk = { "down", "down" }, turn = "up" },
      { x = 17, y = 10, walk = { "right", "down", "down" }, turn = "up" },
    },
    leaves = { "right", "right", "up", "up", "up", "up", "up", "up" },
    level = 15,
    texts = like(story, "meetings", "route4", "{NAME}: {PLAYER}! There you are!\\p"
      .. "VIOLET, done. AZALEA, done. And I\ncame out of the woods in one piece!\\p"
      .. "The trees there hide the sky…\nBut my POKéMON bring the weather!\\p"
      .. "Have you grown as much as my map?\nLet's see!"),
    bye = "Do you know what comes after\nGOLDENROD and ECRUTEAK? The sea!\\p"
      .. "A captain sails from OLIVINE with\nwhoever has three BADGES.\\p"
      .. "KANTO, HOENN… I'm going to draw\nevery shore he takes me to!",
  }
end

local LANDINGS = {
  {
    region = "johto", map = "JO_NEW_BARK_TOWN",
    at = { x = 31, y = 15, facing = "down" },
    walk = { "down", "down" }, turn = "left",
    leaves = { "down", "down", "down", "down", "down", "down" },
    bye = LANDED,
  },
}

local HALF_JOHTO = {
  hello = "{NAME}: {PLAYER}, wait! Do you smell\nthat? Milk, and the sea!\\p"
    .. "A good map has every MILTANK of the\nfarm. But they won't stand still!\\p"
    .. "My POKéMON have grown, too.\nWait till you see their weather!\\p"
    .. "Come on, let me measure you again!",
  defeat = "Oh, no! I lost count\nof the MILTANK!",
  victory = "Four MILTANK!\nI didn't lose count!",
  won = "{NAME}: I'll have to write your name\non the next sheet, too, {PLAYER}!",
  lost = "{NAME}: Have some MOOMOO MILK! It\nworks wonders, {PLAYER}.",
}

local function road(story)
  return {
    {
      id = "route39", region = "johto", map = "JO_ROUTE_39", badges = 4, part = 1, level = 28,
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
      bye = "JOHTO is half done already.\\p"
        .. "Its LEAGUE is far to the east.\nI bet I get there first!",
    },
    {
      id = "route26", region = "johto", map = "JO_ROUTE_26", badges = 8, part = 2, level = 44,
      own = { var = 0x2FF2B, hidden = 0x2F2B },
      at = { x = 12, y = 16, facing = "right" },
      spots = {
        { x = 14, y = 20, walk = { "right", "right", "down", "down", "down" }, turn = "up" },
        { x = 15, y = 20, walk = { "right", "right", "right", "down", "down", "down" }, turn = "up" },
      },
      leaves = { "up", "up", "up", "left", "left", "up", "up", "up", "up" },
      texts = like(story, "road", "route23", "{NAME}: {PLAYER}! Eight BADGES!\nI knew it!\\p"
        .. "JOHTO is almost done. What's left\nis VICTORY ROAD, and the LEAGUE.\\p"
        .. "Only the best get to see them.\nLet me make sure that it's you!"),
      bye = LAST_WORDS,
    },
  }
end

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
  out.meetings, out.landings = joined(story.meetings, { first(story), second(story) }), joined(story.landings, LANDINGS)
  out.road = joined(story.road, road(story))
  local piers = story.finale.piers
  out.finale = finale(story.finale, joined(piers, { pier(piers[1]) }))
  return out
end

return MapmakerJohto
