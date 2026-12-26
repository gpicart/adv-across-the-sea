-- What the POKéPAD keeps of Hoenn's POKéNAV (docs/dev/pokepad-plan.md): its
-- map is MAP and its calls are PHONE, so what is left are CONDITION and
-- RIBBONS, a tile each.  They are the engine's own screens, opened with no
-- main menu before them, and leaving them goes back to the POKéPAD.
--
-- START's list says nothing of a POKéNAV while there is a POKéPAD: a mod that
-- gives its row up to the POKéNAV, as adv_dexnav does, keeps it.
local PadNav = {}
PadNav.__index = PadNav

PadNav.ROW = "pokenav"

-- `isOn(menu)`: whether that menu is going to be a POKéPAD.
function PadNav.new(engine, isOn)
  return setmetatable({ engine = engine, isOn = isOn, isOwned = false }, PadNav)
end

local function without(items, id)
  local out = {}
  for _, item in ipairs(items) do
    if item.id ~= id then out[#out + 1] = item end
  end
  return out
end

-- Taken out of the list before the other mods see it, and not after.
function PadNav:install(hooks)
  local menu = self.engine.StartList
  hooks:wrap("ui.start_menu.items", function(next, game, items)
    if type(items) ~= "table" or not self.isOn(menu) then return next(game, items) end
    local kept = without(items, PadNav.ROW)
    self.isOwned = #kept < #items
    return next(game, kept)
  end)
end

-- CONDITION's own menu ends in the POKéNAV's main menu: here it ends.
local function endHere(screen, exit)
  local callback, loopTask = screen.callback, screen.loopTask
  local isLeaving = false
  function screen.returnToMain() isLeaving = true end
  function screen.callback(this, input)
    local result = not isLeaving and callback(this, input)
    return isLeaving and exit or result
  end
  function screen.loopTask(this, step)
    if not isLeaving then return loopTask(this, step) end
  end
end

-- The first screen comes from black with the POKéNAV's frame, which the main
-- menu does for the others.
local function fadeAllOnce(shell)
  local fade = shell.fade
  function shell.fade(this)
    shell.fade = nil
    return fade(this, "from_black_all")
  end
end

-- The POKéNAV on that screen, without its main menu.
function PadNav:open(session, first)
  local nav = self.engine.Pokenav
  local shell = nav.show({ session = session, onClose = function() self.engine.Fade.clear() end })
  local setActiveMenu, isOpen = shell.setActiveMenu, false
  function shell.setActiveMenu(this, id)
    local screen = isOpen and id or first
    if screen:find("^main_menu") then return false end -- the engine shuts it down
    if not isOpen then
      isOpen = true
      fadeAllOnce(this)
      self.engine.Kit.playSe("SE_POKENAV_ON")
    end
    local isThere = setActiveMenu(this, screen)
    if screen == nav.MENU.CONDITION_MENU then endHere(this.screen, nav.EXIT) end
    return isThere
  end
  -- The ribbons' list has the line of help down already.
  if first == nav.MENU.RIBBONS_MON_LIST then shell.headerY = 32 end
end

-- The rows of a player who has the POKéNAV: CONDITION, and RIBBONS once a
-- POKéMON has one.
function PadNav:addRows(entries, session)
  if not self.isOwned then return end
  local MENU = self.engine.Pokenav.MENU
  local function add(id, label, screen)
    entries[#entries + 1] = { id = id, label = label, onSelect = function() self:open(session, screen) end }
  end
  add("condition", "CONDITION", MENU.CONDITION_MENU)
  if self.engine.Ribbons.anyMonHasRibbon(session) then add("ribbons", "RIBBONS", MENU.RIBBONS_MON_LIST) end
end

return PadNav
