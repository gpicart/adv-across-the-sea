-- The four trades of Johto by the buttons: the wrong POKéMON, the right one,
-- and what is said afterwards.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/trades.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name of who trades> runs one alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal
local STILL, LEVEL, FEMALE = 30, 22, 0x05
local PLACES = { MIKE = "JO_GOLDENROD_STORE_5F", KYLE = "JO_VIOLET_TRADES_HOUSE", TIM = "JO_OLIVINE_HEALED_HOUSE",
  EMY = "JO_BLACKTHORN_EMYS_HOUSE" }

local function menuIsOpen() return require("src.ui.game3.party_menu").isOpen() end

-- Next to them.  The store's floors are lent by another: they have no plan.
local function reach(who)
  if who == "MIKE" then return Kit.go(PLACES[who], 10, 6, "right") end
  J.meet(PLACES[who], who:lower())
end

-- To somebody, and the POKéMON of a line of the party.
local function offer(trade, line)
  reach(trade.who)
  U.wait(STILL)
  Kit.shot(trade.who)
  Kit.press("a", menuIsOpen, 60)
  U.wait(60)
  for _ = 2, line do Kit.tap("down", 12) end
  Kit.shot(trade.who .. "-party")
  Kit.tap("a", 30)
end

local function trades(trade)
  return function()
    local species = M.Constants.of("emerald").species.byName
    local wanted, given = species["SPECIES_" .. trade.wants], species["SPECIES_" .. trade.gives]
    M.Party.giveMonToPlayer(M.Session, wanted, LEVEL)
    local line = #M.Session.party
    M.Session.party[line].personality = FEMALE
    Kit.said = {}
    offer(trade, 1)
    Kit.finish("a")
    check(Kit.wasSaid("not") or Kit.wasSaid("no "), "TYPHLOSION is not the one")
    offer(trade, line)
    U.wait(400)
    Kit.shot(trade.who .. "-scene")
    Kit.press("a", function() return M.Session.party[line].species == given end, 900)
    U.wait(300)
    Kit.shot(trade.who .. "-comes")
    check(Kit.finish("a"), "the player goes on")
    local mon = M.Session.party[line]
    equal(mon.nickname, trade.id, "the name it had")
    equal(mon.level, LEVEL, "as strong as the one that left")
    equal(mon.otName, trade.who, "and it is still theirs")
    check(J.flag("TRADED_" .. trade.id), "it happens once")
    reach(trade.who)
    Kit.tap("a", 90)
    Kit.shot(trade.who .. "-after")
    Kit.finish("a")
  end
end

local steps, only = { function() J.begin("JO_GOLDENROD_CITY", 25, 28) end }, os.getenv("PART")
for _, trade in ipairs(require("mods.adv_across_the_sea.src.JohtoTrades").LIST) do
  if not only or only == trade.who then steps[#steps + 1] = trades(trade) end
end
return Kit.run("trades", steps)
