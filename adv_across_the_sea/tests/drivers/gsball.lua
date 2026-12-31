-- The GS BALL by the buttons: PROF. OAK's call and his LAB, KURT's day, the
-- shrine of ILEX FOREST and CELEBI, who comes back until it is caught.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/gsball.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, has = J.Kit, J.has
local U, M = Kit.U, Kit.M
local SOURCE = "mods.adv_across_the_sea.src."
local GsBall, Johto = require(SOURCE .. "GsBall"), require(SOURCE .. "Johto")
local CELEBI, MASTER_BALL, SURF = 251, 1, 57
local LONG = 12 -- seconds: CELEBI comes and goes by the clock

local function state() return M.Flags.getVar(M.Space.store, nil, Johto.vars + Johto.story.vars.GS_BALL) or 0 end

local function setUp()
  J.begin("JO_AZALEA_TOWN", 12, 8)
  Kit.setFlag(require("src.core.game3.constants").of("emerald").flags.byName.FLAG_SYS_GAME_CLEAR)
end

-- Some days from now, as long as `work` takes.
local function after(days, work)
  local date = os.date
  rawset(os, "date", function(format, at) return date(format, (at or os.time()) + 86400 * days) end)
  work()
  rawset(os, "date", date)
end

local function talk(place, x, y, name)
  Kit.finish("b")
  Kit.go(place, x, y, "up")
  Kit.finish("b")
  Kit.said = {}
  Kit.press("a", M.Message.isOpen, 10)
  U.wait(60)
  Kit.shot(name)
end

-- He calls: walks up and down until it rings with his name.
local function called()
  local window = require("src.ui.game3.rse.pokenav.call_window")
  local calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
  Kit.go("JO_AZALEA_TOWN", 12, 8)
  local isHis = false
  for number = 1, 60 do
    if isHis then break end
    calls.steps = calls.GAP
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
    local call = window.active()
    if call then
      isHis = call.name == "PROF. OAK"
      U.wait(200)
      if isHis then Kit.shot("oak-calls") end
      Kit.press("a", function() return not window.active() end, 200)
    end
  end
  Kit.check(isHis, "PROF. OAK calls the CHAMPION")
end

-- Kanto as whoever lands there has it: PROF. OAK is in his LAB.
local function oak()
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then
      Kit.setFlag(row.flag("FLAG_HIDE_OAK_IN_HIS_LAB"), false)
      M.Space.store.vars[row.var("VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB")] = 6
    end
  end
  called()
  talk("FR_OAKS_LAB", 6, 4, "oak")
  Kit.finish("a")
  Kit.equal(has("ITEM_GS_BALL"), 1, "PROF. OAK gives the GS BALL to a CHAMPION")
  Kit.check(Kit.wasSaid("KURT"), "and says who may know")
  talk("FR_OAKS_LAB", 6, 4, "oak-again")
  Kit.finish("b")
  Kit.check(not Kit.wasSaid("riddle") and state() == GsBall.OAK_GAVE, "once")
end

local function kurt()
  J.setVar("WELL", 3)
  J.setVar("GS_BALL", GsBall.OAK_GAVE)
  if has("ITEM_GS_BALL") == 0 then M.Bag.add(M.Session.bag, 977, 1) end
  talk("JO_KURTS_HOUSE", 4, 4, "kurt-takes")
  Kit.finish("a")
  Kit.equal(has("ITEM_GS_BALL"), 0, "KURT keeps it for a day")
  talk("JO_KURTS_HOUSE", 4, 4, "kurt-works")
  Kit.finish("a")
  Kit.check(Kit.wasSaid("laughs at me") and has("ITEM_GS_BALL") == 0, "and it is not done today")
  after(1, function()
    talk("JO_KURTS_HOUSE", 4, 4, "kurt-gives")
    Kit.finish("a")
    Kit.equal(has("ITEM_GS_BALL") .. " " .. state(), "1 " .. GsBall.KURT_GAVE, "tomorrow it is")
  end)
end

-- CELEBI's coming, up to the battle.
local function comes(name, isFirst)
  talk(GsBall.MAP, 12, 25, name .. "-1-shrine")
  if isFirst then
    Kit.press("a", M.Boxes.isOpen, 60)
    U.wait(20)
    Kit.shot(name .. "-2-asks")
    Kit.tap("a", 10)
  end
  Kit.press("a", function() return not M.Message.isOpen() and state() == GsBall.IN_SHRINE end, 200)
  local start = love.timer.getTime()
  for i, at in ipairs({ 1, 2.2, 3, 3.6, 4.4 }) do
    while love.timer.getTime() - start < at do coroutine.yield() end
    Kit.shot(name .. "-3-comes" .. i)
  end
  while not M.Message.isOpen() and love.timer.getTime() - start < LONG do coroutine.yield() end
  Kit.check(M.Message.isOpen(), name .. ": it speaks")
  U.wait(30)
  Kit.shot(name .. "-4-speaks")
  Kit.check(Kit.press("a", M.Battle.isActive, 200), name .. ": a battle")
  U.wait(400)
  Kit.shot(name .. "-5-battle")
end

local function strong()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, 9, 90, nil)
  session.party[1].moves, session.party[1].pp = { SURF }, { 15 }
end

local function beaten()
  strong()
  J.setVar("GS_BALL", GsBall.KURT_GAVE)
  if has("ITEM_GS_BALL") == 0 then M.Bag.add(M.Session.bag, 977, 1) end
  comes("first", true)
  Kit.press("a", function() return not M.Battle.isActive() end, 900)
  local start = love.timer.getTime()
  U.wait(40)
  Kit.shot("first-6-goes")
  while not M.Message.isOpen() and love.timer.getTime() - start < LONG do coroutine.yield() end
  Kit.finish("a")
  Kit.check(Kit.wasSaid("its own time"), "beaten, it goes back")
  Kit.equal(has("ITEM_GS_BALL") .. " " .. state(), "0 " .. GsBall.IN_SHRINE, "and the BALL stays in the shrine")
  talk(GsBall.MAP, 13, 25, "first-7-same-day")
  Kit.finish("a")
  Kit.check(Kit.wasSaid("Maybe tomorrow") and not M.Battle.isActive(), "it does not come twice in a day")
end

-- A MASTER BALL's throw, whatever the bag has: the engine says that it worked.
local function caught()
  strong()
  J.setVar("GS_BALL", GsBall.IN_SHRINE)
  M.Session.bag = M.Bag.new and M.Bag.new() or M.Session.bag
  M.Bag.add(M.Session.bag, MASTER_BALL, 1)
  after(2, function()
    talk(GsBall.MAP, 12, 27, "again-0-restless")
    comes("again")
    Kit.press("a", function() return M.Battle._phase == "command" end, 400)
    U.wait(60)
    Kit.tap("right", 10)
    Kit.tap("a", 90)
    Kit.tap("right", 60)
    Kit.shot("again-6-bag")
    Kit.press("a", function() return M.Battle._phase ~= "command" end, 60)
    Kit.press("b", function() return not M.Battle.isActive() end, 900)
    for frame = 1, 4 do U.wait(6) Kit.shot("again-7-after" .. frame) end
    Kit.finish("a")
    Kit.equal(state(), GsBall.CAUGHT, "caught, it is over")
    Kit.equal(Kit.session().party[2] and Kit.session().party[2].species, CELEBI, "and it is in the party")
  end)
  after(4, function()
    talk(GsBall.MAP, 12, 25, "again-8-leaf")
    Kit.finish("a")
    Kit.check(Kit.wasSaid("small") and not M.Battle.isActive(), "for good")
  end)
end

local function lost()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, 129, 2, nil)
  J.setVar("GS_BALL", GsBall.IN_SHRINE)
  after(6, function()
    comes("lost")
    Kit.press("a", function() return not M.Battle.isActive() end, 900)
    Kit.press("a", function() return M.Map.current ~= GsBall.MAP and not M.Message.isOpen() end, 400)
    Kit.shot("lost-6-away")
    Kit.check(M.Map.current ~= GsBall.MAP and state() == GsBall.IN_SHRINE, "who loses may try another day")
  end)
end

local PARTS = { oak = oak, kurt = kurt, beaten = beaten, caught = caught, lost = lost }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("gsball", only and { setUp, only } or { setUp, oak, kurt, beaten, caught, lost })
