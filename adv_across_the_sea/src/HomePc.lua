-- What the PC of a house of the player's has besides, over the row that turns
-- it off: DECORATE and HIRE.
local HomePc = {}

local CHILD, ROOT = "rse_child", "root" -- pages of the engine's PC
local SELECT = 5 -- SE_SELECT

-- `engine`: Audio and PcMenu; `isHome()`: whether the PC is one of those;
-- `rows`: { id, label, open(session, done) }.
function HomePc.install(engine, isHome, rows)
  local menu = engine.PcMenu
  local rootEntries, handleInput = menu._rootEntries, menu.handleInput
  local isPlain = false -- without the new rows

  function menu._rootEntries(...)
    local own = rootEntries(...)
    if isPlain or not isHome() then return own end
    local out = { unpack(own) }
    for _, row in ipairs(rows) do table.insert(out, #out, row) end
    return out
  end

  local function open(row)
    engine.Audio.playSe(SELECT)
    menu.mode = CHILD
    row.open(menu._session, function() menu.mode = ROOT end)
  end

  -- A script that asks which PC it is counts the rows it knows.
  local function choose(input, ...)
    isPlain, menu.cursor = true, menu.cursor - #rows
    local result = handleInput(input, ...)
    isPlain = false
    return result
  end

  function menu.handleInput(input, ...)
    local all = menu._rootEntries()
    if menu.mode == ROOT and menu.open and isHome() and input:wasPressed("a") then
      if all[menu.cursor].open then return open(all[menu.cursor]) end
      if menu.cursor == #all then return choose(input, ...) end
    end
    return handleInput(input, ...)
  end
end

return HomePc
