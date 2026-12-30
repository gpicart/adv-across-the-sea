-- The rooms of the ELITE FOUR and of the CHAMPION, one after the other, after
-- Crystal's plans; src/LeagueRooms.lua draws them.  Nobody goes back: the way
-- in closes behind the player, and the way out opens when who waits there
-- loses.  Losing begins it all again (src/OwnLeague.lua).
local INSIDE, WIDE = 8, 10
local EXIT, HALL, HALL_WAY = 4, "JO_LEAGUE_HALL", { 5, 11 } -- the first of the two cells of a way
local LANCE, LANCES_ROOM = "lance", "JO_LANCES_ROOM"
-- From PROF. OAK on, the song of the end: it goes on in the HALL and under the
-- record of the team.
local FINALE = "MUS_HALL_OF_FAME"

local function repeated(way, times, out)
  for _ = 1, times do out[#out + 1] = way end
  return out
end

-- The way in from `before`, and the way out to `after` at the row `out`.
local function ways(high, before, after, out)
  local doors = {}
  for i = 0, 1 do
    doors[1 + i] = { EXIT + i, high - 1, "landing", to = before, at = 3 + i }
    doors[3 + i] = { EXIT + i, out, "opening", to = after, at = 1 + i }
  end
  return doors
end

-- Up to the court, and the way back closes.  `number`: how many rooms before.
local function comeIn(number, waits, steps)
  return { var = "LEAGUE_ROOM", is = number, steps = {
    { "walk", "player", unpack(repeated("up", steps, {})) },
    { "clear", waits },
    { "sound", "SE_RG_DOOR" },
    { "gates" },
    { "var", "LEAGUE_ROOM", number + 1 },
  } }
end

-- `row`: id, name (as the flags begin), number, before, after, song, who,
-- picture, things, before battle `hello` and after it `won`.
local function room(row)
  local fight, beaten = row.name:lower(), row.name .. "_BEATEN"
  return {
    id = row.id, mapType = INSIDE, song = row.song, room = { walls = "dojo", width = WIDE, height = 18 },
    things = { { fight .. "Room", 0, 0 }, { "leagueStatue", 2, 16 }, { "leagueStatue", 7, 16 },
      unpack(row.things or {}) },
    gates = { { beaten, "leagueDoor", EXIT, 1 }, { row.name .. "_WAITS", fight .. "Gate", EXIT, 14 } },
    doors = ways(18, row.before, row.after, 2),
    people = {
      { row.who, 5, 7, "down", name = fight, talk = { { "ifSet", beaten, yes = { { "say", row.later } }, no = {
        { "say", row.hello },
        { "fight", fight, won = {
          { "say", row.won },
          { "set", beaten },
          { "sound", "SE_RG_DOOR" },
          { "gates" },
        } },
      } } } },
    },
    signs = {},
    scenes = { comeIn(row.number, row.name .. "_WAITS", 5) },
  }
end

local GYM, ROAD = "MUS_RG_GYM", "MUS_RG_VICTORY_ROAD"

-- Up in front of LANCE from one of the two cells of the steps.
local function meet(column)
  local up = column == 5 and { "up" } or { "right", "up" }
  return {
    { "walk", "player", unpack(up) },
    { "say", "LANCE: I was waiting for you.\\p"
      .. "Since the LAKE OF RAGE I knew that one\nday you would stand here, {PLAYER}.\\p"
      .. "There's nothing left to say. We'll\nfight, and find out who's stronger.\\p"
      .. "As the greatest of the ELITE FOUR, and\nas CHAMPION… I, LANCE, the dragon\\lmaster, accept your challenge!" },
    { "fight", "lance", won = {
      { "say", "LANCE: …It's over.\\p"
        .. "It's odd. I lost, and I'm not sorry. I\neven feel light.\\p"
        .. "Perhaps because I've seen a new, great\nCHAMPION rise!" },
      { "set", "LANCE_BEATEN" },
      { "var", "LEAGUE_ROOM", 6 },
      { "walk", "lance", "!", "look down", "wait" },
      { "walk", "player", "look down" },
      { "song", "MUS_RG_ENCOUNTER_GIRL" },
      { "appear", "mary" },
      { "walk", "mary", unpack(repeated("up", 5, {})) },
      { "say", "MARY: Oh, no! It's over already!\nPROF. OAK, if you weren't so slow…" },
      { "song", FINALE },
      { "appear", "oak" },
      { "walk", "oak", unpack(repeated("up", 5, {})) },
      { "say", "PROF. OAK: Ah, {PLAYER}! It's been a\nwhile. How you've grown!\\p"
        .. "You're CHAMPION because you trusted\nyour POKéMON, and they trusted you.\\p"
        .. "You did it together. Congratulations!" },
      { "walk", "mary", "up", "look right" },
      { "walk", "player", "look left" },
      { "say", "MARY: Let's have an interview with\nthe brand new CHAMPION!" },
      { "walk", "player", "look up" },
      { "say", "LANCE: It's getting noisy in here…\n{PLAYER}, come with me." },
      { "sound", "SE_RG_DOOR" },
      { "gates" },
      { "follow", "lance", "up", "up", "up" },
      { "sound", "SE_EXIT" },
      { "leave", "lance" },
      { "walk", "player", "up" },
      { "sound", "SE_EXIT" },
      { "leave", "player" },
      { "walk", "mary", "!", "run up", "run up", "look right" },
      { "say", "MARY: Oh, wait!\nWe haven't done the interview!" },
      { "go", HALL, unpack(HALL_WAY) },
    } },
  }
end

local function lancesRoom()
  local things = { { "lanceRoom", 0, 0 } }
  for _, y in ipairs({ 6, 10, 14, 18 }) do
    things[#things + 1] = { "dragonStatue", 2, y }
    things[#things + 1] = { "dragonStatue", 7, y }
  end
  return {
    id = LANCES_ROOM, mapType = INSIDE, song = ROAD, room = { walls = "dojo", width = WIDE, height = 24 },
    things = things,
    gates = { { "LANCE_BEATEN", "leagueDoor", EXIT, 0 }, { "LANCE_WAITS", "lanceGate", EXIT, 22 } },
    doors = ways(24, "JO_KARENS_ROOM", HALL, 1),
    people = {
      { LANCE, 5, 3, "down", name = "lance" },
      { "OBJ_EVENT_GFX_WOMAN_1", 4, 10, "up", name = "mary", hidden = "MARY_OFF_LEAGUE" },
      { "OBJ_EVENT_GFX_PROF_OAK", 5, 10, "up", name = "oak", hidden = "OAK_OFF_LEAGUE" },
    },
    signs = {},
    scenes = {
      comeIn(4, "LANCE_WAITS", 5),
      { cells = { { 4, 5 } }, var = "LEAGUE_ROOM", is = 5, steps = meet(4) },
      { cells = { { 5, 5 } }, var = "LEAGUE_ROOM", is = 5, steps = meet(5) },
    },
  }
end

local function hall()
  local last = {
    { "walk", "player", unpack(repeated("up", 7, {})) },
    { "walk", "lance", "look left" },
    { "walk", "player", "look right" },
    { "say", "LANCE: It's been a long time since I\nlast came to this place.\\p"
      .. "Here we keep the name of each CHAMPION\nof the LEAGUE, for good.\\p"
      .. "And that of the brave POKéMON who\nstood by them until the end.\\p"
      .. "Today we saw a TRAINER with a good\nheart for all POKéMON.\\p"
      .. "Someone who never gave up, and won.\nWho has all that a CHAMPION needs!\\p"
      .. "{PLAYER}! Let me write down your name,\nand those of your partners!" },
    { "walk", "lance", "look up" },
    { "walk", "player", "look up" },
    { "heal" },
    { "await", "enterHall", 0 },
    { "go", "JO_NEW_BARK_TOWN", 30, 12 },
  }
  return {
    id = HALL, mapType = INSIDE, song = FINALE, like = "FR_POKEMON_LEAGUE_HALL_OF_FAME",
    doors = { { 5, 12, "landing", to = LANCES_ROOM, at = 3 }, { 5, 12, "landing", to = LANCES_ROOM, at = 4 } },
    people = { { LANCE, 6, 4, "up", name = "lance" } },
    signs = {},
    scenes = { { var = "LEAGUE_ROOM", is = 6, steps = last } },
  }
end

-- The trees of KOGA's room, which are those of the roads.
local function garden(cells)
  local things = {}
  for _, cell in ipairs(cells) do
    things[#things + 1] = { "roadTreeLeft", cell[1], cell[2] }
    things[#things + 1] = { "roadTreeRight", cell[1] + 1, cell[2] }
  end
  return things
end

local rooms = {
  room({
    id = "JO_WILLS_ROOM", name = "WILL", number = 0, before = "JO_LEAGUE_CENTER", after = "JO_KOGAS_ROOM", song = GYM,
    who = "will",
    hello = "Welcome to the POKéMON LEAGUE,\n{PLAYER}.\\p"
      .. "I'm WILL. I went all over the world to\ntrain my PSYCHIC POKéMON.\\p"
      .. "And in the end they took me into the\nELITE FOUR!\\p"
      .. "I can only get better. Losing isn't\nsomething I think about!",
    won = "Even beaten, I won't change my way.\\pI'll go on fighting until I'm above\nevery other TRAINER.\\p"
      .. "Go on, {PLAYER}, and find out how\nfrightening the ELITE FOUR are.",
    later = "Go on, {PLAYER}, and find out how\nfrightening the ELITE FOUR are.",
  }),
  room({
    id = "JO_KOGAS_ROOM", name = "KOGA", number = 1, before = "JO_WILLS_ROOM", after = "JO_BRUNOS_ROOM", song = GYM,
    who = "koga",
    things = garden({ { 0, 4 }, { 8, 4 }, { 0, 8 }, { 8, 8 }, { 2, 10 }, { 6, 10 } }),
    hello = "Fwahahaha!\\pI'm KOGA, of the ELITE FOUR. I live in\nthe shadows. I'm a ninja!\\p"
      .. "I'll confuse you, put you to sleep, or\nfill you with poison…\\p"
      .. "POKéMON isn't just about brute force.\nYou'll see soon enough!",
    won = "You've proven what you're worth!\\pGo into the next room, and there put\nall you know to the test!",
    later = "Go into the next room, and there put\nall you know to the test!",
  }),
  room({
    id = "JO_BRUNOS_ROOM", name = "BRUNO", number = 2, before = "JO_KOGAS_ROOM", after = "JO_KARENS_ROOM", song = GYM,
    who = "bruno",
    hello = "I'm BRUNO, of the ELITE FOUR.\\p"
      .. "I train to the very limit, because I\nbelieve in what we can become!\\p"
      .. "I and my FIGHTING POKéMON get up after\neverything, and we never yield.\\p"
      .. "Can you feel our strength?\\pHoo hah!",
    won = "I lost, so I've got no right to say\nanything.\\pGo and face your next challenge!",
    later = "Go and face your next challenge!",
  }),
  room({
    id = "JO_KARENS_ROOM", name = "KAREN", number = 3, before = "JO_BRUNOS_ROOM", after = LANCES_ROOM, song = ROAD,
    who = "karen",
    hello = "I'm KAREN, of the ELITE FOUR.\\pYou're {PLAYER}? How amusing.\\p"
      .. "I love DARK POKéMON. They look so wild\nand tough, and they're so strong…\\p"
      .. "Do you think you're a match for them?\nDo try to entertain me.\\pShall we?",
    won = "Strong POKéMON. Weak POKéMON.\\pOnly selfish people see them so.\\p"
      .. "A TRAINER who is truly good wins with\nthe ones they love best.\\p"
      .. "I like your style. You know what\nmatters.\\pGo on. The CHAMPION is waiting.",
    later = "Go on. The CHAMPION is waiting.",
  }),
  lancesRoom(),
  hall(),
}

-- The door of the CENTER is one cell wide.
for i, door in ipairs({ rooms[1].doors[1], rooms[1].doors[2] }) do door.at, door.aside = 2, i == 1 end

return rooms
