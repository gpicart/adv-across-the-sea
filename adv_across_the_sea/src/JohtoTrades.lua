-- Those who trade a POKéMON of theirs in Johto, as in Crystal: whom they want,
-- whom they give, and what follows from it.  The engine does the trade, as
-- those of its own people.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")

local JohtoTrades = {}
JohtoTrades.__index = JohtoTrades

-- By the number the scripts give them.  `ivs`: HP, ATTACK, DEFENSE, SPEED,
-- SPECIAL ATTACK and SPECIAL DEFENSE, twice what they are in Crystal.
-- `personality` says the gender and the nature.
JohtoTrades.LIST = {
  { id = "MUSCLE", who = "MIKE", wants = "ABRA", gives = "MACHOP", item = "SITRUS_BERRY", otId = 37460,
    ivs = { 24, 6, 14, 12, 12, 12 }, personality = 0x5EE8 },
  { id = "ROCKY", who = "KYLE", wants = "BELLSPROUT", gives = "ONIX", item = "PERSIM_BERRY", otId = 48926,
    ivs = { 16, 18, 12, 12, 12, 12 }, personality = 0x71E6 },
  { id = "VOLTY", who = "TIM", wants = "KRABBY", gives = "VOLTORB", item = "CHERI_BERRY", otId = 29189,
    ivs = { 16, 18, 16, 16, 16, 16 }, personality = 0x3A92 },
  { id = "DORIS", who = "EMY", wants = "DRAGONAIR", gender = "F", gives = "DODRIO", item = "SMOKE_BALL", otId = 283,
    ivs = { 24, 14, 14, 12, 12, 12 }, personality = 0x4C17, otGender = 1 },
}

--   tradeBegins  which of the list it is
--   tradeFits    of the POKéMON just chosen: 0 none was, 1 it is the one, 2 it
--                is not
JohtoTrades.NAMES = { "tradeBegins", "tradeFits" }

local RESULT = OwnCalendar.RESULT
local ARGUMENT, SLOT, PARTY = 0x8004, 0x8005, 6
local FIRST = 100 -- after those of the games
local NONE, FITS, WRONG = 0, 1, 2

function JohtoTrades.new(engine) return setmetatable({ engine = engine }, JohtoTrades) end

local function numberOf(id)
  for number, trade in ipairs(JohtoTrades.LIST) do
    if trade.id == id then return number, trade end
  end
  error("nobody gives " .. tostring(id))
end

-- As the engine has its own.
function JohtoTrades:entry(number)
  local trade, constants = JohtoTrades.LIST[number], self.engine.Constants.of("emerald")
  return { nickname = trade.id, species = constants.species.byName["SPECIES_" .. trade.gives], ivs = trade.ivs,
    abilityNum = 0, otId = trade.otId, personality = trade.personality, otName = trade.who,
    heldItem = constants.items.byName["ITEM_" .. trade.item], otGender = trade.otGender or 0,
    requestedSpecies = constants.species.byName["SPECIES_" .. trade.wants] }
end

function JohtoTrades:install()
  local own = self.engine.Trade.entry
  self.engine.Trade.entry = function(id)
    if JohtoTrades.LIST[(tonumber(id) or 0) - FIRST] then return self:entry(id - FIRST) end
    return own(id)
  end
end

-- Whether it is the POKéMON that is wanted.
function JohtoTrades:fits(number, mon)
  local wanted, pokemon = JohtoTrades.LIST[number], self.engine.Pokemon
  if pokemon.isEgg(mon) or mon.species ~= self:entry(number).requestedSpecies then return false end
  return not wanted.gender or pokemon.gender(mon.species, mon.personality) == wanted.gender
end

function JohtoTrades:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  return {
    tradeBegins = function(ctx)
      self.number = flags.getVar(space.store, ctx, ARGUMENT)
      return false
    end,
    tradeFits = function(ctx)
      local slot = flags.getVar(space.store, ctx, ARGUMENT)
      local mon = slot < PARTY and self.engine.Runtime.getSession().party[slot + 1]
      flags.setVar(space.store, ctx, RESULT, not mon and NONE or self:fits(self.number, mon) and FITS or WRONG)
      flags.setVar(space.store, ctx, SLOT, slot)
      flags.setVar(space.store, ctx, ARGUMENT, FIRST + self.number)
      return false
    end,
  }
end

-- What somebody who trades does.  `says`: `offer`, a question; `no`, when
-- there is no trade; `wrong`, when it is another POKéMON; `done` and `after`.
-- The flag is TRADED_ and the name of theirs.
function JohtoTrades.steps(id, says)
  local flag, no = "TRADED_" .. id, { { "say", says.no } }
  return { { "ifSet", flag, yes = { { "say", says.after } }, no = {
    { "ask", says.offer, yes = {
      { "call", "tradeBegins", (numberOf(id)) },
      { "party" },
      { "call", "tradeFits", cases = { {
        { "swap" },
        { "set", flag },
        { "say", says.done },
      }, { { "say", says.wrong } } }, no = no },
    }, no = no },
  } } }
end

return JohtoTrades
