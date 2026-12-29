-- DECORATE among the rows of the PC of a house of the player's, over the one
-- that turns it off.
local HomePc = {}

HomePc.ID = "decorate"
local LABEL = "DECORATE"
local CHILD, ROOT = "rse_child", "root" -- pages of the engine's PC
local SELECT = 5 -- SE_SELECT

-- `engine`: Audio and PcMenu; `decor`: src/HomeDecor.lua.
function HomePc.install(engine, decor)
  local menu = engine.PcMenu
  local rootEntries, handleInput = menu._rootEntries, menu.handleInput
  local isPlain = false -- without the new row

  function menu._rootEntries(...)
    local rows = rootEntries(...)
    if isPlain or not decor:here() then return rows end
    local out = { unpack(rows) }
    table.insert(out, #out, { id = HomePc.ID, label = LABEL })
    return out
  end

  local function open()
    engine.Audio.playSe(SELECT)
    menu.mode = CHILD
    decor:open(menu._session, function() menu.mode = ROOT end)
  end

  -- A script that asks which PC it is counts the rows it knows.
  local function choose(input, ...)
    isPlain, menu.cursor = true, menu.cursor - 1
    local result = handleInput(input, ...)
    isPlain = false
    return result
  end

  function menu.handleInput(input, ...)
    local rows = menu._rootEntries()
    if menu.mode == ROOT and menu.open and decor:here() and input:wasPressed("a") then
      if rows[menu.cursor].id == HomePc.ID then return open() end
      if menu.cursor == #rows then return choose(input, ...) end
    end
    return handleInput(input, ...)
  end
end

return HomePc
