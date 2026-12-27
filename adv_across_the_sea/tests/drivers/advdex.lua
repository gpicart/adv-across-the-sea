-- Advance Pokedex beside this mod: a book for each region, and WHERE by
-- region.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/advdex.lua <adv_pokedex>
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

local CHIKORITA = 152
local TREECKO, PIDGEY, PIKACHU, ZUBAT, GEODUDE, TORCHIC = 277, 16, 25, 41, 74, 280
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

return Kit.run("advdex", { covers, where, national, Kit.inJohto(johto) })
