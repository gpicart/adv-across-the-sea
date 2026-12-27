-- Advance Pokedex beside this mod: a book for each region, and WHERE by
-- region.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/advdex.lua <adv_pokedex, 1.1.0 or later>
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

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
  check(view.onMap(), "WHERE is a map")
  equal(view.spots().region.id, "kanto", "of the player's region")
  check(#view.spots().region.places > 0, "with its places")
  tap("r")
  equal(view.spots().region.id, "hoenn", "R turns to Hoenn's")
  check(#view.spots().region.places > 0, "with its places too")
  Kit.shot("advdex-4-where-hoenn")
  tap("select")
  equal(view.page()[view.top + 1].title, "HOENN", "SELECT: the list, on the same region")
  tap("l")
  equal(view.page()[view.top + 1].title, "KANTO", "L goes back to Kanto's")
  Kit.shot("advdex-5-list")
  tap("b", 60)
  tap("b")
end

local function national()
  require("src.core.game3.scripting.natives").BY_NAME.EnableNationalPokedex()
  equal(books(open()), "KANTO,HOENN,NAT'L", "and the NATIONAL DEX")
  tap("r")
  tap("r")
  Kit.shot("advdex-6-national")
  tap("b")
end

return Kit.run("advdex", { covers, where, national })
