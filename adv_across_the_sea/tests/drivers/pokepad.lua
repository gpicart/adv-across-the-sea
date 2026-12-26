-- The POKéPAD: a new game's, a full one, each tile, the pages, the question
-- before leaving, the rows of other mods and the plain menu.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/pokepad.lua
--
-- With adv_dexnav and adv_day after it, theirs too.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local POKEDEX, POKEMON, POKENAV = 0x861, 0x860, 0x862
local LAB = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB"
local OPENING = 200
local OTHERS = { mods = true, exit = true, adv_debug = true, pokenav = true } -- on the second page

local function menu() return require("src.ui.game3.start_menu") end
local function layer() return (M.Stack.top() or {}).id end
local function under()
  local entry = menu().ENTRIES[menu().cursor]
  return entry and entry.id
end

local function open()
  Kit.finish()
  Kit.tap("start", 30)
  return check(menu().isOpen(), "START opens it")
end

local function close(button)
  Kit.tap(button or "b", 20)
  check(not menu().isOpen(), (button or "b") .. " closes it")
end

-- Along a line, through the other pages and back, then the other line.
local function goTo(id)
  for _ = 1, 2 do
    for _ = 1, 12 do
      if under() == id then return true end
      Kit.tap("right", 6)
    end
    while OTHERS[under()] do Kit.tap("right", 6) end
    Kit.tap("down", 6)
  end
  return check(under() == id, "the cursor gets to " .. id)
end

local function newGame()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  open()
  equal(under(), "bag", "a new game's cursor is on the first thing there is")
  Kit.shot("pokepad-1-new")
  close("start")
end

-- Kanto's story has begun, so there is somebody to call.
local function beginKanto()
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then M.Space.store.vars[row.var(LAB)] = 6 end
  end
end

local function fill()
  beginKanto()
  local session = Kit.session()
  for _, flag in ipairs({ POKEDEX, POKEMON }) do Kit.setFlag(flag) end
  for _, species in ipairs({ 3, 25, 130 }) do M.Party.giveMon(session, species, 50) end
  for species = 1, 9 do session.dex.seen[species], session.dex.caught[species] = true, true end
end

local function moving()
  fill()
  open()
  Kit.shot("pokepad-2-full")
  goTo("pokedex")
  Kit.tap("down", 6)
  equal(under(), "phone", "down from the POKéDEX is the PHONE")
  Kit.tap("left", 6)
  check(OTHERS[under()], "left of the first is the last page: " .. under())
  Kit.shot("pokepad-3-others")
  Kit.tap("r", 6)
  check(under() ~= "exit", "R turns the page")
  goTo("save")
  close()
  open()
  equal(under(), "save", "the cursor is where it was left")
  close()
end

-- Each tile opens its own screen, and B comes back.
local function tiles()
  open()
  for _, id in ipairs({ "pokedex", "pokemon", "bag", "map", "phone", "trainer", "save", "option" }) do
    goTo(id)
    Kit.tap("a", OPENING)
    check(layer() ~= "start", id .. " opens " .. tostring(layer()))
    Kit.shot("pokepad-4-" .. id)
    Kit.press("b", function() return layer() == "start" or not layer() end, 12)
    U.wait(OPENING)
    equal(layer(), "start", "and B comes back from " .. id)
  end
  Kit.shot("pokepad-5-back")
  close()
end

local function leaving()
  open()
  goTo("exit")
  Kit.tap("a", 150)
  Kit.shot("pokepad-6-exit")
  check(menu()._confirmExit, "EXIT asks first")
  Kit.tap("left", 6)
  equal(menu()._confirmCursor, 1, "left goes to YES")
  Kit.tap("right", 6)
  Kit.tap("a", 10)
  check(menu().isOpen() and not menu()._confirmExit, "NO goes on")
  close()
end

local function hoenn()
  Kit.setFlag(POKENAV)
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  open()
  goTo("bag")
  Kit.tap("l", 6)
  Kit.press("right", function() return under() == "pokenav" end, 6)
  equal(under(), "pokenav", "the POKéNAV is on the second page")
  Kit.shot("pokepad-7-hoenn")
  Kit.tap("a", OPENING)
  check(layer() ~= "start", "the POKéNAV opens " .. tostring(layer()))
  Kit.press("b", function() return layer() == "start" end, 12)
  U.wait(60)
  close()
end

-- In Johto: its MAP, and saving from here.
local function johto()
  Kit.go("JO_NEW_BARK_TOWN", 13, 12)
  open()
  goTo("map")
  Kit.tap("a", OPENING)
  Kit.shot("pokepad-7a-johto-map")
  Kit.press("b", function() return layer() == "start" end, 12)
  U.wait(60)
  goTo("save")
  Kit.shot("pokepad-7b-johto")
  Kit.tap("a", 60)
  Kit.press("a", function() return not M.Stack.top() end, 30)
  check(not menu().isOpen(), "saving closes it")
end

local function classic()
  local rows = {}
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  local row = rows["adv_across_the_sea.menu"]
  if not check(row, "OPTIONS has MENU") then return end
  row.step(ctx, 1)
  equal(row.value(ctx), "CLASSIC", "MENU goes to")
  open()
  Kit.shot("pokepad-8-classic")
  for _, entry in ipairs(menu().ENTRIES) do check(entry.id ~= "map", "a row of the plain menu: " .. entry.id) end
  Kit.tap("down", 6)
  close()
  row.step(ctx, 1)
end

return Kit.run("pokepad", { newGame, moving, tiles, leaving, hoenn, johto, classic })
