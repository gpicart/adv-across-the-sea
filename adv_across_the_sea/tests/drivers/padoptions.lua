-- OPTIONS in the POKéPAD: every row the engine has is in a section, each one
-- goes round all its values with the buttons and is kept, its line of help
-- fits, and what a row opens comes back.  Run it alone and with every mod
-- that adds rows.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padoptions.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ROOM = 202 -- the bottom line
local MOST = 24 -- values of a row
-- The size of the window is the driver's.
local LEFT_ALONE = { videoMode = true, faithfulRes = true, performance = true, orientation = true }
local ours, Sections, Words, Screen

local function menu() return require("src.ui.game3.rse.option_menu") end
local function layer() return M.Stack.top() and M.Stack.top().id end

local function find()
  for path, found in pairs(package.loaded) do
    path = tostring(path)
    if path:find("adv_across_the_sea.*OptionSections$") then Sections = found end
    if path:find("adv_across_the_sea.*OptionWords$") then Words = found end
    if path:find("adv_across_the_sea.*PadOptionScreen$") then Screen = found end
    if path:find("adv_across_the_sea.*PadOptions$") then
      local draw = found.draw
      function found.draw(self) -- the first drawing gives it away
        ours = self
        return draw(self)
      end
    end
  end
end

local function shot(what, isEmeralds)
  ours = nil
  Kit.shot("padoptions-" .. what)
  return check((ours ~= nil) == not isEmeralds, (isEmeralds and "Emerald" or "the POKéPAD") .. " draws " .. what)
end

-- By START and its tile, as a player does.
local function open()
  local start = require("src.ui.game3.start_menu")
  start.show({ session = Kit.session(), game = Kit.game })
  U.wait(20)
  for index, entry in ipairs(start.ENTRIES) do if entry.id == "option" then start.cursor = index end end
  Kit.tap("a", 40)
  equal(layer(), "option", "START's tile opens")
end

local function shut()
  Kit.press("b", function() return layer() ~= "option" end, 6)
  equal(layer(), "start", "B goes back to")
  Kit.press("b", function() return not layer() end, 6)
end

local function width(text) return require("src.ui.game3.frlg_font").measure(text) end

-- No row is lost and none is there twice.
local function rows()
  open()
  if not shot("cover") then return shut() end
  local engine, here, count = {}, {}, 0
  local pages = require("src.ui.game3.option_rows")
  local all = pages.build(menu()._st.ctx)
  for _, row in ipairs(all) do engine[row.id] = true end
  -- And those that a mod adds to its first page, such as Vivid Worlds'.
  for _, row in ipairs(pages.group(all, function() end)) do
    if not (row.group or engine[row.id]) then engine[row.id] = "added" end
  end
  for number, list in ipairs(ours.sections) do
    local names = {}
    for at, row in ipairs(list) do
      check(engine[row.id] and not here[row.id], row.id .. " is one of the engine's, once")
      here[row.id], names[at], count = true, row.id, count + 1
    end
    print("[padoptions]", Sections.LIST[number].name, table.concat(names, " "))
  end
  for id, from in pairs(engine) do
    check(here[id], id .. " is in a section")
    if from ~= "added" and (id:find("^adv_") or not id:find("[%.:]")) then
      check(Words.HELP[id], id .. " has its line of help")
    end
  end
  check(count > 30, count .. " rows")
  shut()
end

local function help()
  local function fits(text, what)
    local lines = 0
    for line in text:gmatch("[^\n]+") do
      lines = lines + 1
      check(width(line) <= ROOM, ("%s: %d pixels, \"%s\""):format(what, width(line), line))
    end
    check(lines <= 2, what .. " has two lines at most")
  end
  for id, text in pairs(Words.HELP) do fits(text, id) end
  for _, section in ipairs(Sections.LIST) do fits(section.hint, section.id) end
end

-- All the values of the row under the cursor, going right until the first
-- one comes back, and then left to where it was.
local function goRound(row)
  local first, seen, count = ours:textOf(row), {}, 0
  local text = first
  repeat
    seen[text], count = true, count + 1
    Kit.tap("right", 3)
    text = ours:textOf(row)
  until seen[text] or count == MOST
  equal(text, first, row.id .. " goes round " .. count)
  Kit.tap("left", 3)
  local last = ours:textOf(row)
  check(count == 1 or last ~= first and seen[last], row.id .. " goes left to " .. last)
  Kit.tap("a", 3)
  equal(ours:textOf(row), first, "and A changes " .. row.id)
  return seen, count
end

local function isSwitch(row, seen, count)
  local strings = require("src.core.Strings")
  if row.id == "musicVol" or row.id == "sfxVol" then return end
  local isPair = count == 2 and seen[strings("ON")] and seen[strings("OFF")]
  for text in pairs(seen) do
    if text == strings("ON") or text == strings("OFF") then
      equal(ours.screen:shapeOf(row, text), isPair and "switch" or "text", row.id .. " on " .. text .. " is")
    end
  end
end

local function volume(row)
  while ours:textOf(row) ~= "7" do Kit.tap("right", 3) end
  Kit.tap("left", 3)
  equal(ours:textOf(row), "6", row.id .. " goes down to")
  Kit.tap("right", 3)
end

local function change(row)
  if not row.step or LEFT_ALONE[row.id] then return end
  if row.id == "musicVol" or row.id == "sfxVol" then return volume(row) end
  isSwitch(row, goRound(row))
end

local function page(number)
  local list, name = ours.sections[number], Sections.LIST[number].id
  equal(ours.open, number, "on " .. name)
  shot("page-" .. name)
  if not ours then return end
  for at = 1, #list do
    equal(ours.chosen, at, "the cursor of " .. name .. " is on")
    if (Words.HELP[list[at].id] or ""):find("\n") then shot("help-" .. list[at].id:gsub("%.", "-")) end
    change(list[at])
    if at == #list and at > Screen.SEEN then shot("page-" .. name .. "-end") end
    Kit.tap("down", 3)
  end
  equal(ours.chosen, 1, "and past the last on")
end

local function values()
  open()
  shot("cover")
  ours.open = 1
  local written, write = 0, Kit.game.writeOptions
  function Kit.game.writeOptions(...)
    written = written + 1
    return write(...)
  end
  Kit.tap("a", 10)
  for number in ipairs(Sections.LIST) do
    if #ours.sections[number] > 0 then
      page(number)
      Kit.tap("r", 6)
    end
  end
  equal(ours.open, 1, "R goes round to")
  Kit.tap("l", 6)
  equal(ours.open, #Sections.LIST, "and L back to")
  Kit.game.writeOptions = nil
  check(written > 50, written .. " changes were written")
  Kit.tap("b", 6)
  check(not ours.isInside, "B goes to the cover")
  shut()
end

local function to(id)
  for number, list in ipairs(ours.sections) do
    for at, row in ipairs(list) do
      if row.id == id then
        ours.open, ours.isInside = number, true
        ours.chosen = at
        return row
      end
    end
  end
end

-- What a row opens, and back.
local function opens(id, isLayer)
  to(id)
  Kit.tap("a", 40)
  if isLayer then check(layer() ~= "option", id .. " opens " .. tostring(layer())) end
  Kit.shot("padoptions-opens-" .. id)
  Kit.press("b", function() return layer() == "option" and not require("src.ui.game3.shaderfx_menu").isOpen() end, 8)
  U.wait(20)
  shot("back-from-" .. id)
end

local function others()
  open()
  shot("cover")
  opens("controls", true)
  opens("mods", true)
  opens("shaderfx")
  shut()
end

-- On the cover the arrows go round, over a place with nothing.
local function cover()
  open()
  shot("cover")
  ours.open = 1
  local seen, count = {}, 0
  while not seen[ours.open] do
    seen[ours.open], count = true, count + 1
    check(#ours.sections[ours.open] > 0, Sections.LIST[ours.open].name .. " has rows")
    Kit.tap("right", 6)
  end
  Kit.tap("down", 6)
  check(ours.open > 5, count .. " along the first line, and down is " .. Sections.LIST[ours.open].name)
  shot("cover-second-line")
  shut()
end

-- SCREENS on CLASSIC gives Emerald's back, from the next time on.
local function classic()
  open()
  shot("cover")
  to("adv_across_the_sea.screens")
  Kit.tap("right", 10)
  shot("classic-chosen")
  shut()
  open()
  shot("classic", true)
  Kit.press("b", function() return layer() == "start" end, 6)
  Kit.press("b", function() return not layer() end, 6)
  for _, row in ipairs(require("src.ui.game3.option_rows").build(menu()._st.ctx)) do
    if row.id == "adv_across_the_sea.screens" then row.step(menu()._st.ctx, 1) end
  end
end

-- From the title, before there is a game.
local function atTitle()
  Kit.game:saveGame()
  Kit.game.softResetRequested = true
  Kit.waitFor(function() return Kit.game.phase ~= "field" end)
  Kit.atTitle()
  local boot = Kit.game.boot.custom
  check(Kit.press("start", function() return boot.menu end, 400), "the main menu")
  U.wait(60)
  Kit.press("down", function() return boot.menu.items[boot.menu.cursor] == "OPTION" end, 6)
  Kit.tap("a", 60)
  equal(boot.menu.state, "options", "OPTION opens the")
  if not shot("title-cover") then return end
  Kit.tap("a", 10)
  shot("title-page")
  local row = to("battleStyle")
  local before = ours:textOf(row)
  Kit.tap("right", 6)
  check(ours:textOf(row) ~= before, "a row changes before there is a game")
  Kit.tap("left", 6)
  Kit.press("b", function() return boot.menu.state == "input" end, 60)
  equal(boot.menu.state, "input", "B goes back to the main menu's")
end

local function begin()
  find()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
end

return Kit.run("padoptions", { begin, rows, help, cover, values, others, classic, atTitle })
