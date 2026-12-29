-- The pen of a yard (src/HomeYard.lua): who comes to it (src/PenVisitors.lua),
-- kept in the mod's save, the battle with them, the HONEY on its tree and the
-- sign at its gate.  In a yard, `pen` is:
--
--   list    whose of PenVisitors.LISTS
--   spots   { x, y } of each visitor
--   honey   { x, y } of the cells of the tree
--   sign    { x, y }
local folder = (...):gsub("[^.]+$", "")
local HomeYard = require(folder .. "HomeYard")
local OddWilds = require(folder .. "OddWilds")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")
local PenArt = require(folder .. "PenArt")
local PenVisitors = require(folder .. "PenVisitors")

--   penArrives  who came since, before the people of the yard are seen
--   penMet      which species is in a place
--   penWild     the battle with who is there
--   penLeft     after it: 1 when they are gone
--   penHoney    for how many more there is HONEY
--   penSpread   puts it
--   penSign     who may come, on a page
local HomePen = { NAMES = { "penArrives", "penMet", "penWild", "penLeft", "penHoney", "penSpread", "penSign" } }
HomePen.__index = HomePen

HomePen.HONEY_PRICE = 300
local KEY = "homePen"
local WILL_COME = "HONEY covers the trunk.\nIt will last for %s."
local LAST = { "one more POKéMON", "two more POKéMON", "three more POKéMON" }

local function away(yard, spot) return yard.key .. "_PEN_AWAY" .. spot end

-- `first`: the number of the first one.
function HomePen.addFlags(flags, yard, first)
  for spot in ipairs(yard.pen.spots) do flags[away(yard, spot)] = first + spot - 1 end
  return flags
end

-- They are the last people of the yard.
function HomePen.addPeople(people, yard)
  for spot, at in ipairs(yard.pen.spots) do
    local name = "visitor" .. spot
    people[#people + 1] = { PenArt.who(spot), at[1], at[2], "down", name = name, hidden = away(yard, spot), talk = {
      { "meet", "penMet", "penWild", spot }, { "outcome" },
      { "call", "penLeft", spot, cases = { { { "leave", name } } } },
    } }
  end
  return people
end

-- What the tree of the HONEY does, for who is not part of the ground there.
function HomePen.honey()
  local cases = {}
  for i, words in ipairs(LAST) do cases[i] = { { "say", WILL_COME:format(words) } } end
  return { { "call", "penHoney", cases = cases, no = {
    { "wallet", { "ask", "Honey runs down the hollow trunk.\nA jar hangs by a box for coins.\\p"
      .. "Spread HONEY on the tree for ¥" .. HomePen.HONEY_PRICE .. "?", yes = {
      { "ifMoney", HomePen.HONEY_PRICE, yes = { { "pay", HomePen.HONEY_PRICE }, { "call", "penSpread" },
        { "say", "It smells wonderful! Rare POKéMON\ncome twice as often, three times." } },
        no = { { "say", "You don't have enough money." } } },
    } } },
  } } }
end

-- Its sign and its tree, among those of the yard.
function HomePen.addSigns(signs, yard)
  local pen = yard.pen
  for _, at in ipairs(pen.honey) do signs[#signs + 1] = { at[1], at[2], HomePen.honey() } end
  signs[#signs + 1] = { pen.sign[1], pen.sign[2], { { "call", "penSign" } } }
  return signs
end

-- `world`: { places, isSet(flag of the story), setFlag(flag, isOn, adapters), save,
-- progress(map) as PenVisitors has it, now(), species: the engine's by name,
-- page: src/PenPage.lua }.
function HomePen.new(engine, world)
  local self = setmetatable({ engine = engine, world = world, yards = {} }, HomePen)
  for _, place in ipairs(world.places) do self.yards[place.id] = place.yard end
  return self
end

function HomePen:here() return self.yards[self.engine.Map.current] end

-- What the save has of a yard, or nothing before the first visit.
function HomePen:record(yard) return (self.world.save:get(KEY) or {})[yard.key] end

function HomePen:start(yard)
  local all = self.world.save:get(KEY) or {}
  all[yard.key] = PenVisitors.fresh()
  self.world.save:set(KEY, all)
end

-- How many of PEN 1 to 3 are bought.
function HomePen:level(yard)
  local level = 0
  while level < #PenVisitors.ODDS and self.world.isSet(HomeYard.flag(yard, "PEN" .. level + 1)) do level = level + 1 end
  return level
end

local function listOf(yard) return PenVisitors.LISTS[yard.pen.list] end

function HomePen:update(yard)
  local progress = self.world.progress(yard.home)
  PenVisitors.update(self:record(yard), PenVisitors.moment(self.world.now()), { list = listOf(yard),
    level = self:level(yard), badges = progress.badges, league = progress.league, random = math.random })
end

-- The time goes by in the other maps too.  Who the player has before them
-- does not change.
function HomePen:pass()
  for id, yard in pairs(self.yards) do
    if id ~= self.engine.Map.current and self:record(yard) then self:update(yard) end
  end
end

-- `adapters`: the engine's, which show and hide who is there by now.
function HomePen:arrive(yard, adapters)
  if not self:record(yard) then self:start(yard) end
  self:update(yard)
  for spot in ipairs(yard.pen.spots) do
    self.world.setFlag(away(yard, spot), PenVisitors.at(self:record(yard), spot) == nil, adapters)
  end
end

function HomePen:visitor(spot)
  local yard = self:here()
  local record = yard and self:record(yard)
  return record and PenVisitors.at(record, spot)
end

function HomePen:speciesAt(spot)
  local one = self:visitor(spot)
  return one and self.world.species["SPECIES_" .. one.species]
end

function HomePen:bringOut(spot)
  local one, wilds, session = self:visitor(spot), self.engine.Encounters, self.engine.Runtime.getSession()
  wilds.setWildBattle(self:speciesAt(spot), one.level, 0)
  local pending = wilds._pendingWild
  pending.ivs = {}
  for stat, value in pairs(one.ivs) do pending.ivs[stat] = value end
  if one.shiny then
    pending.personality = OddWilds.personality(tonumber(session.trainerId) or 0,
      self.engine.Pokemon.playerSecretId(session), math.random)
  end
end

-- Who was caught or beaten does not come back, nor who ran away.
local function isGone(ends, outcome)
  return outcome == ends.WON or outcome == ends.CAUGHT or outcome == ends.MON_FLED or outcome == ends.MON_TELEPORTED
end

-- What the page of the sign shows.
function HomePen:sign(yard)
  local progress, groups, dex = self.world.progress(yard.home), {}, self.engine.Runtime.getSession().dex
  for i, group in ipairs(listOf(yard)) do
    local mons = {}
    for slot, name in ipairs(group.species) do
      local species = self.world.species["SPECIES_" .. name]
      mons[slot] = { species = species, isSeen = self.engine.Dex.isSeen(dex, species) }
    end
    groups[i] = { name = group.name, isRare = not group.part, isOpen = PenVisitors.isOpen(group, progress),
      mons = mons }
  end
  return { groups = groups, chance = PenVisitors.chance(self:level(yard), self:record(yard).honey) }
end

function HomePen:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  local function get(ctx, var) return tonumber(flags.getVar(space.store, ctx, var)) end
  local function answer(ctx, value, var) flags.setVar(space.store, ctx, var or OwnCalendar.RESULT, value) end
  local function quick(act)
    return function(ctx, adapters) act(ctx, get(ctx, OwnScripts.ARGUMENT), adapters) return false end
  end
  return {
    penArrives = quick(function(_, _, adapters) self:arrive(self:here(), adapters) end),
    penMet = quick(function(ctx, spot) answer(ctx, self:speciesAt(spot), OwnScripts.GIFT) end),
    penWild = quick(function(_, spot) self:bringOut(spot) end),
    penLeft = quick(function(ctx, spot)
      local gone = isGone(self.engine.Natives.B_OUTCOME, get(ctx, OwnCalendar.RESULT))
      if gone then PenVisitors.leave(self:record(self:here()), spot) end
      answer(ctx, gone and 1 or 0)
    end),
    penHoney = quick(function(ctx) answer(ctx, self:record(self:here()).honey) end),
    penSpread = quick(function() self:record(self:here()).honey = PenVisitors.HONEY end),
    penSign = function(ctx, adapters)
      return self.engine.Natives.yieldHost(ctx, adapters, function(done)
        self.world.page:open(self:sign(self:here()), done)
      end)
    end,
  }
end

return HomePen
