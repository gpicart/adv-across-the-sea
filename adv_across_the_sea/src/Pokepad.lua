-- The POKéPAD (docs/dev/pokepad-plan.md): what START opens, in place of the
-- list.  The engine's menu is still the one that is open: its rows are the
-- truth, with those other mods add, and a tile runs its own row.  Only the
-- drawing and the buttons are ours.  The Safari Zone's, the Battle Frontier's
-- and the link rooms' short lists stay lists, on the same cover
-- (src/PadPlaces.lua), and saving (src/PadSave.lua), the bag
-- (src/PadBag.lua), the team (src/PadParty.lua) and the summary of a POKéMON
-- (src/PadSummary.lua) are on it too, and OPTIONS (src/PadOptions.lua) with
-- what it opens: CONTROLS (src/PadBindings.lua), MODS (src/PadMods.lua) and
-- SHADER FX (src/PadShaders.lua), buying in a shop (src/PadShop.lua), the
-- PC (src/PadPc.lua) with its BOXES of POKéMON (src/PadBoxes.lua), the
-- keyboard for names (src/PadNames.lua), remembering a move
-- (src/PadRelearn.lua), the POKéBLOCK CASE (src/PadPokeblocks.lua) and the
-- sign with the name of a place (src/PlaceSign.lua).  Of Hoenn's POKéNAV it
-- keeps two tiles (src/PadNav.lua), CONTESTS on a page of ours
-- (src/PadContests.lua).  MAP flies too (src/MapFlight.lua).
local folder = (...):gsub("[^.]+$", "")
local MapFlight = require(folder .. "MapFlight")
local MoveCategory = require(folder .. "MoveCategory")
local PadBag = require(folder .. "PadBag")
local PadBindings = require(folder .. "PadBindings")
local PadBoxes = require(folder .. "PadBoxes")
local PadContests = require(folder .. "PadContests")
local PadFrame = require(folder .. "PadFrame")
local PadListScreen = require(folder .. "PadListScreen")
local PadMods = require(folder .. "PadMods")
local PadNames = require(folder .. "PadNames")
local PadNav = require(folder .. "PadNav")
local PadOptions = require(folder .. "PadOptions")
local PadPages = require(folder .. "PadPages")
local PadParty = require(folder .. "PadParty")
local PadPc = require(folder .. "PadPc")
local PadPlaces = require(folder .. "PadPlaces")
local PadPokeblocks = require(folder .. "PadPokeblocks")
local PadRelearn = require(folder .. "PadRelearn")
local PadSave = require(folder .. "PadSave")
local PadScreen = require(folder .. "PadScreen")
local PadShaders = require(folder .. "PadShaders")
local PadShop = require(folder .. "PadShop")
local PadSummary = require(folder .. "PadSummary")
local PlaceSign = require(folder .. "PlaceSign")

local Pokepad = {}
Pokepad.__index = Pokepad

local ARROWS = { "up", "down", "left", "right" }
local TURNS = { { "l", -1 }, { "r", 1 } }
local BACK = { up = true, left = true }
-- The tiles whose page is one of ours too.
local PAGES = { bag = true, pokemon = true, option = true }

-- `own`: isOn(), whether the player wants it; hasScreens(), whether the bag, the
-- team, the summary, OPTIONS, shops and the PC go in it too; facts(), for the top bar; phone
-- (src/Phone.lua); today (src/Today.lua); radio (src/Radio.lua); split(), Advance Split's exports; hooks, the mod's;
-- limit (src/LevelLimit.lua).
function Pokepad.new(engine, own)
  -- What the window shows of the map past the game's own screen; the engine
  -- forgets it at every frame.
  local function darken(share) engine.Renderer.battleDim = share end
  local frame = PadFrame.new(engine.Font, own.facts, darken)
  local options = PadOptions.new(engine, frame, own.hasScreens)
  local function isPad(menu) return menu._kind == "normal" and not menu._tutorial and own.isOn() end
  local contests, categories = PadContests.new(engine, darken), MoveCategory.new(own.split)
  return setmetatable({ engine = engine, own = own, frame = frame, screen = PadScreen.new(frame),
    flight = MapFlight.new(engine),
    nav = PadNav.new(engine, isPad, contests, own.hasScreens),
    list = PadListScreen.new(frame), save = PadSave.new(engine, frame, own.isOn),
    bag = PadBag.new(engine, frame, own.hasScreens, categories),
    party = PadParty.new(engine, own.facts, darken, own.hasScreens, own.limit),
    options = options, bindings = PadBindings.new(engine, frame, own.hasScreens),
    mods = PadMods.new(engine, frame, own.hasScreens),
    shaders = PadShaders.new(engine, frame, function() return options.isOurs end),
    names = PadNames.new(engine, darken, own.hasScreens),
    blocks = PadPokeblocks.new(engine, frame, own.hasScreens), sign = PlaceSign.new(engine, own.hasScreens),
    relearn = PadRelearn.new(engine, darken, own.hasScreens, categories),
    shop = PadShop.new(engine, frame, own.hasScreens, categories),
    pc = PadPc.new(engine, frame, own.hasScreens),
    boxes = PadBoxes.new(engine, frame, own.hasScreens, own.limit),
    summary = PadSummary.new(engine, darken, own.hasScreens, categories, contests) }, Pokepad)
end

-- The rows this mod adds.  Wrapped by what is done with the list, not by the
-- engine's hook: the plain menu has no use for them.
function Pokepad:addRows(menu)
  local session, entries = menu._session, menu.ENTRIES
  entries[#entries + 1] = { id = "map", label = "MAP", onSelect = function() self.flight:open(menu, session) end }
  local phone = self.own.phone
  if phone and phone:hasContacts() then
    entries[#entries + 1] = { id = "phone", label = "PHONE", onSelect = function() phone:open(session) end }
  end
  local today = self.own.today
  if today then
    entries[#entries + 1] = { id = "today", label = "TODAY", onSelect = function() today:open() end }
  end
  local radio = self.own.radio
  if radio and radio:isHeld() then
    entries[#entries + 1] = { id = "radio", label = "RADIO", onSelect = function() radio:open() end }
  end
  self.boxes:addRow(entries, session)
  self.nav:addRows(entries, session)
end

local function indexOf(entries, id)
  for index, entry in ipairs(entries) do
    if id and entry.id == id then return index end
  end
end

function Pokepad:go(menu, entry)
  if entry == menu.cursor then return end
  menu.cursor = entry
  self.last = menu.ENTRIES[entry].id
  self.engine.Kit.playSe("SE_SELECT")
end

local function asked(input)
  for _, arrow in ipairs(ARROWS) do
    if input:wasPressed(arrow) then return arrow end
  end
end

-- On a short list the engine moves the cursor.
function Pokepad:walk(menu, arrow)
  menu.move(BACK[arrow] and -1 or 1)
  self.last = menu.ENTRIES[menu.cursor].id
end

function Pokepad:move(menu, input)
  local arrow = asked(input)
  if menu._confirmExit then
    if arrow then menu.move(1) end
    return
  end
  if not self.pages then return arrow and self:walk(menu, arrow) end
  if arrow then return self:go(menu, self.pages:step(menu.cursor, arrow)) end
  for _, turn in ipairs(TURNS) do
    if input:wasPressed(turn[1]) then return self:go(menu, self.pages:turn(menu.cursor, turn[2])) end
  end
end

function Pokepad:handleInput(menu, input)
  if input:wasPressed("a") then return menu.confirm() end
  if input:wasPressed("b") or input:wasPressed("start") then return menu.cancel() end
  self:move(menu, input)
end

-- The engine asks before it leaves for the title; its words, on one line.
function Pokepad:question(menu)
  if not menu._confirmExit then return end
  local plain = self.engine.RomText.plain
  return {
    text = (self.engine.Strings("RETURN TO MAIN\nMENU?"):gsub("\n", " ")), cursor = menu._confirmCursor,
    revealed = menu._prompt and menu._prompt.revealed, typing = menu.promptTyping(),
    answers = { plain("gText_Yes"), plain("gText_No") },
  }
end

-- How the Safari Zone goes, or the climb of the Battle Pyramid.
function Pokepad:state(menu)
  local safari, session = self.engine.Safari, menu._session
  if menu._kind == "pyramid" then return { floor = menu._ctx.pyramidFloor() } end
  if menu._kind ~= "safari" then return {} end
  local rules = safari.rseConfig(session) -- nil in Kanto's
  return { balls = safari.balls(session), steps = safari.steps(session),
    mostBalls = rules and rules.balls or safari.BALLS, mostSteps = rules and rules.steps or safari.STEPS }
end

function Pokepad:drawList(menu)
  local kind, state = menu._kind, self:state(menu)
  self.list:draw({ kind = kind, rows = PadPlaces.rows(kind, menu.ENTRIES), chosen = menu.cursor,
    facts = PadPlaces.facts(kind, state), floor = state.floor, question = self:question(menu) })
end

function Pokepad:draw(menu)
  if not menu.open then return end
  if not self.pages then return self:drawList(menu) end
  self.screen:draw({ pages = self.pages, entry = menu.cursor, question = self:question(menu) })
end

function Pokepad:suits(menu)
  local hasPage = menu._kind == "normal" or PadPlaces.KINDS[menu._kind]
  return menu.open and hasPage and not menu._tutorial and self.own.isOn()
end

-- The menu that was just opened is a POKéPAD from here on.
function Pokepad:take(menu, update)
  local isList = menu._kind ~= "normal"
  if not isList then self:addRows(menu) end
  self.pages = not isList and PadPages.new(menu.ENTRIES) or nil
  menu.cursor = indexOf(menu.ENTRIES, self.last) or isList and 1 or menu.cursor
  self.frame:open()
  function menu.draw() self:draw(menu) end
  function menu.handleInput(input) self:handleInput(menu, input) end
  function menu.update(dt)
    self.frame:tick(dt or 1 / 60)
    return update(dt)
  end
end

-- From gen1recomp 0.4.21 on, the engine darkens the screen between its START
-- menu and what a row opens, and back.  A page of ours is just turned.
function Pokepad:turnsPage(menu)
  local entry = menu.ENTRIES and menu.ENTRIES[menu.cursor]
  return menu.open and self.pages and self:suits(menu) and self.own.hasScreens()
    and entry and PAGES[entry.id] or false
end

function Pokepad:installTurns(menu)
  local fade = self.engine.Fade
  local begin = fade.begin
  function fade.begin(mode, speed, done, ...)
    local leaves = mode == fade.MODE.TO_BLACK and menu._fading
    local returns = mode == fade.MODE.FROM_BLACK and not done
    if not ((leaves or returns) and self:turnsPage(menu)) then return begin(mode, speed, done, ...) end
    fade.clear()
    if done then done() end
  end
end

-- Its functions are changed when it opens, and put back before the next time:
-- what other mods draw round the list has no place here.
function Pokepad:install()
  self.save:install()
  self.summary:install()
  self.bag:install()
  self.party:install()
  self.options:install()
  self.shop:install()
  self.bindings:install()
  self.mods:install()
  self.shaders:install()
  self.names:install()
  self.relearn:install()
  self.blocks:install()
  self.sign:install()
  self.pc:install()
  self.boxes:install()
  self.nav:install(self.own.hooks)
  local menu = self.engine.StartList
  self:installTurns(menu)
  local show, reset, plain = menu.show, menu.resetCursor, nil
  function menu.show(...)
    if plain then
      menu.draw, menu.update, menu.handleInput = plain.draw, plain.update, nil
      plain = nil
    end
    show(...)
    if not self:suits(menu) then return end
    plain = { draw = menu.draw, update = menu.update }
    self:take(menu, menu.update)
  end
  function menu.resetCursor(...)
    self.last = nil
    return reset(...)
  end
end

return Pokepad
