-- The POKéPAD's summary without the game: what it says of a POKéMON.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local SummaryFacts = Kit.module("SummaryFacts")

local TYPES = { [157] = { 10, 10 }, [6] = { 10, 2 } }
local NAMES = { [157] = "TYPHLOSION", [6] = "CHARIZARD" }
local places = { [88] = "PALLET TOWN" }
local engine = {
  Pokemon = {
    MAX_TOTAL_EVS = 510,
    isEgg = function(mon) return mon.isEgg == true end,
    speciesOf = function(mon) return mon.species end,
    name = function(species) return NAMES[species] end,
    displayName = function(mon) return mon.nickname or NAMES[mon.species] end,
    types = function(species) return { unpack(TYPES[species]) } end,
    abilityId = function() return 66 end,
    abilityName = function(id) return "ABILITY " .. id end,
    growthRate = function() return 3 end,
  },
  SummaryData = {
    abilityDescription = function(_, name) return name .. " works." end,
    nature = function(mon) return mon.personality % 25, "NATURE" .. mon.personality % 25 end,
    natureStatModifier = function(nature, key)
      return nature == 15 and (key == "spAtk" and 1.1 or key == "atk" and 0.9) or 1
    end,
    expProgress = function(mon)
      return { level = mon.level, expNeeded = 40, expProgress = 60, levelTotalExp = 100 }
    end,
    gender = function() return "M" end,
    statusAilment = function() return 0 end,
    isShiny = function() return false end,
    eggCycles = function(mon) return mon.eggCycles end,
  },
  ItemsData = { toNumericId = tonumber, displayName = function(id) return "ITEM " .. id end },
  BallOpen = { ballIdForItem = function(item) return item end },
  LevelDisplay = { visible = function(mon) return not mon.hidden end },
  Mapsec = { name = function(sec) return places[sec] or "" end },
  Ribbons = { count = function(mon) return mon.ribbons or 0 end },
  RomText = { plain = function(key) return key .. "\nend" end },
  Runtime = {},
}
local facts = SummaryFacts.new(engine)
local ash = { name = "ASH", trainerId = 65536 + 7 }
local menu = { _playerState = ash, dexNumber = function(species) return species == 157 and 157 or nil end }

local function mon(changes)
  local out = { species = 157, level = 42, personality = 40, otName = "ASH", otId = 7, metLevel = 5, metLocation = 88,
    hp = 100, maxHp = 119, attack = 75, defense = 73, spAtk = 104, spDef = 83, speed = 97, pokeball = 4,
    evs = { hp = 6, spa = 252, spe = 248 }, ivs = { hp = 31, atk = 12 } }
  for key, value in pairs(changes or {}) do out[key] = value end
  return out
end

local info = facts:info(mon(), menu)
t.equal(#info.types, 1, "a type is said once")
t.equal(#facts:info(mon({ species = 6 }), menu).types, 2, "or the two of them")
t.equal(info.number, "No157", "its number")
t.equal(facts:info(mon({ species = 6 }), menu).number, nil, "that not every POKéDEX has")
t.equal(info.id, "ID 00007", "the trainer's number has five digits")
t.equal(info.item, nil, "it holds nothing")
t.equal(facts:info(mon({ item = 200 }), menu).item.name, "ITEM 200", "or an item")
t.equal(info.ability.words, "ABILITY 66 works.", "its ability")
engine.abilityOut = function(it) return it.advHidden and 1001 or nil end
t.equal(facts:info(mon({ ability = 66, advHidden = true }), menu).ability.name, "ABILITY 1001", "or its hidden one")
t.equal(facts:info(mon({ ability = 66 }), menu).ability.name, "ABILITY 66", "that not every one has out")
engine.abilityOut = nil

local function met(changes) return facts:met(mon(changes), ash)[1] end
t.equal(met(), "Met at Lv5, PALLET TOWN.", "where it was met")
t.equal(met({ metLevel = 0 }), "Hatched at Lv5, PALLET TOWN.", "where it hatched")
t.equal(met({ metLocation = 999 }), "Met at Lv5.", "a place with no name")
t.equal(met({ otId = 8 }), "Probably met at Lv5, PALLET TOWN.", "somebody else's")
t.equal(met({ otName = "GARY", metLocation = 999 }), "Obtained in a trade.", "from who knows where")
t.equal(facts:met(mon(), ash)[3], "PALLET TOWN", "the shortest way is the place alone")

local stats = facts:stats(mon())
t.equal(stats.total, 506, "the EVs, all together")
t.equal(stats.rows[1].value, "100/119", "the HP it has left")
t.equal(stats.rows[2].lean, -1, "MODEST lowers ATTACK")
t.equal(stats.rows[4].lean, 1, "and raises SP. ATK")
t.equal(stats.rows[1].lean + stats.rows[6].lean, 0, "and nothing else")
t.equal(stats.rows[4].ev, 252, "each stat has its own EVs")
t.equal(stats.rows[3].iv, 0, "an IV nobody wrote is 0")
t.equal(stats.experience.left, 40, "what is left to the next level")
t.equal(stats.experience.share, 0.6, "and what is done")
t.equal(facts:stats(mon({ level = 100 })).experience.left, nil, "nothing at the top")

t.equal(facts:title(mon()), "POKéMON", "the title")
t.equal(facts:title(mon({ nickname = "BLAZE" })), "TYPHLOSION", "is its kind when it has another name")
t.equal(facts:card(mon(), menu).level, 42, "the level on the card")
t.equal(facts:card(mon({ hidden = true }), menu).level, nil, "that a way of playing may hide")
t.check(facts:card(mon({ pokerus = 0x10 }), menu).wasSick, "well again after POKéRUS")
t.check(not facts:card(mon({ pokerus = 0x12 }), menu).wasSick, "not while it has it")
t.check(not facts:card(mon(), menu).wasSick, "nor when it never had it")

local egg = mon({ isEgg = true, eggCycles = 5 })
t.equal(facts:title(egg), "POKéMON", "an EGG does not say what is in it")
t.equal(facts:card(egg, menu).level, nil, "nor its level")
t.equal(facts:egg(egg).hatch, "gText_EggAboutToHatch end", "about to hatch, on one line")
egg.eggCycles = 41
t.equal(facts:egg(egg).hatch, "gText_EggWillTakeALongTime end", "or far from it")

local PadRibbons = Kit.module("PadRibbons")
local boxed, held = mon({ ribbons = 2 }), mon({ ribbons = 1 })
local session = { party = { mon(), held }, storage = { boxes = { { mons = {} }, { mons = { [7] = boxed } } } } }
local isFighting = false
engine.Battle = { isActive = function() return isFighting end }
local own = PadRibbons.new(engine)
t.check(PadRibbons.isOwn(session, held) and PadRibbons.isOwn(session, boxed), "in the team or in a box")
t.check(own:canOpen(session, held), "RIBBONS can be seen")
t.check(not own:canOpen(session, session.party[1]), "when there are any")
t.check(not own:canOpen(session, mon({ ribbons = 1 })), "and it is the player's")
isFighting = true
t.check(not own:canOpen(session, held), "not in a battle")

-- Its moves ---------------------------------------------------------------
local SummaryMoves = Kit.module("SummaryMoves")
local MOVES = {
  [53] = { name = "FLAMETHROWER", type = 10, power = 95, accuracy = 100, pp = 15 },
  [14] = { name = "SWORDS DANCE", type = 0, power = 0, accuracy = 0, pp = 30 },
  [49] = { name = "SONICBOOM", type = 0, power = 1, accuracy = 90, pp = 20 },
  [400] = { name = "A NEW ONE", type = 18, power = 60, accuracy = 100, pp = 10 },
}
engine.Pokemon.battleMove = function(id) return MOVES[id] end
engine.Pokemon.moveName = function(id) return MOVES[id].name end
engine.Pokemon.battleMoveId = function(name) return name == "FLAMETHROWER" and 53 or nil end
engine.SummaryData.moveDescription = function(_, name) return name .. "\nhits." end
engine.SummaryData.contestEffectDescription = function(effect) return effect.words end
engine.Kit = { loadLua = function()
  return { moves = { [53] = { effect = 1, category = 1 }, [14] = { effect = 2, category = 0 } },
    effects = { { appeal = 40, jam = 0, words = "Very\nappealing." }, { appeal = 10, jam = 255, words = "Odd." } } }
end }
local said = SummaryMoves.new(engine, { of = function(_, id) return id == 53 and "special" or nil end })
local fighter = { moves = { { id = 53, pp = 3 }, 14, [4] = "FLAMETHROWER" }, pp = { 3, 7 }, maxPp = { 24, 30 } }
local list = said:list(fighter)
t.equal(list[1].name, "FLAMETHROWER", "a move by its number")
t.equal(list[1].points .. "/" .. list[1].most, "3/24", "with the PP it has, and those a PP UP gave")
t.equal(list[2].points, 7, "or the PP written apart")
t.equal(list[3], nil, "an empty place")
t.equal(list[4].id, 53, "a move by its name")
t.equal(list[4].points, 15, "whole, with no PP written")
t.equal(list[1].category, "special", "what Advance Split says of it")
t.equal(list[2].category, nil, "or nothing")
t.equal(list[1].words, "FLAMETHROWER hits.", "its words on one line")
t.equal(list[1].type, 10, "its type")
local fairy = said:list(fighter, 400)[SummaryMoves.NEW]
t.equal(fairy.type, 18, "and another mod's, whose number is COOL's on the sheet")
t.equal(fairy.badge, nil, "is not taken for a contest's category")
t.equal(list[1].power .. " " .. list[1].accuracy, "95 100", "its numbers")
t.equal(list[2].power .. " " .. list[2].accuracy, "--- ---", "that not all have")
t.equal(said:move(49).power, "---", "nor do those with a damage of their own")
t.equal(said:list(fighter, 49)[SummaryMoves.NEW].name, "SONICBOOM", "the one it could learn is the fifth")
t.equal(#said:list({}), 0, "and one with none has none")

local shown = said:list(fighter, 400, true)
t.equal(shown[1].badge, 19, "in a contest, its category is on the badge")
t.equal(shown[1].type, nil, "in place of its type")
t.equal(shown[1].appeal .. " " .. shown[1].jam, "4 0", "and its hearts")
t.equal(shown[2].jam, 0, "none is none")
t.equal(shown[SummaryMoves.NEW].badge, nil, "another mod's says nothing of contests")
t.equal(shown[SummaryMoves.NEW].appeal, 0, "and has no hearts")

t.equal(SummaryMoves.worry({ points = 0, most = 20 }), "none", "no PP left")
t.equal(SummaryMoves.worry({ points = 5, most = 20 }), "few", "a quarter of them")
t.equal(SummaryMoves.worry({ points = 6, most = 20 }), nil, "enough")

t.finish()
