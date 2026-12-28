-- Advance Pokedex beside this mod: a book for each region, and WHERE by
-- region, and the models that Johto's leaders and ELM give.
--
-- PART picks some: covers where national johto fourth pending eighth.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/advdex.lua <adv_pokedex>
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "any_kit.lua")
local Kit = J.Kit
local M, check, equal = Kit.M, Kit.check, Kit.equal

local CHIKORITA = 152
local TREECKO, PIDGEY, PIKACHU, ZUBAT, GEODUDE, TORCHIC = 277, 16, 25, 41, 74, 280
local NOTEBOOK, DARK_CASE, DEX_CASE = 900, 901, 902
local BADGES = { "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }
local VISITED_LITTLEROOT = 0x86F

local function numbers() return require("src.core.game3.dex") end
local function layer() return (M.Stack.top() or {}).id end
local function screen() return M.Stack.top().mod end
local function rest() Kit.waitFor(function() return layer() ~= "adv_pokedex" or not screen().swipe end) end
local function tap(button, frames)
  Kit.tap(button, frames or 8)
  rest()
end

local function open()
  local session = Kit.session()
  require("src.ui.game3.rse.pokedex").show(session.dex, { session = session, game = Kit.game })
  Kit.tap("up", 8)
  return screen()
end

local function books(own) return table.concat(own.roster.values.dex, ",") end

local function catch(list)
  for _, species in ipairs(list) do numbers().setCaught(Kit.session().dex, species) end
end

local function covers()
  catch({ PIDGEY, PIKACHU, ZUBAT, GEODUDE })
  Kit.go("FR_VIRIDIAN_CITY", 26, 27)
  local own = open()
  equal(layer(), "adv_pokedex", "Advance Pokedex opens")
  equal(books(own), "KANTO", "in Kanto, one book")
  equal(#own.roster.list, 151, "with Kanto's")
  Kit.shot("advdex-1-kanto")
  tap("b")
  catch({ TREECKO, TORCHIC })
  equal(books(open()), "KANTO,HOENN", "a partner from Hoenn opens its book")
  tap("r")
  equal(#screen().roster.list, 202, "R turns to Hoenn's")
  Kit.shot("advdex-2-hoenn")
  tap("b")
end

local function where()
  Kit.setFlag(VISITED_LITTLEROOT)
  local own = open()
  if own.roster.pick.dex > 1 then tap("l") end
  own.roster:find(ZUBAT)
  tap("a")
  tap("right")
  Kit.shot("advdex-3-where")
  local view = screen().entry.view
  local spots = view.spots()
  equal(spots.region.id, "kanto", "WHERE opens on the map of the player's region")
  check(#spots.regions > 1 and spots:open().region == "kanto", "one of this mod's")
  tap("a")
  equal(spots.region.id, "kanto", "A stays in the region")
  local start = spots.region
  repeat tap("r") until spots.region.id == "hoenn" or spots.region == start
  equal(spots:open().name, "HOENN", "R turns to the other's")
  Kit.shot("advdex-4-where-hoenn")
  tap("select")
  equal(view.page()[view.top + 1].title, "HOENN", "SELECT: the list, from the same region")
  tap("r")
  equal(view.page()[view.top + 1].title, "KANTO", "and R turns it too")
  Kit.shot("advdex-4-where-list")
  tap("b", 60)
  tap("b")
end

local function national()
  require("src.core.game3.scripting.natives").BY_NAME.EnableNationalPokedex()
  equal(books(open()), "KANTO,HOENN,NAT'L", "and the NATIONAL DEX")
  tap("r")
  tap("r")
  Kit.shot("advdex-5-national")
  tap("b")
end

-- Johto's book, with the other three, in each of its looks.
local function johto()
  Kit.go("JO_VIOLET_CITY", 31, 43)
  catch({ CHIKORITA })
  local dex = Kit.game.mods.exports.adv_pokedex
  for _, look in ipairs({ "device", "notebook", "dark" }) do
    dex.setOption("dexStyle", look)
    local own = open()
    equal(books(own), "JOHTO,HOENN,KANTO,NAT'L", "in Johto its book is the first")
    equal(#own.roster.list, 251, "with Johto's")
    equal(own.roster.list[1], CHIKORITA, "from CHIKORITA on")
    Kit.shot("advdex-6-johto-" .. look)
    tap("b")
  end
end

local function has(item) return M.Bag.get(Kit.session().bag, item) > 0 end

-- Those badges of Johto, by the first letters of their names, and no other
-- region's.
local function badges(held)
  for _, name in ipairs(BADGES) do
    M.Flags.setFlag(M.Space.store, nil, J.flagId(name .. "_BADGE"), held:find(name:sub(1, 2), 1, true) ~= nil)
  end
end

local function news(text, name)
  check((open().news or ""):find(text, 1, true) ~= nil, "the Pokedex tells: " .. text)
  Kit.shot(name)
  tap("a")
  tap("b")
end

-- A until the talk is over, with a picture as `item` comes.
local function listen(item, name)
  local seen = false
  Kit.tap("a", 30)
  Kit.waitFor(function()
    if not seen and has(item) then
      seen = true
      Kit.U.wait(30)
      Kit.shot(name)
    end
    if not Kit.busy() then return true end
    Kit.tap("a", 4)
  end, 2000)
  check(not Kit.busy(), "the talk ends")
end

-- WHITNEY is the fourth.  All her talks end in one place: there is nothing
-- while she cries.
local function fourth()
  J.begin("JO_GOLDENROD_CITY", 28, 34)
  badges("ZE HI FO")
  Kit.setFlag(M.Flags.trainerFlagId(J.trainerId("whitney")))
  J.setVar("WHITNEY", 1)
  J.meets("JO_GOLDENROD_GYM", "whitney", "advdex-7-cries")
  check(not has(NOTEBOOK), "nothing before her badge")
  J.setVar("WHITNEY", 2)
  J.meet("JO_GOLDENROD_GYM", "whitney")
  listen(NOTEBOOK, "advdex-7-whitney")
  check(J.flag("PLAIN_BADGE") and has(NOTEBOOK) and has(DEX_CASE), "WHITNEY, the fourth, gives the NOTEBOOK")
end

local function loseNotebook()
  Kit.game.mods.exports.adv_pokedex.tests.setModel("notebook", false)
  M.Bag.set(Kit.session().bag, DEX_CASE, 0)
end

-- A save with more badges than that and nothing collected.
local function pending()
  J.begin("JO_VIOLET_CITY", 31, 43)
  loseNotebook()
  badges("ZE HI PL ST")
  Kit.go("JO_ECRUTEAK_CITY", 28, 36)
  news("NEXT GYM LEADER", "advdex-8-news")
  Kit.setFlag(J.flagId("MORTY_OFF_GYM"), false)
  J.meet("JO_ECRUTEAK_GYM", "morty")
  Kit.tap("a", 20)
  Kit.press("a", M.Battle.isActive, 300)
  Kit.U.wait(200)
  require("tests.drivers.em_story_util").settle(Kit.game, { limit = 20000 })
  listen(NOTEBOOK, "advdex-8-morty")
  check(J.flag("FOG_BADGE") and has(NOTEBOOK) and has(DEX_CASE), "MORTY, the fifth, gives it to who had not got it")
  loseNotebook()
  Kit.go("JO_ELMS_LAB", 8, 5, "up")
  listen(NOTEBOOK, "advdex-8-elm")
  check(has(NOTEBOOK) and has(DEX_CASE), "and ELM has it, too")
end

-- CLAIR gives her badge before the MASTER, after his five questions.
local function eighth()
  J.begin("JO_VIOLET_CITY", 31, 43)
  badges("ZE HI PL FO ST MI GL")
  J.setVar("DRAGONS", 1)
  Kit.go("JO_DRAGON_SHRINE", 5, 4, "up")
  Kit.tap("a", 60)
  for _, button in ipairs({ "b", "a", "b", "a", "b" }) do
    Kit.press("a", M.Boxes.isOpen, 60)
    Kit.U.wait(120)
    Kit.tap(button, 40)
  end
  Kit.press("a", function() return J.flag("RISING_BADGE") end, 400)
  listen(DARK_CASE, "advdex-9-clair")
  check(J.flag("RISING_BADGE") and has(DARK_CASE), "the eighth gives the DARK CASE")
end

local PARTS = { covers = covers, where = where, national = national, johto = Kit.inJohto(johto),
  fourth = Kit.inJohto(fourth), pending = Kit.inJohto(pending), eighth = Kit.inJohto(eighth) }
local parts = {}
for name in (os.getenv("PART") or "covers where national johto fourth pending eighth"):gmatch("%a+") do
  parts[#parts + 1] = assert(PARTS[name], name)
end
return Kit.run("advdex", parts)
