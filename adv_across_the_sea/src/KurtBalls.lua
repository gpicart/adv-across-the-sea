-- The seven BALLS that KURT makes in Azalea Town, each out of an APRICORN of
-- its colour, and for which POKéMON each is better than a POKé BALL.  A save
-- keeps their numbers, so they never change.
local KurtBalls = {}
KurtBalls.__index = KurtBalls

local PLAIN = 10 -- a POKé BALL: the engine counts in tenths
local PRICE, FRIENDLY = 300, 200
local FAST, MOON_STONE, BY_ITEM, SPECIES = 100, 94, 7, 411

-- What a HEAVY BALL adds to how easily a POKéMON is caught, up to a weight in
-- tenths of a kilo.
local HEAVY = { { 1024, -20 }, { 2048, 0 }, { 3072, 20 }, { 4096, 30 }, { math.huge, 40 } }

-- `made`: the APRICORN it takes (src/Apricorns.lua).
KurtBalls.LIST = {
  { id = "LEVEL BALL", number = 960, made = "RED APRICORN",
    description = "A BALL that works well\non a POKéMON of a lower\nlevel than your own." },
  { id = "LURE BALL", number = 961, made = "BLUE APRICORN",
    description = "A BALL that is good for\ncatching a POKéMON you\nhooked with a ROD." },
  { id = "MOON BALL", number = 962, made = "YELLOW APRICORN",
    description = "A BALL for POKéMON that\nhave to do with the\nMOON STONE." },
  { id = "FRIEND BALL", number = 963, made = "GREEN APRICORN",
    description = "A BALL that makes the\nPOKéMON caught in it\nfriendly at once." },
  { id = "LOVE BALL", number = 964, made = "PINK APRICORN",
    description = "A BALL for a POKéMON like\nyours, but of the other\ngender." },
  { id = "FAST BALL", number = 965, made = "WHITE APRICORN",
    description = "A BALL that makes it easy\nto catch the fastest\nPOKéMON." },
  { id = "HEAVY BALL", number = 966, made = "BLACK APRICORN",
    description = "A BALL that is better\nthe heavier the POKéMON\nyou throw it at." },
}

-- Returns why not when the game refuses one.
function KurtBalls.register(content)
  for _, ball in ipairs(KurtBalls.LIST) do
    local ok, reason = content.items:register(ball.id, { name = ball.id, index = ball.number, price = PRICE,
      pocket = "POKE_BALLS", description = ball.description })
    if ok then ok, reason = content.balls:register(ball.id, { multiplier = PLAIN }) end
    if not ok then return ball.id .. ": " .. tostring(reason) end
  end
end

-- `cast`: whether the wild POKéMON of the last battle was hooked; `bites`,
-- that something is on the hook and its battle has not begun.
function KurtBalls.new(engine) return setmetatable({ engine = engine, cast = false, bites = false }, KurtBalls) end

local function speciesOf(battler) return tonumber(battler.species or battler.mon.species) end

local function level(_, wild, own)
  local mine, theirs = own.mon.level, wild.mon.level
  return mine > theirs * 4 and 80 or mine > theirs * 2 and 40 or mine > theirs and 20 or PLAIN
end

local function lure(self) return self.cast and 30 or PLAIN end

function KurtBalls:evolvesByMoon(species)
  for _, row in ipairs(self.engine.Pokemon.evolutions(species)) do
    if row.method == BY_ITEM and row.param == MOON_STONE or self:evolvesByMoon(row.target) then return true end
  end
  return false
end

-- Those that a MOON STONE made what they are.
function KurtBalls:madeByMoon()
  if self.made then return self.made end
  self.made = {}
  for species = 1, SPECIES do
    for _, row in ipairs(self.engine.Pokemon.evolutions(species)) do
      if row.method == BY_ITEM and row.param == MOON_STONE then self.made[row.target] = true end
    end
  end
  return self.made
end

local function moon(self, wild)
  local species = speciesOf(wild)
  return (self:evolvesByMoon(species) or self:madeByMoon()[species]) and 40 or PLAIN
end

local function love(self, wild, own)
  local gender = self.engine.Pokemon.gender
  if speciesOf(wild) ~= speciesOf(own) then return PLAIN end
  local theirs, mine = gender(speciesOf(wild), wild.mon.personality), gender(speciesOf(own), own.mon.personality)
  return (theirs .. mine == "MF" or theirs .. mine == "FM") and 80 or PLAIN
end

local function fast(self, wild)
  return self.engine.Pokemon.stats(speciesOf(wild)).spe >= FAST and 40 or PLAIN
end

-- It adds and does not multiply; what it is told in the engine's way.
local function heavy(self, wild)
  local species = speciesOf(wild)
  local rate = self.engine.Pokemon.speciesMeta(species).catchRate
  local weight = self.engine.PokedexData.getEntry(species).weightHg
  for _, row in ipairs(HEAVY) do
    if weight < row[1] then return PLAIN * math.max(1, math.min(255, rate + row[2])) / rate end
  end
end

local HOW = { [960] = level, [961] = lure, [962] = moon, [964] = love, [965] = fast, [966] = heavy }

-- `wild` and `own`: who is caught and who fights them, as the engine has them.
function KurtBalls:multiplier(number, wild, own)
  local how = HOW[number]
  return how and wild and wild.mon and own and own.mon and how(self, wild, own) or PLAIN
end

function KurtBalls:watchRods(events)
  local roll = self.engine.Encounters.rollFishing
  self.engine.Encounters.rollFishing = function(...)
    local found = roll(...)
    self.bites = found ~= nil
    return found
  end
  events:on("battle.started", function() self.cast, self.bites = self.bites, false end)
end

function KurtBalls:install(events)
  local catching, numberOf = self.engine.Catching, self.engine.ItemsData.toNumericId
  local multiplier, ours = catching.ballMultiplier, {}
  for _, ball in ipairs(KurtBalls.LIST) do ours[ball.number] = ball.id end
  function catching.ballMultiplier(item, wild, battle, ...)
    local number = numberOf(item) or tonumber(item)
    if not ours[number] then return multiplier(item, wild, battle, ...) end
    return self:multiplier(number, wild, battle and battle.player)
  end
  self:watchRods(events)
  local store = catching.storeCaught
  function catching.storeCaught(session, wild, item, ...)
    local friend = ours[numberOf(item) or tonumber(item)] == "FRIEND BALL"
    if friend and wild and wild.mon then self.engine.Pokemon.setFriendship(wild.mon, FRIENDLY, "ball") end
    return store(session, wild, item, ...)
  end
end

return KurtBalls
