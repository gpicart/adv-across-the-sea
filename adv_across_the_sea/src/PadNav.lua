-- What the POKéPAD keeps of Hoenn's POKéNAV (docs/dev/pokepad-plan.md): its
-- map is MAP and its calls are PHONE, so what is left are CONDITION and
-- RIBBONS, one tile for the two.  It opens src/PadContests.lua, or, with
-- SCREENS on CLASSIC, the engine's own menu of CONDITION with RIBBONS as one
-- more line, and leaving it goes back to the POKéPAD.
--
-- START's list says nothing of a POKéNAV while there is a POKéPAD: a mod that
-- gives its row up to the POKéNAV, as adv_dexnav does, keeps it.
local PadNav = {}
PadNav.__index = PadNav

PadNav.ROW = "pokenav"
-- RIBBONS in the menu, counted from 0.
PadNav.RIBBONS_LINE = 2

-- `isOn(menu)`: whether that menu is going to be a POKéPAD.
-- `contests`: src/PadContests.lua, for while `hasScreens()`; without it the
-- game's own screens come.
function PadNav.new(engine, isOn, contests, hasScreens)
  return setmetatable({ engine = engine, isOn = isOn, contests = contests, hasScreens = hasScreens, isOwned = false },
    PadNav)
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

-- `items` with one more before the last, CANCEL.
local function withRibbons(items, ribbons)
  local out = {}
  for index, item in ipairs(items) do out[index] = item end
  table.insert(out, #out, ribbons)
  return out
end

-- The engine keeps what its menus have in tables of its own: CONDITION's has
-- RIBBONS only while ours is asked.
local function newAsk(menu)
  local CONDITION = menu.TYPE.CONDITION
  local items = withRibbons(menu.ITEMS[CONDITION], menu.ITEM.RIBBONS)
  return function(work, ...)
    local ownItems, ownLast = menu.ITEMS[CONDITION], menu.LAST_CURSOR[CONDITION]
    menu.ITEMS[CONDITION], menu.LAST_CURSOR[CONDITION] = items, #items - 1
    local result = work(...)
    menu.ITEMS[CONDITION], menu.LAST_CURSOR[CONDITION] = ownItems, ownLast
    return result
  end
end

-- The picture of the line is the one of the main menu.
local function addLabel(screen, menu)
  local labels = screen.labels
  function screen.labels(this)
    local own = labels(this)
    if this.menuType ~= menu.TYPE.CONDITION then return own end
    local main = this:ribbonLabels()
    return { items = withRibbons(own.items, main.items[#main.items - 1]), yStart = main.yStart, deltaY = main.deltaY }
  end
end

-- A on RIBBONS: their list, or the game's words when nobody has one.
local function chooseRibbons(screen, menu, nav)
  if not screen.shell.hasAnyRibbons then
    screen.handler = "cant_ribbons"
    return menu.FUNC.NO_RIBBON_WINNERS
  end
  screen.helpBarIndex, screen.targetMenuId = menu.HELPBAR.RIBBONS_MON_LIST, nav.MENU.RIBBONS_MON_LIST
  return menu.FUNC.OPEN_FEATURE
end

-- CONDITION's menu, with RIBBONS, and with its end where the main menu would
-- come.
function PadNav:extend(screen)
  local menu, nav = self.engine.NavMenu, self.engine.Pokenav
  local callback, loopTask, ask = screen.callback, screen.loopTask, newAsk(menu)
  local isLeaving = false
  addLabel(screen, menu)
  function screen.ribbonLabels() return self.engine.NavGfx.manifest().menus[menu.TYPE.UNLOCK_MC_RIBBONS] end
  function screen.returnToMain() isLeaving = true end
  function screen.callback(this, input)
    if this.handler == "condition" and this.currMenuItem == menu.ITEM.RIBBONS and (input.new or {}).a then
      return chooseRibbons(this, menu, nav)
    end
    local result = not isLeaving and ask(callback, this, input)
    return isLeaving and nav.EXIT or result
  end
  function screen.loopTask(this, step)
    if not isLeaving then return loopTask(this, step) end
  end
end

-- The first screen comes from black with the POKéNAV's frame, which the main
-- menu does for the others.
function PadNav.fadeAllOnce(shell)
  local fade = shell.fade
  function shell.fade(this)
    shell.fade = nil
    return fade(this, "from_black_all")
  end
end

-- The POKéNAV with CONDITION's menu in place of the main one.
function PadNav:open(session)
  if self.hasScreens() then return self.contests:open(session) end
  local nav, menu = self.engine.Pokenav, self.engine.NavMenu
  local shell = nav.show({ session = session, onClose = function() self.engine.Fade.clear() end })
  local setActiveMenu, isOpen = shell.setActiveMenu, false
  function shell.setActiveMenu(this, id)
    local isMain = id:find("^main_menu") ~= nil
    if not isOpen then
      isOpen = true
      PadNav.fadeAllOnce(this)
      self.engine.Kit.playSe("SE_POKENAV_ON")
    end
    local isThere = setActiveMenu(this, isMain and nav.MENU.CONDITION_MENU or id)
    if isMain or id == nav.MENU.CONDITION_MENU then self:extend(this.screen) end
    if id == nav.MENU.MAIN_MENU_CURSOR_ON_RIBBONS then
      this.screen.cursorPos, this.screen.currMenuItem = PadNav.RIBBONS_LINE, menu.ITEM.RIBBONS
    end
    return isThere
  end
end

-- The row of a player who has the POKéNAV.
function PadNav:addRows(entries, session)
  if not self.isOwned then return end
  entries[#entries + 1] = { id = "contests", label = "CONTESTS", onSelect = function() self:open(session) end }
end

return PadNav
