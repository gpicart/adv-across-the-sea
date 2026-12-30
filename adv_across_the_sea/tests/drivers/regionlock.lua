-- FRESH START played: the captain's words, the first trip with a team that is
-- far ahead, the notice and the BOXES, the team, battles with those who fit
-- and with nobody, growing up to the limit, the badges that raise it and the
-- League that ends it, and going back.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/regionlock.lua
--
-- With `../adv-challenge/adv_scaling` as one more argument its options are on
-- too, and with adv_difficulty it counts the badges the teams are trained by.
-- PART=<name> plays one of PARTS after the arrival.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Story = require("tests.drivers.em_story_util")

local CAPTAIN = 101
local TEAM = {
  { "SPECIES_CHARIZARD", 33, { "MOVE_FLAMETHROWER", "MOVE_WING_ATTACK", "MOVE_CUT", "MOVE_STRENGTH" } },
  { "SPECIES_NIDOKING", 31, { "MOVE_THRASH", "MOVE_DOUBLE_KICK" } },
  { "SPECIES_BUTTERFREE", 28, { "MOVE_CONFUSION", "MOVE_SLEEP_POWDER" } },
  { "SPECIES_RATICATE", 20, { "MOVE_HYPER_FANG", "MOVE_QUICK_ATTACK" } },
  { "SPECIES_PIDGEOTTO", 27, { "MOVE_FLY", "MOVE_GUST" } },
  { "SPECIES_ODDISH", 9, { "MOVE_ABSORB", "MOVE_ACID" } },
}
local SPLASH = 150
local ZIGZAGOON = 288 -- the engine's number
local Trainers, PartyMenu, Boxes

local function region(id)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == id then return row end
  end
end

local function badges(id, count)
  for number = 1, 8 do region(id).setBadge(number, number <= count) end
end

local function team() return Kit.session().party end

local function turn(key, to)
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do
    if row.id == "adv_across_the_sea." .. key then
      if row.value(ctx) ~= to then row.step(ctx, 1) end
      return equal(row.value(ctx), to, key)
    end
  end
  check(false, "OPTIONS has " .. key)
end

local function hasRow(key)
  for _, row in ipairs(require("src.ui.game3.option_rows").build({ game = Kit.game,
    options = Kit.session().options })) do
    if row.id == "adv_across_the_sea." .. key then return true end
  end
  return false
end

-- Everything that is said, also while Kit.go is on its way.
local told = {}
local function wasTold(words)
  for _, line in ipairs(told) do
    if line:gsub("%s+", " "):find(words, 1, true) then return true end
  end
  return false
end

local function listen()
  local show = M.Message.show
  function M.Message.show(text, ...)
    told[#told + 1] = tostring(text)
    return show(text, ...)
  end
end

-- The jingles, by number; one that the game has not would be another's.
local Audio = require("src.core.game3.audio")
local JINGLE = Audio.resolveSong("MUS_OBTAIN_SYMBOL")
local played = {}
local function hearJingles()
  local play = Audio.playFanfare
  function Audio.playFanfare(id, ...)
    played[#played + 1] = Audio.resolveSong(id) or id
    return play(id, ...)
  end
end

local function jingles()
  local count = 0
  for _, id in ipairs(played) do count = count + (id == JINGLE and 1 or 0) end
  played = {}
  return count
end

local function setup()
  listen()
  hearJingles()
  check(JINGLE and Audio._pack.index.fanfares[JINGLE], "the game has the jingle")
  Trainers, PartyMenu = require("src.core.game3.scripting.trainers"), require("src.ui.game3.party_menu")
  Boxes = require("src.ui.game3.box_storage_ui")
  for _, row in ipairs(TEAM) do Story.giveMon(row[1], row[2], row[3]) end
  Kit.setFlag(0x860)
  Kit.setFlag(0x861)
  local kanto = region("kanto")
  M.Space.store.vars[kanto.var("VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB")] = 6
  badges("kanto", 3)
  Kit.go("FR_VERMILION_CITY", 34, 30, "right")
end

local function limits()
  local Limit = require("mods.adv_across_the_sea.src.LevelLimit")
  local engine = { Trainers = Trainers, Space = M.Space }
  for _, id in ipairs({ "kanto", "hoenn" }) do
    local row, said = region(id), {}
    local one = Limit.new(engine, {}, function() return true end)
    for _, ace in ipairs(one:aces(row)) do said[#said + 1] = ace + Limit.MARGIN end
    check(#said == 9 and said[1] < 21 and said[9] > 60, id .. ": " .. table.concat(said, " "))
  end
end

-- Presses through what is said; `answer(list)` says what to do in a list.
local function settle(shots, isDone)
  local taken = {}
  for _ = 1, 900 do
    local words = M.Message.isOpen() and M.Message.currentPage() or ""
    for find, name in pairs(shots or {}) do
      if not taken[name] and words:gsub("%s+", " "):find(find, 1, true) and M.Message.isWaiting() then
        taken[name] = true
        U.wait(8)
        Kit.shot("regionlock-" .. name)
      end
    end
    if isDone() then return end
    Kit.tap("a", 6)
  end
  check(false, "it never ends")
end

-- Off, and on before the first trip: nothing is locked.
local function before()
  equal(hasRow("levels"), Kit.game.mods.exports.adv_scaling == nil, "LEVELS is there without Advance Scaling")
  turn("regionLock", "ON")
  check(not hasRow("levels"), "and with the lock on it has no use")
  U.wait(120)
  check(not Kit.busy() and #told == 0, "no notice before the first trip")
end

local function captain()
  Story.talkTo(Kit.game, Story.object(CAPTAIN))
  Kit.press("a", M.Boxes.isOpen, 60)
  Kit.tap("a", 4)
  settle({ ["can't battle there"] = "1-captain", ["in your team are over it"] = "2-captain-count" },
    function() return M.Map.current == "EM_ROUTE104" end)
  check(wasTold("The maximum level in HOENN is 20"), "the captain says the limit")
  check(wasTold("4 in your team are over it"), "and how many are over it")
  Kit.waitFor(function() return M.Map.current == "EM_ROUTE104" and not M.Warp._busy end, 3000)
  equal(M.Map.current, "EM_ROUTE104", "the boat arrives")
end

-- The professor and the first one there, and then the notice.
local function arrive()
  for _ = 1, 1500 do
    if wasTold("Each BADGE you win here raises it") then break end
    Kit.tap("a", 6)
  end
  check(wasTold("The maximum level in HOENN is 20. POKéMON over it can't battle here"), "the notice of the region")
  Kit.waitFor(M.Message.isWaiting)
  Kit.shot("regionlock-3-notice")
  Kit.press("a", function() return M.Message.currentPage():find("raises it") end, 30)
  Kit.waitFor(M.Message.isWaiting)
  Kit.shot("regionlock-3b-notice-badges")
  Kit.press("a", function() return M.Message.currentPage():find("in your team") end, 30)
  Kit.waitFor(M.Message.isWaiting)
  Kit.shot("regionlock-4-notice-count")
  Kit.press("a", M.Boxes.isOpen, 30)
  U.wait(20)
  Kit.shot("regionlock-5-notice-boxes")
  Kit.tap("a", 60)
  check(Boxes.open, "YES opens the BOXES")
  Kit.shot("regionlock-6-boxes")
  Kit.tap("down", 6)
  Kit.press("down", function() return Boxes.mode == "party_drawer" end, 8)
  U.wait(20)
  Kit.shot("regionlock-7-boxes-team")
  Kit.press("b", function() return not Boxes.open end, 20)
  U.wait(60)
  check(not Kit.busy(), "and the player walks")
end

local function openTeam()
  PartyMenu.show(team(), nil, { session = Kit.session(), bag = Kit.session().bag })
  U.wait(30)
end

local function closeTeam() Kit.press("b", function() return not PartyMenu.open end, 8) U.wait(6) end

local function screens()
  openTeam()
  Kit.shot("regionlock-8-team")
  Kit.press("down", function() return PartyMenu.cursor == 4 end, 8)
  Kit.shot("regionlock-9-team-fits")
  closeTeam()
  turn("screens", "CLASSIC")
  openTeam()
  Kit.shot("regionlock-10-team-classic")
  closeTeam()
  turn("screens", "POKéPAD")
end

local function levelsOf(party)
  local out = {}
  for i, mon in ipairs(party) do out[i] = mon.level end
  return table.concat(out, " ")
end

local function startBattle(foe, opts)
  opts = opts or {}
  local how
  opts.done = function(result) how = result end
  local started = opts.wild and M.Bridge.startWild(M.Runtime._mod, Kit.game, foe, opts)
    or M.Bridge.start(M.Runtime._mod, Kit.game, foe, opts)
  check(started, "it starts")
  return function() return how end
end

local function endBattle()
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
end

-- With those who fit; what they win gets to the right one.
local function battles()
  local all = levelsOf(team())
  startBattle({ species = ZIGZAGOON, level = 4 }, { wild = true })
  Kit.waitFor(M.Battle.isActive)
  U.wait(500)
  local fighting = M.Battle.getState().playerParty
  equal(levelsOf(fighting), "20 9", "only those up to the limit are in the battle")
  Kit.shot("regionlock-11-battle")
  fighting[2].hp = 3
  endBattle()
  equal(team()[6].hp, 3, "what happens to one stays with that one")
  equal(levelsOf(team()), all, "and nobody else changes")
  M.Party.healAll(team())
end

local function growing()
  local Experience, ItemUse = require("src.core.game3.battle.experience"), require("src.core.game3.item_use")
  local cat = team()[4]
  local st = { wild = true, playerParty = { cat, team()[6] }, session = Kit.session() }
  for _ = 1, 9 do
    Experience.awardFoe(st, { species = 242, level = 100, participants = { [1] = true, [2] = true } }, {})
  end
  equal(cat.level, 20, "at the limit nobody grows")
  equal(team()[6].level, 20, "and others stop there")
  local exp = Kit.game.mods.exports.adv_exp
  if exp then -- whoever stays out gets EXP. too, and no more
    exp.setOption("expShare", "gen6")
    st.playerParty = team()
    st.playerParty[6].level, st.playerParty[6].exp = 9, nil
    local were = levelsOf(team())
    for _ = 1, 9 do Experience.awardFoe(st, { species = 242, level = 100, participants = { [4] = true } }, {}) end
    equal(levelsOf(team()), were:gsub(" 9$", " 20"), "with EXP SHARE, the same")
  end
  local ok = ItemUse.useRareCandy(Kit.session(), cat)
  check(not ok, "a RARE CANDY has no effect")
end

-- A battle by the buttons: the one that wins it grows, evolves and is still
-- the last of the team, behind the locked ones.
local function evolving()
  local Experience, Pokemon = require("src.core.game3.battle.experience"), require("src.core.game3.pokemon")
  local party = team()
  local kept = { party[4], party[6] }
  table.remove(party, 6)
  table.remove(party, 4)
  Story.giveMon("SPECIES_ZIGZAGOON", 19, { "MOVE_HEADBUTT" })
  local place = #party
  local mon = party[place]
  mon.exp = Experience.expForLevel(mon, 20) - 1
  startBattle({ species = ZIGZAGOON, level = 5 }, { wild = true })
  Kit.waitFor(M.Battle.isActive)
  Kit.press("a", function() return not M.Battle.isActive() end, 400)
  local grown = Kit.waitFor(function()
    if U.frame() % 12 == 0 then Kit.tap("a", 2) end
    return team()[place].species ~= ZIGZAGOON and not Kit.busy()
  end, 3000)
  check(grown, "it evolved")
  equal(Pokemon.keyName(team()[place].species) .. " " .. levelsOf(party), "LINOONE 33 31 28 27 20",
    "the right one, up to the limit")
  Kit.finish()
  table.remove(party)
  table.insert(party, 4, kept[1])
  party[#party + 1] = kept[2]
end

-- A trainer who sees the player, and a battle lost by the buttons while the
-- locked ones are well.
local function losing()
  team()[4].hp, team()[4].moves = 1, { SPLASH }
  team()[6].hp = 0
  Kit.go("EM_ROUTE102", 33, 17) -- where one looks
  if not check(Kit.press("a", M.Battle.isActive, 200), "a trainer sees the player") then return end
  equal(#M.Battle.getState().playerParty, 2, "and battles with who fits")
  Kit.press("a", function() return not M.Battle.isActive() end, 900)
  U.wait(120)
  Kit.finish()
  check(M.Map.current ~= "EM_ROUTE102", "without them the battle is lost: " .. Kit.where())
  check(team()[4].hp > 1 and #team() == 6, "and the player rests with the whole team")
end

local function doubles()
  equal(M.Party.monsStateToDoubles(team()), M.Party.PLAYER_HAS_TWO_USABLE_MONS, "two fit: two against two")
  local foe = Trainers.foeFromId(region("hoenn").trainer("TRAINER_GINA_AND_MIA_1"))
  startBattle(foe, { double = true, trainerId = foe.trainerId })
  Kit.waitFor(M.Battle.isActive)
  U.wait(700)
  equal(levelsOf(M.Battle.getState().playerParty), "20 20", "both are in it")
  Kit.shot("regionlock-12-double")
  endBattle()
  local one = team()[4]
  one.level = 21
  equal(M.Party.monsStateToDoubles(team()), M.Party.PLAYER_HAS_ONE_USABLE_MON, "with one, there is not")
  one.level = 20
end

local function nobody()
  local kept = {}
  for i = #team(), 1, -1 do
    if team()[i].level <= 20 then kept[#kept + 1] = table.remove(team(), i) end
  end
  U.wait(60)
  check(wasTold("Nobody in your team can battle here"), "left with nobody, the game says so")
  Kit.finish()
  local Encounters, Sight = require("src.core.game3.encounters"), require("src.core.game3.trainer_sight")
  Kit.go("EM_ROUTE102", 25, 14)
  local found = 0
  for _ = 1, 400 do found = found + (Encounters.onStep("EM_ROUTE102", "land", {}) and 1 or 0) end
  equal(found, 0, "no wild one in 400 steps of grass")
  check(Sight.blockedByDoubles({}), "no trainer sees the player")
  local money = Kit.session().money
  local how = startBattle(Trainers.foeFromId(region("hoenn").trainer("TRAINER_CALVIN_1")), {})
  Kit.waitFor(M.Message.isWaiting)
  Kit.shot("regionlock-13-nobody")
  Kit.press("a", function() return how() end, 60)
  U.wait(90)
  Kit.finish()
  equal(how(), "lose", "one of a scene is lost without a fight")
  check(M.Map.current ~= "EM_ROUTE102", "and the player is where they rest: " .. Kit.where())
  equal(Kit.session().money, money, "with the money")
  for i = #kept, 1, -1 do team()[#team() + 1] = kept[i] end
end

local function rises()
  told, played = {}, {}
  badges("hoenn", 1)
  U.wait(60)
  check(wasTold("in HOENN is 24 now"), "a BADGE raises it")
  equal(jingles(), 1, "with its jingle")
  Kit.waitFor(M.Message.isWaiting)
  Kit.shot("regionlock-14-rises")
  Kit.finish()
end

-- Back in Kanto its three BADGES count, and the team fits.
local function back()
  told, played = {}, {}
  Kit.go("FR_VERMILION_CITY", 34, 28)
  U.wait(60)
  check(wasTold("The maximum level in KANTO is 34"), "Kanto has its own")
  equal(jingles(), 0, "without a jingle")
  check(not wasTold("in your team"), "where all of them fit")
  Kit.finish()
  openTeam()
  Kit.shot("regionlock-15-kanto-team")
  closeTeam()
end

local function champion()
  told = {}
  Kit.go("EM_PETALBURG_CITY", 20, 17)
  U.wait(60)
  Kit.finish()
  told, played = {}, {}
  badges("hoenn", 8)
  Kit.setFlag(region("hoenn").flag("FLAG_SYS_GAME_CLEAR"))
  U.wait(60)
  check(wasTold("You are the CHAMPION of HOENN"), "the League ends it")
  equal(jingles(), 1, "with the jingle")
  Kit.finish()
  openTeam()
  Kit.shot("regionlock-16-champion")
  closeTeam()
  Kit.setFlag(region("hoenn").flag("FLAG_SYS_GAME_CLEAR"), false)
  badges("hoenn", 1)
  Kit.finish()
end

-- Johto, read from no game, has its LEADERS' levels too.
local function johto()
  played = {}
  local Johto = require("mods.adv_across_the_sea.src.Johto")
  local badge = Johto.flags + Johto.story.flags.ZEPHYR_BADGE
  told = {}
  Kit.go("JO_NEW_BARK_TOWN", 30, 17)
  U.wait(60)
  check(wasTold("The maximum level in JOHTO is 19"), "Johto's limit, FALKNER's 14 and five more")
  Kit.finish()
  openTeam()
  Kit.shot("regionlock-18-johto-team")
  closeTeam()
  told = {}
  Kit.setFlag(badge)
  U.wait(60)
  check(wasTold("in JOHTO is 24 now"), "it rises with the ZEPHYRBADGE")
  equal(jingles(), 1, "with the jingle, and arriving had none")
  Kit.finish()
  Kit.setFlag(badge, false)
end

-- How much the first LEADER's team is trained.
local function trainingOf(id)
  local sum = 0
  for _, mon in ipairs(Trainers.foeFromId(id).party) do
    for _, points in pairs(mon.evs or {}) do sum = sum + (tonumber(points) or 0) end
  end
  return sum
end

-- Advance Difficulty goes by the badges of the region alone.
local function training(id)
  local difficulty = Kit.game.mods.exports.adv_difficulty
  if not difficulty then return end
  difficulty.setOption("difficulty", "hard")
  local locked = trainingOf(id)
  turn("regionLock", "OFF")
  local free = trainingOf(id)
  turn("regionLock", "ON")
  check(locked < free, ("trained less than by all the badges: %d, %d"):format(locked, free))
end

-- With a team at the limit, the LEADER is at it too.
local function leaderKeepsUp(id)
  local was = {}
  for i, mon in ipairs(team()) do was[i], mon.level = mon.level, 20 end
  local best = 0
  for _, mon in ipairs(Trainers.foeFromId(id).party) do best = math.max(best, mon.level) end
  for i, mon in ipairs(team()) do mon.level = was[i] end
  equal(best, 20, "ROXANNE keeps up as far as the limit")
end

-- The first LEADER is as the game made her, or a little over who can battle.
local function foes()
  U.wait(60)
  Kit.finish()
  local id = region("hoenn").trainer("TRAINER_ROXANNE_1")
  badges("hoenn", 0)
  U.wait(60)
  Kit.finish()
  local best = 0
  for _, mon in ipairs(Trainers.foeFromId(id).party) do best = math.max(best, mon.level) end
  local scaling = Kit.game.mods.exports.adv_scaling
  if scaling then
    scaling.setOption("levelScaling", "all")
    scaling.setOption("wildScaling", "on")
    scaling.setOption("scaleFrom", "boxes")
    best = 0
    for _, mon in ipairs(Trainers.foeFromId(id).party) do best = math.max(best, mon.level) end
    check(best >= 15 and best <= 20, "ROXANNE with Advance Scaling: her 15, and the limit at most: " .. best)
    leaderKeepsUp(id)
  else
    equal(best, 15, "ROXANNE is as the game made her")
  end
  training(id)
  turn("regionLock", "OFF")
  best = 0
  for _, mon in ipairs(Trainers.foeFromId(id).party) do best = math.max(best, mon.level) end
  check(best >= 29, "without the lock she keeps up with who comes: " .. best)
  U.wait(60)
  openTeam()
  Kit.shot("regionlock-17-off")
  closeTeam()
end

local function saved()
  turn("regionLock", "ON")
  U.wait(60)
  Kit.finish()
  told = {}
  Kit.saveAndContinue()
  U.wait(120)
  U.wait(60)
  check(not wasTold("Each BADGE you win here raises it"), "after CONTINUE it is not said again")
end

local PARTS = { screens = screens, battles = battles, growing = growing, evolving = evolving, losing = losing,
  doubles = doubles, nobody = nobody,
  rises = rises, back = back, champion = champion, foes = foes, saved = saved,
  johto = Kit.inJohto(johto) }
local ORDER = { "screens", "battles", "growing", "evolving", "losing", "doubles",
  "nobody", "rises", "back", "champion", "foes", "saved", "johto" }
local parts = { setup, limits, before, captain, arrive }
for _, name in ipairs(ORDER) do
  if (os.getenv("PART") or name) == name then parts[#parts + 1] = PARTS[name] end
end

return Kit.run("regionlock", parts)
