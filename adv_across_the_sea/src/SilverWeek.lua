-- Silver after the LEAGUE: he waits in the DRAGON'S DEN with his answer for
-- the CHAMPION, and from then on he trains there on TUESDAYS and THURSDAYS,
-- and on MONDAYS and WEDNESDAYS he is at INDIGO PLATEAU, for one battle a day.
-- The places ask for it as they are entered; what he says is here, too.
local OwnCalendar = require((...):gsub("[^.]+$", "") .. "OwnCalendar")

local SilverWeek = {}
SilverWeek.__index = SilverWeek

SilverWeek.NAMES = { "whereSilver", "silverRests", "silverFought" }
SilverWeek.AWAY, SilverWeek.ANSWER, SilverWeek.DEN, SilverWeek.LEAGUE = 0, 1, 2, 3 -- what `whereSilver` tells
SilverWeek.DAYS = { [2] = SilverWeek.LEAGUE, [3] = SilverWeek.DEN, [4] = SilverWeek.LEAGUE, [5] = SilverWeek.DEN }

-- `now()`: the time, as os.time gives it.
function SilverWeek.new(region, engine, now)
  return setmetatable({ region = region, engine = engine, now = now or os.time }, SilverWeek)
end

function SilverWeek:isSet(name)
  local region = self.region
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, region.flags + region.story.flags[name]) == true
end

function SilverWeek:dayVar() return self.region.vars + self.region.story.vars.SILVER_DAY end

function SilverWeek:hasFought()
  return self.engine.Flags.getVar(self.engine.Space.store, nil, self:dayVar()) == OwnCalendar.today(self.now)
end

function SilverWeek:where()
  if not self:isSet("CHAMPION") then return SilverWeek.AWAY end
  if not self:isSet("SILVER_ANSWERED") then return SilverWeek.ANSWER end
  return SilverWeek.DAYS[os.date("*t", self.now()).wday] or SilverWeek.AWAY
end

function SilverWeek:handlers()
  local function set(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end
  return {
    whereSilver = function(ctx) set(ctx, OwnCalendar.RESULT, self:where()) return false end,
    silverRests = function(ctx) set(ctx, OwnCalendar.RESULT, self:hasFought() and 1 or 0) return false end,
    silverFought = function(ctx) set(ctx, self:dayVar(), OwnCalendar.today(self.now)) return false end,
  }
end

local function isHere(hidden) return { { "clear", hidden } } end

-- The steps of the DRAGON'S DEN as it is entered, and those of talking to him.
SilverWeek.DEN_ARRIVES = {
  { "call", "whereSilver", cases = { isHere("SILVER_OFF_DEN"), isHere("SILVER_OFF_DEN") },
    no = { { "set", "SILVER_OFF_DEN" } } },
}

local ANSWER = {
  { "walk", "silver", "!", "wait" },
  { "say", "SILVER: …{PLAYER}. So it's you.\\p"
    .. "They say you beat LANCE. I wasn't even\nsurprised.\\p"
    .. "Since VICTORY ROAD I've been asking\nmyself what my POKéMON were missing.\\p"
    .. "It wasn't them. It was me, and we've\nworked on that down here.\\p"
    .. "Here's our answer. Take a good look!" },
  { "fight", "silver6",
    won = { { "say", "SILVER: …You won, and there's nothing\nto say against it.\\p"
      .. "But look at them. They're still up for\nmore, and they do it because they want\\lto." } },
    lost = { { "say", "SILVER: …We did it?\\p"
      .. "I should be shouting. All I want is to\ntell them how good they were." } } },
  { "set", "SILVER_ANSWERED" },
  { "say", "SILVER: This isn't the end. We train\nhere on TUESDAYS and THURSDAYS.\\p"
    .. "MONDAYS and WEDNESDAYS we're at INDIGO\nPLATEAU. Come, if you dare!" },
}

SilverWeek.IN_THE_DEN = {
  { "ifSet", "SILVER_ANSWERED", yes = {
    { "say", "SILVER: …What? {PLAYER}?\\p"
      .. "No, not today. They've trained since\ndawn, and I won't push them any more.\\p"
      .. "I used to. Go on, don't stand in our\nway." },
  }, no = ANSWER },
}

-- And those of the LEAGUE's CENTER, where he also stops who goes on to the
-- ELITE FOUR (`DOOR`: the cell before their door, `x` and `y` his own).
SilverWeek.CENTER = { x = 4, y = 8, door = { 4, 2 } }

local ELSEWHERE = { { "set", "SILVER_OFF_CENTER" }, { "var", "SILVER_WAITS", 0 } }
SilverWeek.CENTER_ARRIVES = {
  { "call", "whereSilver", cases = { ELSEWHERE, ELSEWHERE,
    { { "clear", "SILVER_OFF_CENTER" },
      { "call", "silverRests", cases = { { { "var", "SILVER_WAITS", 0 } } }, no = { { "var", "SILVER_WAITS", 1 } } },
    } }, no = ELSEWHERE },
}

local CHALLENGE = {
  { "say", "SILVER: Going to the ELITE FOUR again,\njust like that?\\p"
    .. "Not before you get past us. My\nPOKéMON have never been this good.\\p"
    .. "{PLAYER}! I challenge you!" },
  { "fight", "silver7",
    won = { { "say", "SILVER: …Still not enough. I have to\nthink about them some more.\\p"
      .. "Humph! Try not to lose in there!" } },
    lost = { { "say", "SILVER: …Whew.\\pWith these partners I'm going to be\nthe CHAMPION. Wait and see!" } } },
  { "call", "silverFought" },
  { "var", "SILVER_WAITS", 0 },
}

local function joined(...)
  local out = {}
  for _, list in ipairs({ ... }) do
    for _, step in ipairs(list) do out[#out + 1] = step end
  end
  return out
end

local function walk(count, way)
  local out = { "walk", "silver" }
  for i = 1, count do out[i + 2] = way end
  return out
end

local STEPS = SilverWeek.CENTER.y - SilverWeek.CENTER.door[2] - 1 -- to stand right behind the player

SilverWeek.AT_THE_DOOR = joined({ { "say", "SILVER: Hold it." }, { "walk", "player", "look down" }, walk(STEPS, "up") },
  CHALLENGE, { walk(STEPS, "down") })

SilverWeek.AT_THE_LEAGUE = {
  { "ifIs", "SILVER_WAITS", 1, yes = joined({ { "say", "SILVER: …{PLAYER}. I was waiting for\nyou." } }, CHALLENGE),
    no = { { "say", "SILVER: One battle a day. They need\ntheir rest, and so do I." } } },
}

return SilverWeek
