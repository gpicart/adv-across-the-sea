-- CONTESTS, the POKéBLOCK CASE and the sign of a place, on the POKéPAD: what
-- is said, and the buttons that are ours.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local ConditionGraph = Kit.module("ConditionGraph")
local ContestFacts = Kit.module("ContestFacts")
local PadContests = Kit.module("PadContests")
local PadPokeblocks = Kit.module("PadPokeblocks")
local PlaceSign = Kit.module("PlaceSign")
local PokeblockScreen = Kit.module("PokeblockScreen")

local function pressing(...)
  local down = {}
  for _, button in ipairs({ ... }) do down[button] = true end
  return { wasPressed = function(_, button) return down[button] == true end,
    isDown = function(_, button) return down[button] == true end }
end
local function mon(name, cool, ribbons) return { name = name, contest = { cool = cool }, ribbons = ribbons or 0 } end

-- Who does best, in the team and in the boxes.
local PIKA, ODD, SEEL = mon("PIKA", 40, 2), mon("ODD", 90), mon("SEEL", 90, 5)
local session = { party = { PIKA, { isEgg = true }, ODD }, storage = { boxes = { { mons = {} }, { name = "SEA" } } } }
local engine = { Kit = { playSe = function() end }, Font = {}, Ribbons = {
  hasSpeciesNotEgg = function(one) return not one.isEgg end, count = function(one) return one.ribbons end,
  forEachMon = function(_, each) each(PIKA, nil, 1) each(ODD, nil, 3) each(SEEL, 2, 9) end,
  monRibbonIds = function() return { 0, 1, 5 }, { 25 } end, giftRibbonAt = function() return 3 end },
  NavCondition = { manifest = function()
    return { ribbonDescriptions = { [5] = { "BEAUTY", "winner" } }, giftRibbonDescriptions = { [2] = { "Event" } } }
  end }, RomText = { plain = function(key) return key .. "!" end },
  Stack = { push = function(id) session.top = id end, pop = function() session.top = nil end } }
local facts = ContestFacts.new(engine)
local function said(list)
  local out = {}
  for index, entry in ipairs(list) do out[index] = (entry.rank or "") .. entry.mon.name .. (entry.place or "") end
  return table.concat(out, " ")
end
t.equal(said(facts:list(session, "team")), "PIKA ODD", "the team, with no egg")
t.equal(said(facts:list(session, "cool")), "1ODDTEAM 1SEELSEA 3PIKATEAM", "the best at COOL, two of them the same")
t.equal(said(facts:list(session, "ribbons")), "1SEELSEA 2PIKATEAM", "those with ribbons")
local ribbons = facts:ribbons(PIKA)
t.check(#ribbons == 4 and ribbons[4].isGift, "the ribbons, those of events last")
t.equal(table.concat(facts:words(session, ribbons[3]), " "), "BEAUTY! winner!", "the words of one")
t.equal(table.concat(facts:words(session, ribbons[4]), " "), "Event!", "and of an event's")
ContestFacts.toggleMark(PIKA, 3)
t.check(PIKA.markings == 4 and ContestFacts.hasMark(PIKA, 3), "a mark is put")
ContestFacts.toggleMark(PIKA, 3)
t.equal(PIKA.markings, 0, "and taken")

-- The page.
local contests = PadContests.new(engine, function() end)
local function press(button) contests.layer.handleInput(pressing(button)) end
contests:open(session)
press("right")
t.equal(PadContests.PAGES[contests.view.page], "cool", "right goes to the best at COOL")
press("up")
t.equal(contests.view.chosen, 3, "up goes round")
press("a")
press("right")
press("a")
t.equal(PIKA.markings, 2, "A marks it")
press("b")
press("l")
press("l")
t.equal(PadContests.PAGES[contests.view.page], "ribbons", "L goes back and round")
press("a")
press("down")
t.equal(contests.view.at, 1, "with one row there is none below")
press("right")
t.equal(contests.view.at, 2, "from ribbon to ribbon")
press("b")
t.check(contests.view.mode == nil and session.top, "B leaves them")
press("b")
t.equal(session.top, nil, "and then the page")
contests:openRibbons(session, PIKA)
t.equal(contests.view.mode, "look", "from the summary, straight to its ribbons")
press("b")
t.equal(session.top, nil, "and B leaves at once")

-- The graph.
local graph = ConditionGraph.new({})
graph:set({ cool = 100 })
t.equal(graph.shown[1], 100, "the first is there at once")
graph:set({ cool = 200 })
graph:tick(0.02)
t.check(graph.shown[1] > 100 and graph.shown[1] < 200, "another moves the shape")
for _ = 1, 200 do graph:tick(0.02) end
t.equal(graph.shown[1], 200, "until it is its own")
t.check(ConditionGraph.reach(300) == ConditionGraph.reach(255), "never out of its sides")

-- The CASE: five blocks and the engine's row to leave.
local case = { saved = { scroll = 0, row = 0 }, _st = { itemsNo = 6, maxShowed = 6, phase = "list" } }
local blocks = setmetatable({ engine = engine, arrows = Kit.module("HeldArrows").new() }, PadPokeblocks)
local given
local function step(button)
  given = false
  blocks:stepCase(case, pressing(button), function() given = true end)
  return case.saved.scroll + case.saved.row
end
t.equal(step("up"), 4, "up from the first goes to the last block")
t.equal(step("down"), 0, "and down round")
t.check(not given, "the engine is not told")
step("a")
t.check(given, "but of A it is")
case._st.phase, case._st.toSwap = "swap", 0
step("down")
step("down")
t.equal(step("a"), 3, "the engine puts it before the one after")
case._st.toSwap = 4
case.saved.row = 1
t.equal(step("a"), 1, "or, on the way up, before that one")
t.equal(PokeblockScreen.short("LITEBLUE POKéBLOCK"), "LITEBLUE", "the short name of one")

-- The sign.
local sign = PlaceSign.new({ Player = {} }, function() return true end)
t.equal(sign:kind("ROUTE 1", 3), "route", "a route")
t.equal(sign:kind("ILEX FOREST", 3), "forest", "a forest")
t.equal(sign:kind("GRANITE CAVE", 4), "cave", "a cave")
t.equal(sign:kind("TIN TOWER", 8), "pagoda", "a tower of Johto")
t.equal(sign:kind("SOMEWHERE"), "route", "one that does not say")
sign.engine.Player.surfing = true
t.equal(sign:kind("ROUTE 105", 3), "sea", "a route on the water")

t.finish()
