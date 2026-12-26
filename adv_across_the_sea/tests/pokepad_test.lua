-- The POKéPAD without the game: where each row goes, how the cursor moves,
-- and when START's menu is one.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadPages, PadTiles, PadIcons = Kit.module("PadPages"), Kit.module("PadTiles"), Kit.module("PadIcons")
local PadFrame, PadPlaces, Pokepad = Kit.module("PadFrame"), Kit.module("PadPlaces"), Kit.module("Pokepad")
local PadPictures, PadSave = Kit.module("PadPictures"), Kit.module("PadSave")

local function list(ids)
  local out = {}
  for id in ids:gmatch("%S+") do out[#out + 1] = { id = id, label = id:upper() } end
  return out
end

local function placed(pages, number, entries)
  local out = {}
  for place = 1, 10 do
    local held = pages.pages[number][place]
    out[place] = held and entries[held.entry].id or "-"
  end
  return table.concat(out, " ")
end

-- Where the rows go.
local FULL = "pokedex dexnav pokemon bag phone trainer save option mods exit guide map"
local entries = list(FULL)
local pages = PadPages.new(entries)
t.equal(placed(pages, 1, entries), "pokedex pokemon bag map dexnav phone trainer save option -", "the ten")
t.equal(placed(pages, 2, entries), "mods guide exit - - - - - - -", "the others, EXIT the last")
t.equal(pages.pages[2][2].tile.name, "GUIDE", "another mod's row keeps its label")
local early = list("bag trainer save option exit map")
t.equal(placed(PadPages.new(early), 1, early),
  "- - bag map - - trainer save option -", "nobody moves when a row is missing")
local later = list("bag condition phone exit")
t.equal(placed(PadPages.new(later), 1, later), "- - bag - - phone - - - -", "the PHONE is among the ten")
t.equal(placed(PadPages.new(later), 2, later):sub(1, 12), "condition ex", "and CONDITION with the others")
local many = {}
for number = 1, 13 do many[number] = { id = "mod" .. number, label = "MOD" } end
t.equal(#PadPages.new(many).pages, 3, "a page more past ten others")
local same = { { id = "bag", label = "BAG" }, { id = "bag", label = "SACK" } }
t.equal(PadPages.new(same).pages[2][1].tile.name, "SACK", "two rows with one name are both there")

-- The cursor.
local function walk(from, path)
  local at
  for index, entry in ipairs(entries) do if entry.id == from then at = index end end
  local own = PadPages.new(entries)
  for move in path:gmatch("%S+") do
    if move == "L" or move == "R" then at = own:turn(at, move == "L" and -1 or 1) else at = own:step(at, move) end
  end
  return entries[at].id
end
t.equal(walk("pokedex", "right"), "pokemon", "right")
t.equal(walk("pokedex", "down"), "phone", "down")
t.equal(walk("pokedex", "up"), "phone", "up goes round")
t.equal(walk("dexnav", "down"), "option", "down where there is nothing: the nearest")
t.equal(walk("dexnav", "right"), "mods", "past the last column, the next page")
t.equal(walk("exit", "right"), "pokedex", "and past the last page, the first")
t.equal(walk("pokedex", "left"), "exit", "and back")
t.equal(walk("option", "right right right right"), "phone", "through a page of one line and on along the second")
t.equal(walk("mods", "down"), "mods", "nothing under it")
t.equal(walk("trainer", "R L"), "trainer", "L undoes R")
local alone = PadPages.new(list("bag"))
t.equal(alone:step(1, "right") + alone:turn(1, 1) + alone:step(1, "up"), 3, "one tile alone stays")

-- The tiles and their drawings.
local function isDrawn(tile)
  local icon = PadIcons[tile.icon]
  if not t.check(icon and #icon.rows == 28, tile.icon .. " has 28 lines") then return end
  for _, row in ipairs(icon.rows) do
    if #row ~= 28 then t.check(false, tile.icon .. " is 28 wide") end
    for letter in row:gmatch("[^.s]") do
      if not icon.colors[letter] then t.check(false, tile.icon .. " has no colour " .. letter) end
    end
  end
end
t.equal(#PadTiles.PLACES, 10, "ten places")
for _, group in ipairs({ PadTiles.PLACES, PadTiles.OTHERS, { PadTiles.PLAIN } }) do
  for _, tile in pairs(group) do isDrawn(tile) end
end

-- The top bar.
t.equal(PadFrame.clock({ weekday = 7, hour = 9, minute = 5 }), "SAT 9:05", "the clock")
t.equal(PadFrame.sky(5) .. PadFrame.sky(6) .. PadFrame.sky(18) .. PadFrame.sky(20), "moonsunduskmoon", "the sky")

-- The short lists.
local rows = PadPlaces.rows("safari", list("retire pokedex trainer guide exit"))
t.equal(rows[1].name .. ": " .. rows[1].hint, "RETIRE: Leave the SAFARI ZONE.", "a row that is no tile")
t.equal(rows[3].name, "PASSPORT", "a tile's row has the tile's name")
t.equal(rows[4].name .. ": " .. rows[4].hint, "GUIDE: Added by another mod.", "another mod's keeps its own")
t.equal(PadPlaces.rows("pyramid", list("pyramid_bag"))[1].name, "BAG", "the climb's bag")
local steps = PadPlaces.facts("safari", { balls = 27, mostBalls = 30, steps = 412, mostSteps = 600 })
t.equal(steps[1][2] .. " " .. steps[2][2], "27/30 412/600", "the Safari Zone's balls and steps")
t.equal(PadPlaces.facts("pyramid", { floor = 2 })[1][2], "3", "the third floor")
t.equal(PadPlaces.facts("pyramid", { floor = 7 })[1][1], "THE PEAK", "and the top")
for index, above in ipairs({ 0, 0, 0, 0, 1, 2, 2, 2, 2 }) do
  t.equal(PadPlaces.above(index, 9), above, "nine rows, on number " .. index)
end
t.equal(PadPlaces.above(3, 5), 0, "five rows fit")

local function isPicture(name, width, height)
  local picture = PadPictures[name]
  if not t.check(picture and #picture.rows == height, name .. " has its lines") then return end
  for _, row in ipairs(picture.rows) do
    if #row ~= width then t.check(false, name .. " has a line of " .. #row) end
    for letter in row:gmatch("[^.]") do
      if not picture.colors[letter] then t.check(false, name .. " has no colour " .. letter) end
    end
  end
end
for kind, place in pairs(PadPlaces.KINDS) do
  isPicture(place.picture, 86, 54)
  t.check(place.facts or place.line, kind .. " says something under its picture")
end
isPicture("stamp", 58, 34)

-- Saving.
t.equal(PadSave.placeOf("PALLET TOWN", "FR_PALLET_TOWN"), "PALLET TOWN", "a place the game knows")
t.equal(PadSave.placeOf("", "JO_NEW_BARK_TOWN"), "NEW BARK TOWN", "one of Johto's")

-- The menu.
local menu, isOn, chosen, hook, hasDexnav = { cursor = 1 }, true, nil, nil, false

-- What adv_dexnav does: a row, unless there is a POKéNAV.
local function withDexnav(items)
  if not hasDexnav then return items end
  for _, item in ipairs(items) do
    if item.id == "pokenav" then return items end
  end
  items[#items + 1] = { id = "dexnav", label = "DEXNAV" }
  return items
end

local function ownDraw() end
local function ownUpdate() end
menu.draw, menu.update = ownDraw, ownUpdate
function menu.show(options)
  menu.open, menu._kind, menu._tutorial, menu._session = true, options.kind, options.tutorial, "session"
  menu.ENTRIES = list(options.ids or "pokedex pokemon bag trainer save option exit")
  if hook then menu.ENTRIES = hook(function(_, items) return withDexnav(items) end, nil, menu.ENTRIES) end
end
function menu.resetCursor() menu.cursor = 1 end
function menu.confirm() chosen = menu.ENTRIES[menu.cursor].id end
function menu.cancel() menu.open = false end
function menu.move() menu._confirmCursor = 3 - menu._confirmCursor end
local shell, hasRibbon = nil, false
local function newShell()
  return { fades = {}, headerY = 0, fade = function(this, kind) this.fades[#this.fades + 1] = kind end,
    setActiveMenu = function(this, id)
      this.menuId, this.screen = id, { callback = function() return 3 end, loopTask = function() end }
      return true
    end }
end
-- Its methods are the class's, as the engine's are.
local Shell = newShell()
Shell.__index = Shell
local pokenav = { EXIT = -1, MENU = { CONDITION_MENU = "condition_menu", RIBBONS_MON_LIST = "ribbons_mon_list" },
  show = function() shell = setmetatable({}, Shell) return shell end }
local engine = {
  Pokenav = pokenav, Ribbons = { anyMonHasRibbon = function() return hasRibbon end },
  StartList = menu, Font = {}, Renderer = {}, Kit = { playSe = function() end },
  SaveMenu = { show = function() end },
  TownMap = { show = function(options) chosen = "map of " .. options.session end },
}
Pokepad.new(engine, { isOn = function() return isOn end, facts = function() end,
  hooks = { wrap = function(_, _, wrapper) hook = wrapper end } }):install()
local function press(button) menu.handleInput({ wasPressed = function(_, name) return name == button end }) end

menu.show({ kind = "normal" })
t.check(menu.draw ~= ownDraw and menu.handleInput, "the ordinary menu is a POKéPAD")
press("right")
press("a")
t.equal(chosen, "pokemon", "A runs the row under the cursor")
for _ = 1, 2 do press("right") end
t.equal(menu.ENTRIES[menu.cursor].id, "map", "MAP is one of ours")
menu.ENTRIES[menu.cursor].onSelect()
t.equal(chosen, "map of session", "and opens the map")
press("b")
t.check(not menu.open, "B closes it")
menu.show({ kind = "normal", ids = "pokedex dexnav pokemon bag trainer save option exit" })
t.equal(menu.ENTRIES[menu.cursor].id, "map", "the cursor finds its tile on a longer list")
menu._confirmExit, menu._confirmCursor = true, 2
press("left")
t.equal(menu._confirmCursor, 1, "in the question the arrows change the answer")
menu._confirmExit = nil
menu.resetCursor()
menu.show({ kind = "normal" })
t.equal(menu.cursor, 1, "another game starts on the first one")
menu.show({ kind = "safari", ids = "retire pokedex pokemon bag trainer option exit" })
t.check(menu.draw ~= ownDraw and #menu.ENTRIES == 7, "the Safari Zone's list, with no row of ours")
menu.move = function(by) menu.cursor = (menu.cursor - 1 + by) % #menu.ENTRIES + 1 end
menu.cursor = 1
press("down")
press("right")
press("up")
t.equal(menu.cursor, 2, "its cursor goes along the rows")
press("l")
t.equal(menu.cursor, 2, "and it has one page")
menu.show({ kind = "safari", ids = "retire pokedex option exit" })
t.equal(menu.cursor, 2, "it is where it was left")
menu.show({ kind = "tutorial", tutorial = true, ids = "pokedex pokemon bag pokenav trainer save option exit" })
t.check(menu.draw ~= ownDraw and #menu.ENTRIES == 8, "a lesson has the tiles and no row of ours")
press("r")
press("a")
t.equal(chosen, "pokenav", "and the POKéNAV can be found")

-- What is left of the POKéNAV.
local WITH_NAV = "pokedex pokemon bag pokenav trainer save option exit"
local function ids()
  local out = {}
  for index, entry in ipairs(menu.ENTRIES) do out[index] = entry.id end
  return table.concat(out, " ")
end
local function choose(id)
  for _, entry in ipairs(menu.ENTRIES) do
    if entry.id == id then entry.onSelect() end
  end
end
hasDexnav = true
menu.show({ kind = "normal", ids = WITH_NAV })
t.equal(ids(), "pokedex pokemon bag trainer save option exit dexnav map condition",
  "with the POKéNAV: DEXNAV stays, and CONDITION")
hasRibbon = true
menu.show({ kind = "normal", ids = WITH_NAV })
t.equal(menu.ENTRIES[#menu.ENTRIES].id, "ribbons", "RIBBONS with the first one")
choose("condition")
t.check(shell:setActiveMenu("main_menu"), "the POKéNAV opens")
t.equal(shell.menuId, "condition_menu", "on CONDITION")
shell:fade("from_black")
shell:fade("from_black")
t.equal(table.concat(shell.fades, " "), "from_black_all from_black", "all of it comes from black, once")
t.equal(shell.screen:callback(), 3, "its menu goes on as it was")
shell.screen:returnToMain()
t.equal(shell.screen:callback(), pokenav.EXIT, "and ends where the main menu would come")
choose("ribbons")
shell:setActiveMenu("main_menu")
t.equal(shell.menuId .. shell.headerY, "ribbons_mon_list32", "on RIBBONS")
t.equal(shell:setActiveMenu("main_menu_cursor_on_ribbons"), false, "which ends there too")
menu.show({ kind = "normal" })
t.check(not ids():find("condition") and not ids():find("ribbons"), "neither before the POKéNAV")
menu.show({ kind = "another" })
t.check(menu.draw == ownDraw and not menu.handleInput, "a list nobody knows is the engine's")
isOn = false
menu.show({ kind = "normal" })
t.check(menu.draw == ownDraw and not menu.handleInput, "CLASSIC is the engine's")
menu.show({ kind = "normal", ids = WITH_NAV })
t.equal(ids(), WITH_NAV, "with its POKéNAV")

t.finish()
