-- AUTOSAVE's row in the title's menu, under CONTINUE: where the copy was made
-- and how long had been played.  It is there only when the copy is newer than
-- the save (AutoSave:newer), and the cursor starts on CONTINUE as always.
local AutoSaveRow = {}

local ID, LABEL = "AUTOSAVE", "AUTOSAVE"
local RIGHT, GAP = 0xD0, 8 -- the row's right edge, as in CONTINUE, in pixels

function AutoSaveRow.clock(save)
  local time = save.playTime or {}
  return ("%d:%02d"):format(tonumber(time.hours) or 0, tonumber(time.minutes) or 0)
end

-- The place and the time or, where they do not fit, the time alone.
function AutoSaveRow.words(copy, font)
  local clock = AutoSaveRow.clock(copy.save)
  local both = copy.place .. "  " .. clock
  local isShort = font.measure(both) <= RIGHT - font.measure(LABEL) - GAP
  return isShort and both or clock
end

local function add(menu, copy)
  local at = menu.items[1] == "CONTINUE" and 2 or 1
  table.insert(menu.items, at, ID)
  if at == 2 and menu.cursor >= at then menu.cursor = menu.cursor + 1 end
  menu.autosave = copy
  menu:_fixScroll()
end

-- The engine writes each row's name by its number among the game's texts, and
-- ours has none: while the menu is drawn, that says AUTOSAVE.
local function drawWith(engine, menu, draw)
  local text, font = engine.RomText, engine.Font
  local plain, write = text.plain, font.draw
  function text.plain(key, ...)
    if key == nil then return LABEL end
    return plain(key, ...)
  end
  function font.draw(words, x, y, ...)
    if words == LABEL then
      local own = AutoSaveRow.words(menu.autosave, font)
      write(own, x + RIGHT - font.measure(own), y, { colors = menu:colors().info })
    end
    return write(words, x, y, ...)
  end
  local ok, why = pcall(draw, menu)
  text.plain, font.draw = plain, write
  if not ok then error(why, 0) end
end

local function isChosen(menu)
  return menu.autosave and menu.state == "a_pressed" and menu:_selected() == ID and not menu.pal:fadeActive()
end

-- `autosave`: src/AutoSave.lua.
function AutoSaveRow.install(engine, autosave)
  local class = engine.MainMenu
  local new, draw, frame = class.new, class.draw, class.frame
  function class.new(...)
    local menu = new(...)
    local copy = autosave:newer()
    if copy then add(menu, copy) end
    return menu
  end
  function class.draw(menu)
    if menu.autosave then return drawWith(engine, menu, draw) end
    return draw(menu)
  end
  function class.frame(menu, ...)
    if not isChosen(menu) then return frame(menu, ...) end
    autosave:choose(menu.autosave)
    return { action = "continue" }
  end
end

return AutoSaveRow
