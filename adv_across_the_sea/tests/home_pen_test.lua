-- The pen of a house's yard: who comes to it and when, what is rare, how one
-- leaves, its sign and its HONEY.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local HomePen, Homes = Kit.module("HomePen"), Kit.module("Homes")
local OwnEvents, OwnScripts = Kit.module("OwnEvents"), Kit.module("OwnScripts")
local MapGrid, PenArt = Kit.module("MapGrid"), Kit.module("PenArt")
local OwnCalendar, PenPage = Kit.module("OwnCalendar"), Kit.module("PenPage")
local PenVisitors = Kit.module("PenVisitors")
local HoneyPage, PenHoney = Kit.module("HoneyPage"), Kit.module("PenHoney")
local place = Homes.places[2]
local yard, species, list = place.yard, emerald.species.byName, PenVisitors.LISTS.kanto

-- The lists.
local seen = {}
for _, group in ipairs(list) do
  for _, name in ipairs(group.species) do
    t.check(species["SPECIES_" .. name] and not seen[name], name .. " exists, and is in one group")
    seen[name] = group
  end
end

-- When they come.
local function at(yday, hour) return PenVisitors.moment({ year = 2026, yday = yday, hour = hour }) end
t.equal(at(9, 5).part .. at(9, 12).part .. at(9, 20).part .. at(9, 2).part, "1233", "the parts of a day")
t.equal(at(9, 2).day, at(8, 23).day, "after midnight it is still the night before")
local state = { list = list, level = 0, badges = 0, league = false, random = math.random }
local function after(first, second)
  local record = PenVisitors.fresh()
  PenVisitors.update(record, first, state)
  local before = record.count
  PenVisitors.update(record, second, state)
  return before .. " " .. record.count - before
end
t.equal(after(at(9, 5), at(9, 9)), "1 0", "one on the first visit, and no more in the same morning")
t.equal(after(at(9, 5), at(9, 12)), "1 1", "another by day")
t.equal(after(at(9, 5), at(9, 23)), "1 2", "and another at night")
t.equal(after(at(9, 23), at(10, 8)), "1 1", "one in the morning after")
t.equal(after(at(9, 5), at(10, 5)), "1 3", "three in a whole day")
t.equal(after(at(9, 5), at(60, 12)), "1 3", "and in many")
t.equal(after(at(9, 20), at(9, 5)), "1 1", "a sky that goes faster than the days")

-- Who comes: thousands of them, by the rules.
math.randomseed(7)
local function many(level, progress, honey, rare)
  local out = { rare = 0, shiny = 0, perfect = 6, low = 100, high = 0, groups = {} }
  local record = PenVisitors.fresh()
  for i = 1, 4000 do
    record.honey, record.rare = honey, rare
    PenVisitors.update(record, { part = i % 3 + 1, day = 1 }, { list = list, level = level, badges = progress.badges,
      league = progress.league, random = math.random })
    local one, perfect = record.visitors[#record.visitors], 0
    local group = seen[one.species]
    out.groups[group.name] = true
    out.rare, out.shiny = out.rare + (group.part and 0 or 1), out.shiny + (one.shiny and 1 or 0)
    out.low, out.high = math.min(out.low, one.level), math.max(out.high, one.level)
    for _, stat in ipairs(PenVisitors.STATS) do perfect = perfect + (one.ivs[stat] == 31 and 1 or 0) end
    out.perfect = math.min(out.perfect, perfect)
    assert(not group.part or PenVisitors.moment({ year = 1, yday = 1,
      hour = ({ morning = 5, day = 12, night = 20 })[group.part] }).part == i % 3 + 1, "at their hour")
    assert(#record.visitors <= 3, "three at most")
  end
  return out
end
local new = many(0, { badges = 0, league = false }, 0)
t.check(new.rare > 300 and new.rare < 500, "one in ten is rare: " .. new.rare)
t.equal(new.perfect .. " " .. new.low .. "-" .. new.high, "3 5-7", "three perfect IVs, and the level")
t.check(new.groups.BABIES and not new.groups["4 BADGES"], "without BADGES, the babies alone")
local half = many(0, { badges = 5, league = false }, 0)
t.check(half.groups["4 BADGES"] and not half.groups["8 BADGES"] and half.low == 24, "with five, one group more")
local best = many(3, { badges = 8, league = true }, 0)
t.check(best.groups.LEAGUE and best.low == 42 and best.perfect == 6, "with all, all")
t.check(best.rare > 1050 and best.rare < 1350, "PEN 3: " .. best.rare)
t.check(best.shiny > 550 and best.shiny < 800, "one in six of other colours: " .. best.shiny)
local sweet = many(0, { badges = 0, league = false }, 1)
t.check(sweet.rare > 700 and sweet.rare < 900, "HONEY doubles it: " .. sweet.rare)
local wild = many(0, { badges = 8, league = true }, 1, 3)
t.check(wild.groups["8 BADGES"] and wild.groups.DAY and not wild.groups.BABIES and not wild.groups.LEAGUE,
  "one of a kind brings that kind alone")
t.check(wild.rare > 700 and wild.rare < 900, "as often: " .. wild.rare)
t.equal(PenVisitors.chance(3, 1), 60, "as in PEN 3")

-- Their places.
local record = PenVisitors.fresh()
local early = { list = list, level = 0, badges = 8, league = true, random = math.random }
for part = 1, 3 do PenVisitors.update(record, { part = part, day = 1 }, early) end
t.equal(PenVisitors.at(record, 1).order .. PenVisitors.at(record, 3).order, "13", "each in their own")
PenVisitors.update(record, { part = 1, day = 2 }, early)
t.equal(PenVisitors.at(record, 1).order .. " " .. #record.visitors, "4 3", "the newest in that of the oldest")
PenVisitors.leave(record, 2)
PenVisitors.update(record, { part = 2, day = 2 }, early)
t.equal(PenVisitors.at(record, 2).order .. " " .. #record.visitors, "5 3", "or where there is nobody")

-- On the map.
local grid = MapGrid.new(place, {})
for _, spot in ipairs(yard.pen.spots) do t.check(grid:isOpen(spot[1], spot[2]), "a visitor is on the ground") end
t.equal(PenArt.numberOf("penVisitor2"), 801002, "a picture for each place")
t.check(not PenArt.numberOf("OBJ_EVENT_GFX_CLERK"), "and for nobody else")

-- Its specials, with a game of our own.
local kept, set, vars, pushed = {}, {}, {}, nil
local wilds = { setWildBattle = function(who, level) kept.wild = { species = who, level = level } end }
setmetatable(wilds, { __index = function() return kept.wild end })
local player = { trainerId = 5, money = 1200 }
local engine = { Map = { current = place.id }, Space = {}, Encounters = wilds,
  Natives = { B_OUTCOME = { WON = 1, CAUGHT = 7, MON_FLED = 6, MON_TELEPORTED = 10 },
    yieldHost = function(_, _, open) open(function() kept.done = true end) return true end },
  Dex = { isSeen = function(_, who) return who == species.SPECIES_PIKACHU end },
  Runtime = { getSession = function() return player end },
  Pokemon = { playerSecretId = function() return 9 end, name = function(who) return "N" .. who end },
  Flags = { setVar = function(_, _, var, value) vars[var] = value end,
    getVar = function(_, _, var) return vars[var] end },
  Kit = { playSe = function() end }, Font = {}, Renderer = {},
  Stack = { push = function(_, layer) pushed = layer end, pop = function() pushed = nil end } }
local now = { year = 2026, yday = 9, hour = 5 }
engine.RomText = { plain = function(key, more) return key .. (more and more.stringVars[1] or "") end }
local page, honeys = PenPage.new(engine), HoneyPage.new(engine)
local pen = HomePen.new(engine, { places = Homes.places, species = species, page = page, honeys = honeys,
  now = function() return now end,
  save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end },
  isSet = function(name) return set[name] == true end, setFlag = function(name, isOn) set[name] = isOn end,
  progress = function() return { badges = 4, league = false } end })
local asks = pen:handlers()
for _, name in ipairs(HomePen.NAMES) do t.check(asks[name], name) end
local function ask(name, spot, result)
  vars[OwnScripts.ARGUMENT], vars[OwnCalendar.RESULT] = spot, result
  asks[name]({})
  return vars[OwnCalendar.RESULT]
end
pen:pass()
t.check(not pen:record(yard), "nobody comes before the first visit")
ask("penArrives")
t.equal(tostring(set.CELADON_YARD_PEN_AWAY1) .. tostring(set.CELADON_YARD_PEN_AWAY2), "falsetrue", "one is there")
ask("penMet", 1)
local one = pen:visitor(1)
t.equal(vars[OwnScripts.GIFT], species["SPECIES_" .. one.species], "which one it is")
one.shiny = true
ask("penWild", 1)
t.equal(kept.wild.level .. " " .. kept.wild.ivs.hp, one.level .. " " .. one.ivs.hp, "its battle")
t.check(kept.wild.personality, "in its colours")
t.equal(ask("penLeft", 1, 4) .. #pen:record(yard).visitors, "01", "it stays when the player runs")
t.equal(ask("penLeft", 1, 7) .. #pen:record(yard).visitors, "10", "and leaves when it is caught")
now.hour = 12
pen:pass()
t.equal(#pen:record(yard).visitors, 0, "nobody appears before the player's eyes")
engine.Map.current = "FR_CELADON_HOME"
pen:pass()
t.equal(#pen:record(yard).visitors, 1, "but while they are away")
engine.Map.current = place.id
set.CELADON_YARD_PEN2 = true
t.equal(pen:level(yard), 0, "PEN 2 alone is nothing")
set.CELADON_YARD_PEN1 = true
t.equal(pen:level(yard), 2, "after PEN 1 it is")

-- The page of its sign.
asks.penSign({}, {})
local function press(button)
  pushed.handleInput({ wasPressed = function(_, key) return key == button end, isDown = function() return false end })
end
local view = page:view()
t.equal(view.chance .. " " .. #view.groups .. " " .. view.word, "20 7 ?????", "who was never seen has no name")
press("right") press("right")
t.equal(page:view().word, "N" .. species.SPECIES_PIKACHU, "and who was, does")
press("left") press("left") press("left")
t.equal(page:view().group .. " " .. page:view().slot .. " " .. page:view().above, "7 6 5", "round to the last one")
press("down") press("down") press("down") press("down")
t.equal(page:view().group .. " " .. page:view().slot, "4 5", "down to a shorter group")
t.check(view.groups[5].isOpen and not view.groups[6].isOpen and not view.groups[7].isOpen, "what is open")
press("b")
t.check(kept.done and not pushed, "and it is left")

-- The page of its tree.
kept.done = nil
asks.penHoney({}, {})
local function row(i) return honeys:view().rows[i].name .. honeys:view().rows[i].price end
t.equal(#honeys:view().rows .. " " .. row(1) .. " " .. row(5), "5 SWEETgText_PokedollarVar1300 ROYALNOT YET",
  "each with its price, and one that waits")
press("up") press("a")
t.check(honeys:view().said.text:find("yet") and player.money == 1200, "for the LEAGUE")
player.money = 900
press("a") press("up") press("up") press("a")
t.check(honeys:view().said.text:find("money"), "too dear")
player.money = 1200
press("a") press("a")
t.check(honeys:view().said.text:find("Spread MEADOW") and not honeys:view().said.text:find("gone"), "it asks")
press("right") press("a")
t.equal(player.money .. " " .. pen:record(yard).honey, "1200 0", "NO")
press("a") press("a") press("a")
t.equal(player.money .. " " .. pen:record(yard).honey .. tostring(kept.done) .. tostring(pushed), "200 3truenil",
  "paid, for three, and it is left")
t.equal(PenHoney.groupOf(pen:record(yard), list).name, "4 BADGES", "of that group alone")
asks.penHoney({}, {})
t.equal(row(3) .. honeys:view().cursor, "MEADOW3 LEFT3", "the one on it is under the cursor")
press("a")
t.check(honeys:view().said.text:find("already"), "it is covered")
press("a") press("up") press("up")
player.money = 300
press("a")
t.check(honeys:view().said.text:find("MEADOW HONEY on it will be gone"), "another takes its place")
press("a")
t.check(player.money == 0 and not PenHoney.groupOf(pen:record(yard), list), "and any comes again")
press("b")

-- What is said.
local own, flags, out = {}, {}, { scripts = {}, texts = {} }
for i, name in ipairs(HomePen.NAMES) do own[name] = i end
own.gardenBasket, own.gardenTaken = 90, 91
for name, number in pairs(Homes.story.flags) do flags[name] = Homes.flags + number end
local writer = OwnScripts.new({ flags = flags, vars = {}, own = own, items = emerald.items.byName,
  songs = emerald.songs.byName, specials = emerald.specials.byName }, out)
OwnEvents.of(Homes, place, writer, function() return 1, "kanto" end)
for key, words in pairs(out.texts) do Kit.fits(t, words, key) end
t.finish()
