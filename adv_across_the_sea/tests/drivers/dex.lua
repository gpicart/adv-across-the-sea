-- One Pokedex for the two regions: each one's list and numbers, how many are
-- counted before the NATIONAL DEX, and where a Pokemon lives in each.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/dex.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local check, equal = Kit.check, Kit.equal

local TREECKO, PIDGEY, PIKACHU, ZUBAT, TORCHIC = 277, 16, 25, 41, 280
local VISITED_LITTLEROOT = 0x86F

local function screen() return require("src.ui.game3.rse.pokedex") end
local function numbers() return require("src.core.game3.dex") end

local function open()
  local session = Kit.session()
  screen().show(session.dex, { session = session, game = Kit.game })
  Kit.waitFor(function() return screen().active().fn == "mainInput" end)
  return screen().active()
end

local function close()
  for _ = 1, 6 do
    if not screen().active() then break end
    Kit.tap("b", 80)
  end
  check(not screen().active(), "the Pokedex closes")
end

local function turn(button, state)
  Kit.tap(button, 30)
  Kit.waitFor(function() return state.fn == "mainInput" end)
end

-- The list's first and last, by the numbers the screen writes.
local function listed(state)
  local first, last = state.list.items[0], state.list.items[state.list.count - 1]
  return ("%d: %s-%s"):format(state.list.count, screen().hoennNumber(first.dexNum), screen().hoennNumber(last.dexNum))
end

local function catch(list)
  for _, species in ipairs(list) do numbers().setCaught(Kit.session().dex, species) end
end

local function kantosBook()
  catch({ PIDGEY, PIKACHU, ZUBAT })
  Kit.go("FR_VIRIDIAN_CITY", 26, 27)
  local state = open()
  equal(listed(state), "41: 1-41", "in Kanto, Kanto's book")
  equal(state.ownCount, 3, "how many of Kanto's")
  Kit.shot("dex-1-kanto")
  Kit.tap("r", 60)
  check(listed(state) == "41: 1-41", "nothing to turn to before the crossing")
  close()
end

local function hoennsBook()
  Kit.setFlag(VISITED_LITTLEROOT)
  catch({ TREECKO, TORCHIC })
  local state = open()
  turn("r", state)
  Kit.shot("dex-2-hoenn")
  equal(state.ownCount, 4, "Hoenn's book from Kanto")
  turn("r", state)
  equal(listed(state), "41: 1-41", "and back")
  close()
end

local function area(name)
  Kit.waitFor(function()
    local state = screen().active()
    return state.fn == "areaInput" and state.area and state.area.inputState == 1
  end)
  local glow = screen().active().area.glowState
  Kit.waitFor(function() return not glow.markersInvisible or glow.numSpecial == 0 and glow.eva > 12 end, 300)
  Kit.shot(name)
end

local function areas()
  local state = open()
  while state.selected < ZUBAT - 1 do Kit.tap("down", 12) end
  Kit.tap("a", 120)
  Kit.waitFor(function() return state.fn == "infoInput" end)
  Kit.tap("a", 60)
  area("dex-3-zubat-kanto")
  check(state.area.page.name == "KANTO" and #state.area.markers > 0, "Zubat's caves in Kanto")
  local pages = {}
  for at = 1, #state.areaPages do pages[at] = state.areaPages[at].name end
  equal(table.concat(pages, ","), "KANTO,HOENN", "the maps to look at")
  Kit.tap("r", 40)
  area("dex-4-zubat-hoenn")
  check(state.area.page.name == "HOENN" and not state.area.unknown and not state.area.player, "and in Hoenn")
  close()
end

-- With the NATIONAL DEX: the third book, and its own search.
local function nationalBook()
  local session = Kit.session()
  require("src.core.game3.scripting.natives").BY_NAME.EnableNationalPokedex()
  check(numbers().nationalEnabled(session), "the NATIONAL DEX is on")
  local state = open()
  equal(state.dexMode, 1, "it opens on it")
  Kit.shot("dex-5-national")
  turn("r", state)
  equal(state.dexMode, 0, "and the regions' come after it")
  Kit.shot("dex-6-region-national")
  Kit.tap("select", 120)
  Kit.shot("dex-7-search")
  close()
end

-- From Johto, before the NATIONAL DEX.
local function johtosBook()
  if not Kit.hasJohto() then return end
  catch({ 152, 175 })
  Kit.go("JO_VIOLET_CITY", 31, 43)
  local state = open()
  equal(state.list.items[0].dexNum, 152, "CHIKORITA is the first in Johto")
  Kit.shot("dex-8-johto")
  turn("r", state)
  turn("r", state)
  equal(listed(state), "41: 1-41", "and the others after it")
  close()
end

return Kit.run("dex", { kantosBook, hoennsBook, areas, johtosBook, nationalBook })
