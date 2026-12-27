-- AUTOSAVE's copy (src/AutoSave.lua) and its row in the title's menu
-- (src/AutoSaveRow.lua), against small stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local AutoSave, AutoSaveRow = Kit.module("AutoSave"), Kit.module("AutoSaveRow")

local written, disk, stored = 0, nil, nil
local function save(at, name)
  return { name = name or "MAY", trainerId = 7, secretId = 9, playTime = { hours = 2, minutes = 5 },
    meta = { savedAt = at, playthroughId = "one" } }
end
local SaveData = {
  save = function() written = written + 1 return true end,
  load = function() return disk end,
  encode = function(value) return value end, decode = function(value) return value end,
  loadOptions = function() return "options" end, runMigrations = function() end,
  selectedPlaythroughId = function(from) return from.meta and from.meta.playthroughId or "one" end,
}
local loaded
local Game = { _handleBootAction = function() loaded = SaveData.load() end }
local engine = { SaveData = SaveData, Game = Game, Map = {}, GameVersion = { get = function() return "emerald" end },
  SaveMenu = { locationName = function() return "ROUTE 117" end } }
local storage = { writeBytes = function(_, _, _, bytes) stored = bytes return true end,
  readBytes = function() return stored end }

local isOn, isAllowed, now = true, true, save(20)
local game = { quickSaveAllowed = function() return isAllowed end,
  saveGame = function() return SaveData.save(now) end }
now.options = "live"
local listeners, step = {}, nil
local auto = AutoSave.new(engine, Kit.module("GameCopy").new(engine), storage, function() return isOn end)
auto:install({ on = function(_, name, run) listeners[name] = run end },
  { wrap = function(_, _, run) step = function() run(function() end, game) end end })

step()
t.equal(stored, nil, "nothing to keep yet")
listeners["map.entered"]()
isAllowed = false
step()
t.equal(stored, nil, "not while the game would not let one save")
isAllowed = true
step()
t.check(stored and stored.place == "ROUTE 117" and stored.save.name == "MAY", "a new map is kept")
t.equal(stored.save.options, nil, "without the options, which have a file of their own")
t.equal(written, 0, "and the player's save is not written")
stored = nil
step()
t.equal(stored, nil, "once")
engine.Map._nextEnterVia = "continue"
listeners["map.entered"]()
step()
t.equal(stored, nil, "continuing is not news")
isOn = false
listeners["battle.ended"]()
step()
t.equal(stored, nil, "OFF")
isOn = true
step()
t.check(stored, "a battle is kept")

disk = save(10)
t.check(auto:newer(), "newer than the save")
disk = save(20)
t.equal(auto:newer(), nil, "not newer")
disk = save(10, "BRENDAN")
t.equal(auto:newer(), nil, "another game's")
disk = nil
t.check(auto:newer(), "with no save at all")

-- Continuing from it, once.
disk = save(10)
auto:choose(auto:newer())
Game._handleBootAction(game, { action = "continue" })
t.check(loaded == stored.save and loaded.options == "options", "the copy is what is continued")
Game._handleBootAction(game, { action = "continue" })
t.equal(loaded, disk, "and the next time it is the save")
auto:choose(auto:newer())
Game._handleBootAction(game, { action = "new_game" })
t.equal(loaded, disk, "a new game forgets it")

-- The row.
local font = { measure = function(words) return #words * 6 end }
t.equal(AutoSaveRow.words(stored, font), "ROUTE 117  2:05", "where and when")
t.equal(AutoSaveRow.words({ place = ("X"):rep(30), save = stored.save }, font), "2:05", "a long name leaves the time")
local drawn = {}
font.draw = function(words) drawn[#drawn + 1] = words end
engine.Font, engine.RomText = font, { plain = function(key) return assert(key) end }
engine.MainMenu = {
  new = function()
    return setmetatable({ items = { "CONTINUE", "NEW_GAME" }, cursor = 1 }, { __index = engine.MainMenu })
  end,
  draw = function(menu)
    for _, id in ipairs(menu.items) do font.draw(engine.RomText.plain(id ~= "AUTOSAVE" and id or nil), 0, 0) end
  end,
  frame = function() return "the engine's" end, colors = function() return {} end, _fixScroll = function() end,
  _selected = function(menu) return menu.items[menu.cursor] end,
}
AutoSaveRow.install(engine, auto)
local menu = engine.MainMenu.new()
t.equal(table.concat(menu.items, " "), "CONTINUE AUTOSAVE NEW_GAME", "under CONTINUE")
t.equal(menu.cursor, 1, "which has the cursor")
menu:draw()
t.equal(table.concat(drawn, ","), "CONTINUE,ROUTE 117  2:05,AUTOSAVE,NEW_GAME", "drawn with its words")
menu.pal, menu.state = { fadeActive = function() return false end }, "a_pressed"
t.equal(menu:frame(), "the engine's", "CONTINUE is the engine's")
menu.cursor = 2
t.equal(menu:frame().action, "continue", "AUTOSAVE continues")
t.equal(auto.chosen, stored, "from the copy")
disk = save(30)
t.equal(#engine.MainMenu.new().items, 2, "without a copy worth it there is no row")

t.finish()
