-- FRESH START without the game: the limits, who is left out of a battle, what
-- one may still win, and what is said.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()

local isOn, hasSailed = true, true
local function region(id, game, badges)
  local out = { id = id, name = id:upper(), game = game, count = badges, won = false }
  function out.badges() return out.count end
  function out.league() return out.won end
  function out.trainer(name) return name end
  return out
end
local hoenn, kanto = region("hoenn", "emerald", 0), region("kanto", "firered", 3)
local rows = { hoenn, kanto }
local ACES = { TRAINER_ROXANNE_1 = 15, TRAINER_BRAWLY_1 = 19, TRAINER_WALLACE = 58, TRAINER_LEADER_ERIKA = 29 }
local session, calls, shown = { party = {} }, {}, nil
local engine = {
  Space = { store = {}, returnToField = function() end },
  Runtime = { getSession = function() return session end }, Safari = { isActive = function() return false end },
  Trainers = { get = function(id) return { party = { { level = 3 }, { level = ACES[id] } } } end,
    foeFromId = function() return calls.count() end },
  Flags = { countBadges = function() return 11 end },
  Natives = { outcome_to_code = function() return 2 end },
  Message = { show = function(text, opts) shown = text opts.done() end },
  Fade = { MODE = { TO_BLACK = 1 }, begin = function(_, _, done) done() end },
  Field = { respawnAtHeal = function() calls.respawned = true end },
  BattleBridge = { start = function(_, _, _, opts) calls.started = opts return true end },
  Party = { PLAYER_HAS_ONE_MON = 1, PLAYER_HAS_ONE_USABLE_MON = 2,
    healAll = function() calls.healed = true end, monsStateToDoubles = function(team) return #team end },
  Encounters = { onStep = function() return "wild" end },
  TrainerSight = { blockedByDoubles = function() return false end },
  PartyMenu = { show = function(_, _, opts) calls.menu = opts end }, RomText = { box = function(key) return key end },
  ItemUse = { useRareCandy = function() return true end },
  Pokemon = { isEgg = function(mon) return mon.isEgg == true end },
}
engine.Experience = {
  apply = function(_, amount) return amount end, syncExpToLevel = function() end, growthRate = function() return 1 end,
  expForLevel = function(_, level) return level * 100 end,
  awardFoe = function(mon, amount) return engine.Experience.apply(mon, amount) end,
}
calls.count = function() return engine.Flags.countBadges() end
local Limit = Kit.module("LevelLimit")
local limit = Limit.new(engine, { list = function() return rows end }, function() return isOn end,
  function() return hasSailed end)
Kit.module("RegionLock").new(engine, limit):install()

-- The limit.
t.equal(limit:now(), 20, "Roxanne's 15 and five more")
hoenn.count = 1
t.equal(limit:now(), 24, "a badge raises it")
hoenn.count = 8
t.equal(limit:now(), 63, "eight: the CHAMPION's")
hoenn.won = true
t.equal(limit:now(), nil, "none once the League is won")
hoenn.won, hoenn.count, rows = false, 0, { kanto, hoenn }
t.equal(limit:now(), 34, "in Kanto it goes by Kanto's badges")
rows, hasSailed = { hoenn, kanto }, false
t.equal(limit:now(), nil, "none before the first trip")
t.equal(limit:of(kanto), 34, "but the captain can tell")
hasSailed, isOn = true, false
t.equal(limit:now(), nil, "nor turned off")
isOn = true
rows = { { id = "far", league = function() return false end, badges = function() return 0 end,
  aces = function() return { 9 } end } }
t.equal(limit:now(), 14, "a region with levels of its own")
rows = { hoenn, kanto }

-- Who is in the battle.
local function mon(level, hp) return { level = level, hp = hp or 10, exp = level * 100 } end
local function start(opts, foe)
  calls = { count = calls.count }
  return engine.BattleBridge.start(nil, nil, foe, opts)
end
local BIG, FIT, SMALL, EGG = mon(40), mon(20), mon(5), { isEgg = true, level = 5, hp = 10 }
session.party = { BIG, FIT, EGG, SMALL }
t.check(start({}), "it starts")
t.equal(table.concat(calls.started.playerPartyIndices, " "), "2 3 4", "without the one over the limit")
start({ link = true })
t.equal(calls.started.playerPartyIndices, nil, "a link battle is left alone")
start({}, { frontier = true })
t.equal(calls.started.playerPartyIndices, nil, "and the Frontier's")
t.equal(engine.Party.monsStateToDoubles(session.party), 3, "nor does it count for two against two")
t.equal(engine.Party.monsStateToDoubles({ BIG }), 1, "somebody else's team does")
session.party = { BIG, FIT }
t.equal(engine.Party.monsStateToDoubles(session.party), 2, "one of two is of use")
engine.PartyMenu.show(nil, nil, { mode = "choose_multi" })
t.check(not calls.menu.eligible(1, BIG) and calls.menu.eligible(2, FIT) and not calls.menu.eligible(3, EGG),
  "beside STEVEN")
session.party = { FIT, SMALL }
start({})
t.equal(calls.started.playerPartyIndices, nil, "a team that fits is not touched")

-- Nobody.
session.party = { BIG, EGG }
t.check(limit:leavesNobody(session.party), "an EGG does not battle")
t.equal(engine.Encounters.onStep(), nil, "no wild ones")
t.check(engine.TrainerSight.blockedByDoubles(), "and no trainer sees the player")
t.check(not start({}) and not calls.started, "a wild one that would come does not")
local ended
t.check(start({ done = function(how) ended = how end }), "one of a scene is answered")
t.check(ended == "lose" and calls.respawned and not calls.started and shown:find("is 20", 1, true), "it is lost")
start({ noWhiteout = true, done = function() end })
t.check(calls.healed and not calls.respawned, "one that costs nothing only heals")
session.party = { BIG, mon(5, 0) }
t.check(limit:leavesNobody(session.party), "nor one that fainted")
session.party = { mon(5, 0) }
t.check(not limit:leavesNobody(session.party), "with nobody locked it is the game's business")

-- Growing.
local grown = { level = 19, exp = 1950 }
t.equal(engine.Experience.awardFoe(grown, 900), 50, "up to the first point of the limit")
t.equal(engine.Experience.awardFoe(FIT, 900), 0, "and no more")
t.equal(engine.Experience.apply(FIT, 900), 900, "the DAY-CARE's is not touched")
t.check(engine.ItemUse.useRareCandy(nil, grown) and not engine.ItemUse.useRareCandy(nil, FIT), "nor RARE CANDIES")

-- What other mods are told.
local reference = function() return 77 end
local levels = { reference = reference }
function levels.apply(foe, opts)
  if foe.fails then error("no team") end
  return levels.reference("party", opts.scaling)
end
local foes = Kit.module("LockedFoes").new(engine, limit)
foes:install(function(id) return id == "adv_scaling" and { exports = { TrainerLevels = levels } } end)
local scaling = { BOSS_MARGIN = 2, referenceOf = function(team)
  local best = 0
  for _, each in ipairs(team) do best = math.max(best, each.level) end
  return best
end }
session.party = { BIG, mon(12), EGG }
t.equal(levels.reference("boxes", scaling), 12, "Advance Scaling looks at who can battle")
session.party = { FIT }
t.equal(levels.reference("party", scaling), 20, "all of their level, also past the next LEADER's")
local bosses = { isBoss = function(_, id) return id == 1 end }
local function raised(foe) return levels.apply(foe, { bosses = bosses, scaling = scaling }) end
t.equal(raised({ trainerId = 1 }) + scaling.BOSS_MARGIN, 20, "a boss keeps up as far as the limit")
t.equal(raised({ trainerId = 2 }), 20, "and the others go by all of the player's level")
t.check(not pcall(raised, { trainerId = 1, fails = true }), "an error is still one")
t.equal(levels.reference("party", scaling), 20, "and leaves no boss behind")
session.party = { mon(17) }
t.equal(raised({ trainerId = 1 }), 17, "a boss is no higher than who comes asks for")
t.equal(engine.Trainers.foeFromId(1), 0, "a team is trained by the region's badges")
t.equal(engine.Flags.countBadges(), 11, "everybody else counts all")
isOn = false
t.equal(levels.reference("party", scaling) + engine.Trainers.foeFromId(1), 88, "and off, as always")
isOn = true

-- What is said.
local Notice = Kit.module("LimitNotice")
local W, kept = Notice.WORDS, {}
local arrival = W.arrives:format("HOENN", 20) .. "\\p" .. W.byBadge
t.equal(Notice.news(hoenn, 20, nil), arrival, "on arriving")
t.equal(Notice.news(hoenn, 24, "hoenn:20"), W.rises:format("HOENN", 24), "a badge")
t.equal(Notice.news(hoenn, 20, "kanto:34"), arrival, "from another region")
t.equal(Notice.news(hoenn, nil, "hoenn:63"), W.ends:format("HOENN"), "the League")
t.equal(Notice.news(hoenn, nil, "kanto:34"), nil, "coming back later, nothing")
local notice = Notice.new(engine, limit, { get = function(_, key) return kept[key] end,
  set = function(_, key, value) kept[key] = value end })
session.party = { BIG, FIT }
t.equal(notice:due(), arrival .. "\\p" .. W.one, "with who is locked")
t.equal(notice:due(), nil, "once")
session.party = { BIG }
t.equal(notice:due(), W.all:format(20), "and when nobody is left")
t.equal(notice:due(), nil, "once too")
isOn = false
t.equal(notice:due(), nil, "off")
isOn = true
t.check(notice:due():find("is 20", 1, true), "and on again, it is news")
t.check(notice:foretell(kanto):find(W.noneThere, 1, true), "the captain, of one of 40 in Kanto")
session.party = { FIT }
t.check(notice:foretell(kanto):find(W.allThere, 1, true), "and of one of 20")
kanto.won = true
t.equal(notice:foretell(kanto), nil, "nothing of a region that was won")
-- The jingle: only when the limit goes up or ends.
local function hasJingle(...) return (select(2, Notice.news(...))) end
t.equal(hasJingle(hoenn, 24, "hoenn:20"), true, "a badge has a jingle")
t.equal(hasJingle(hoenn, nil, "hoenn:63"), true, "the League too")
t.equal(hasJingle(hoenn, 20, nil), false, "arriving does not")
t.equal(hasJingle(hoenn, 24, "kanto:20"), false, "nor does a higher one of another region")
t.equal(hasJingle(hoenn, nil, "hoenn:free"), false, "nor does what is over")
kanto.won, kept.limitTold, session.party = false, "hoenn:15", { BIG }
local _, isUnlocked = notice:due()
t.equal(isUnlocked, true, "also with somebody locked")
local played = {}
session.party = { FIT }
engine.Audio = { playFanfare = function(name) played[#played + 1] = name end }
notice:event("up", true).run(function() end)
notice:event("here", false).run(function() end)
t.equal(table.concat(played, " "), "MUS_OBTAIN_SYMBOL", "it is played once")
for name, words in pairs(W) do Kit.fits(t, words:gsub("%%s", "HOENN"), name) end

t.finish()
