-- OPTIONS on the POKéPAD: where each row goes, and what the buttons do.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local OptionIcons = Kit.module("OptionIcons")
local OptionSections = Kit.module("OptionSections")
local OptionWords = Kit.module("OptionWords")
local PadOptions = Kit.module("PadOptions")
local PadPieces = Kit.module("PadPieces")

local NUMBER = {}
for number, section in ipairs(OptionSections.LIST) do NUMBER[section.id] = number end

local function ids(rows)
  local out = {}
  for index, row in ipairs(rows) do out[index] = row.id or row.label end
  return table.concat(out, " ")
end

local GROUPS = {
  { id = "group.adv_moves", members = { "adv_moves.fairy", "adv_moves.later" } },
  { id = "group.another", members = { "another.row" } },
}

-- The sections.
local sorted = OptionSections.sort({
  { id = "mods" }, { id = "speedMenu" }, { id = "adv_moves.later" }, { id = "textSpeed" }, { id = "another.row" },
  { id = "adv_moves.fairy" }, { label = "NAMELESS" }, { id = "adv_across_the_sea.levels" },
}, GROUPS)
t.equal(#sorted, 10, "a list for each section")
t.equal(ids(sorted[NUMBER.comfort]), "textSpeed speedMenu", "in our order")
t.equal(ids(sorted[NUMBER.moves]), "adv_moves.fairy adv_moves.later", "a new row of a page of ours goes with it")
t.equal(ids(sorted[NUMBER.mods]), "mods another.row NAMELESS", "and any other to MODS")
t.equal(ids(sorted[NUMBER.challenge]), "adv_across_the_sea.levels", "LEVELS is a challenge")

local seen = {}
for _, section in ipairs(OptionSections.LIST) do
  for _, id in ipairs(section.rows) do
    t.check(not seen[id], id .. " is in one section")
    t.check(OptionWords.HELP[id], id .. " has its line of help")
    seen[id] = true
  end
end
for id in pairs(OptionWords.IS_LONG) do t.check(OptionWords.HELP[id], id .. " is a row we know") end

-- The drawings.
local function isPicture(name, size)
  local picture = OptionIcons[name]
  if not t.check(picture and #picture.rows == size, name .. " has its lines") then return end
  for _, row in ipairs(picture.rows) do
    t.check(#row == size and not row:gsub("[.s]", ""):find("[^%w]"), name .. " is square")
    for letter in row:gmatch("[^.s]") do
      if not picture.colors[letter] then t.check(false, name .. " has no colour " .. letter) end
    end
  end
end
for _, section in ipairs(OptionSections.LIST) do
  isPicture(section.id, 28)
  isPicture("small_" .. section.id, 15)
end

-- What is in sight of a list.
for chosen, above in ipairs({ 0, 0, 0, 0, 1, 2, 3, 3, 3 }) do
  t.equal(PadPieces.above(chosen, 9, 6), above, "nine rows, on number " .. chosen)
end
t.equal(PadPieces.above(4, 5, 6), 0, "five rows fit")

-- The menu.
local isOn, isShader, written, opened, closed = true, false, 0, nil, 0
local stack = { _layers = {} }
local switch, style = "ON", 0
local function list()
  return {
    { id = "textSpeed", label = "TEXT", value = function() return "MID" end, step = function() return false end },
    { id = "battleScene", label = "SCENE", value = function() return switch end, step = function()
      switch = switch == "ON" and "OFF" or "ON"
      return true
    end },
    { id = "battleStyle", label = "FireRed's", value = function() return "FireRed's" end,
      step = function(_, by) style = (style + by) % 2 return true end },
    { id = "mods", label = "MODS", value = error, activate = function(context) opened = context end },
  }
end
local menu = { _st = {}, CART = {
  { id = "battleStyle", label = "style", key = "battleStyle", choices = { "a", "b" } },
} }
function menu.show()
  menu._st.ctx = { game = { writeOptions = function() written = written + 1 end }, options = {} }
  menu._st.pages = {}
  stack._layers = { { id = "option", fullscreen = true } }
end
function menu.close() menu._st.pages, closed = nil, closed + 1 end
function menu.update() end
function menu.draw() end
local passed
-- The page of a mod: its first row hides the second.
local vivid = {}
vivid[1] = { label = "SHOW", value = function() return "ON" end, step = function() vivid[2] = nil return true end }
vivid[2] = { label = "AMOUNT", step = function() return true end }
function menu.handleInput(input) passed = input end

local engine = {
  Font = {}, Kit = { playSe = function() end }, OptionMenu = menu, Stack = stack, StartList = { open = true },
  Strings = function(text) return text end, ShaderMenu = { isOpen = function() return isShader end },
  OptionPages = { GROUPS = GROUPS, build = list, group = function(rows, openPage)
    return { rows[4], { id = "group.another" }, { id = "vivid", label = "VIVID WORLDS", activate = function()
      openPage("VIVID WORLDS", vivid)
    end } }
  end },
  Options = { block = function() return { battleStyle = style } end },
  RomText = { plain = function(key) return "{COLOR 1}" .. key end },
}
local frame = { open = function() end, tick = function() end }
local options = PadOptions.new(engine, frame, function() return isOn end)
options:install()
local function press(button)
  menu.handleInput({ wasPressed = function(_, name) return name == button end, isDown = function() return false end })
end
local function at() return OptionSections.LIST[options.open].id .. (options.isInside and options.chosen or "") end

menu.show()
t.equal(at(), "comfort", "it opens on the cover")
t.equal(stack._layers[1].fullscreen, false, "with the map behind")
press("right")
t.equal(at(), "battle", "right goes over the places with nothing")
press("down")
t.equal(at(), "mods", "and down to the other line")
press("up")
press("a")
t.equal(at(), "battle1", "A goes in")
press("left")
t.equal(switch .. written, "OFF1", "left changes, and it is written")
press("a")
t.equal(switch .. written, "ON2", "so does A")
press("down")
t.equal(options:textOf(options:row()), "a", "the value in this game's words")
press("right")
t.equal(options:textOf(options:row()), "b", "changes")
press("down")
t.equal(at(), "battle1", "past the last is the first")
press("r")
t.equal(at(), "mods1", "R goes to the next with rows")
t.equal(options:textOf(options:row()), "----", "a value that fails")
press("right")
t.equal(opened, nil, "right opens nothing")
press("a")
t.equal(opened, menu._st.ctx, "A opens what the row opens")
press("down")
t.equal(options:row().label, "VIVID WORLDS", "a row that a mod adds to the first page is on MODS")
press("a")
t.equal(at() .. options:row().label, "mods1SHOW", "A opens its page")
press("r")
t.equal(options:row().label, "SHOW", "where R goes nowhere")
press("down")
t.equal(options:row().label, "AMOUNT", "down goes along it")
press("down")
press("right")
t.equal(#options:rows() .. written, "14", "a row of it changes, and hides another")
press("down")
t.equal(at(), "mods1", "one row is all there is")
press("b")
t.equal(at() .. options:row().label, "mods2VIVID WORLDS", "B goes back to its row")
press("r")
t.equal(at(), "comfort1", "past the last section is the first")
press("a")
t.equal(written, 4, "what did not change is not written")
isShader = true
press("b")
t.check(passed, "SHADER FX has its own buttons")
isShader = false
press("b")
t.equal(at() .. closed, "comfort0", "B goes to the cover")
isOn = false
press("b")
t.equal(closed, 1, "it is ours until it closes, and B closes it")
menu.show()
passed = nil
press("a")
t.check(passed and stack._layers[1].fullscreen == true, "on CLASSIC it is the engine's")

t.finish()
