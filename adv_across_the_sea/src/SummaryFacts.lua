-- What the POKéPAD's summary says of a POKéMON, asked of the engine and put
-- in words: its card, INFO, STATS and an EGG's page.  src/SummaryScreen.lua
-- draws it.
local SummaryFacts = {}
SummaryFacts.__index = SummaryFacts

-- A stat: its name, its key in EVs and IVs, where the POKéMON keeps its
-- value, and its key in the engine's list of natures.
local STATS = {
  { "HP", "hp", "maxHp" }, { "ATTACK", "atk", "attack", "atk" }, { "DEFENSE", "def", "defense", "def" },
  { "SP. ATK", "spa", "spAtk", "spAtk" }, { "SP. DEF", "spd", "spDef", "spDef" }, { "SPEED", "spe", "speed", "spd" },
}
local TOP_LEVEL, MARKINGS = 100, 16
local STRAIN = 16 -- POKéRUS: its strain times this, and the days that are left
local EGG = { late = "gText_EggWillTakeALongTime", some = "gText_EggWillTakeSomeTime", soon = "gText_EggWillHatchSoon",
  now = "gText_EggAboutToHatch" }

function SummaryFacts.new(engine)
  return setmetatable({ engine = engine }, SummaryFacts)
end

local function whole(value) return math.floor(tonumber(value) or 0) end
local function short(id) return whole(id) % 65536 end

function SummaryFacts:itemOf(mon)
  local held = mon.item or mon.heldItem
  local id = self.engine.ItemsData.toNumericId(held) or whole(held)
  return id > 0 and { id = id, name = self.engine.ItemsData.displayName(id) } or nil
end

-- Some ways of playing hide it, on some screens.
function SummaryFacts:levelOf(mon, menu, where)
  local session = menu._playerState or {}
  local isSeen = self.engine.LevelDisplay.visible(mon, where, session.game or self.engine.Runtime._game)
  return isSeen and whole(mon.level) or nil
end

-- `where`: the screen it is for, "summary" unless told.
function SummaryFacts:card(mon, menu, where)
  local engine = self.engine
  local isEgg = engine.Pokemon.isEgg(mon)
  local out = { mon = mon, isEgg = isEgg, name = engine.Pokemon.displayName(mon),
    ball = engine.BallOpen.ballIdForItem(not isEgg and mon.pokeball or 0) }
  if isEgg then return out end
  out.level, out.gender = self:levelOf(mon, menu, where or "summary"), engine.SummaryData.gender(mon)
  out.ailment, out.isShiny = engine.SummaryData.statusAilment(mon), engine.SummaryData.isShiny(mon)
  local germ = whole(mon.pokerus)
  out.wasSick = germ >= STRAIN and germ % STRAIN == 0
  out.markings = whole(mon.markings) % MARKINGS
  return out
end

-- The name of its kind, when it has one of its own.
function SummaryFacts:title(mon)
  local kind = self.engine.Pokemon.speciesOf(mon)
  if self.engine.Pokemon.isEgg(mon) or not kind then return "POKéMON" end
  local name = self.engine.Pokemon.name(kind)
  return self.engine.Pokemon.displayName(mon) ~= name and name or "POKéMON"
end

function SummaryFacts:typesOf(mon)
  local types = self.engine.Pokemon.types(self.engine.Pokemon.speciesOf(mon))
  if types[2] == types[1] then types[2] = nil end
  return types
end

-- With Advance Items it can have its hidden ability out, which that mod keeps
-- apart from the game's (its exports.abilities).
function SummaryFacts:abilityOf(mon)
  local engine = self.engine
  local id = engine.abilityOut and engine.abilityOut(mon) or tonumber(mon.ability or mon.abilityId)
    or engine.Pokemon.abilityId(engine.Pokemon.speciesOf(mon), mon.personality) or 0
  local name = engine.Pokemon.abilityName(id)
  return { name = name, words = engine.SummaryData.abilityDescription(id, name) }
end

local function isOwn(mon, session)
  return tostring(mon.otName or mon.ot or "") == tostring(session.name or session.playerName or "")
    and short(mon.otId) == short(session.trainerId)
end

-- How it was met, the longest way of saying it first.
function SummaryFacts:met(mon, session)
  local met = whole(mon.metLevel)
  local place = tonumber(mon.metLocation) and self.engine.Mapsec.name(mon.metLocation) or ""
  local hatched, level = met == 0, ("Lv%d"):format(met == 0 and 5 or met)
  if place == "" and not isOwn(mon, session) then return { "Obtained in a trade." } end
  local verb = hatched and "Hatched" or "Met"
  if not isOwn(mon, session) then verb = "Probably met" end
  if place == "" then return { ("%s at %s."):format(verb, level) } end
  return { ("%s at %s, %s."):format(verb, level, place), ("%s, %s."):format(level, place), place }
end

function SummaryFacts:info(mon, menu)
  local engine, session = self.engine, menu._playerState or {}
  local number = menu.dexNumber(engine.Pokemon.speciesOf(mon), session)
  local _, nature = engine.SummaryData.nature(mon)
  return {
    number = number and ("No%03d"):format(number), types = self:typesOf(mon),
    trainer = tostring(mon.otName or mon.ot or ""), id = ("ID %05d"):format(short(mon.otId)),
    nature = nature, item = self:itemOf(mon), ribbons = engine.Ribbons.count(mon),
    ability = self:abilityOf(mon), met = self:met(mon, session),
  }
end

-- 1 for the stat its nature raises, -1 for the one it lowers.
function SummaryFacts:lean(mon, key)
  if not key then return 0 end
  local by = self.engine.SummaryData.natureStatModifier((self.engine.SummaryData.nature(mon)), key)
  return by > 1 and 1 or by < 1 and -1 or 0
end

function SummaryFacts:experience(mon)
  local pokemon = self.engine.Pokemon
  local all = self.engine.SummaryData.expProgress(mon, pokemon.growthRate(pokemon.speciesOf(mon)))
  local isTop = all.level >= TOP_LEVEL
  return { left = not isTop and all.expNeeded or nil, share = isTop and 1 or all.expProgress / all.levelTotalExp }
end

function SummaryFacts:stats(mon)
  local evs, ivs, rows, total = mon.evs or {}, mon.ivs or {}, {}, 0
  for index, stat in ipairs(STATS) do
    local ev = whole(evs[stat[2]])
    rows[index] = { name = stat[1], value = tostring(whole(mon[stat[3]])), ev = ev, iv = whole(ivs[stat[2]]),
      lean = self:lean(mon, stat[4]) }
    total = total + ev
  end
  rows[1].value = ("%d/%s"):format(whole(mon.hp), rows[1].value)
  return { rows = rows, total = total, most = self.engine.Pokemon.MAX_TOTAL_EVS, experience = self:experience(mon) }
end

function SummaryFacts:egg(mon)
  local plain, left = self.engine.RomText.plain, self.engine.SummaryData.eggCycles(mon)
  local key = left <= 5 and "now" or left <= 10 and "soon" or left <= 40 and "some" or "late"
  if mon.isBadEgg then key = "late" end
  return { found = (plain("gText_OddEggFoundByCouple"):gsub("\n", " ")), hatch = (plain(EGG[key]):gsub("\n", " ")) }
end

return SummaryFacts
