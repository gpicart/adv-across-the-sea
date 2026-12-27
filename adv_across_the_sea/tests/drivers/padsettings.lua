-- What OPTIONS opens, on the POKéPAD: CONTROLS sets, swaps, clears and resets
-- keys; MODS turns one off and on, moves it, shows its options and walks the
-- three tabs; SHADER FX shows its lists.  Fails where the drawing is not
-- ours.  Leaves the keys and the mods as they were.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padsettings.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local RIGHT = 227 -- where the paper ends

local function controls() return require("src.ui.game3.controls_menu") end
local function manager() return require("src.ui.game3.mod_manager") end
local function shaders() return require("src.ui.game3.shaderfx_menu") end
local function options() return require("src.ui.game3.rse.option_menu") end
local function mods() return manager()._mgr end
local function layer() return M.Stack.top() and M.Stack.top().id end

local painted, farthest
local function watch()
  for path, found in pairs(package.loaded) do
    path = tostring(path)
    if path:find("adv_across_the_sea.*PadFrame$") then
      local draw = found.draw
      function found.draw(...)
        painted = true
        return draw(...)
      end
    end
    if path:find("adv_across_the_sea.*PadPieces$") then
      local draw = found.drawKeys
      function found.drawKeys(...)
        farthest = draw(...)
        return farthest
      end
    end
  end
end

local function shot(what)
  painted, farthest = false, 0
  Kit.shot("padsettings-" .. what)
  check(painted, "the POKéPAD draws " .. what)
  check(farthest <= RIGHT, ("its buttons fit: %d"):format(farthest))
end

local function begin()
  watch()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  options().show({ session = Kit.session(), game = Kit.game })
  U.wait(20)
end

local function open(id)
  for _, row in ipairs(require("src.ui.game3.option_rows").build(options()._st.ctx)) do
    if row.id == id then row.activate(options()._st.ctx) end
  end
  U.wait(10)
end

local function key(name)
  Kit.game:keypressed(name)
  U.wait(2)
  Kit.game:keyreleased(name)
  U.wait(4)
end

local function toButton(id)
  local menu = controls()._bm
  Kit.press("down", function() return menu.items[menu.index].button.id == id end, 14)
  return menu.items[menu.index]
end

local function bindings()
  local before = Kit.game.options.bindings
  open("controls")
  shot("controls")
  local row = toButton("a")
  Kit.tap("a", 6)
  shot("controls-waiting")
  key("k")
  equal(row.right, "K/A", "A is on")
  Kit.tap("select", 6)
  equal(row.right, "Z/A", "SELECT gives back")
  toButton("speedUp")
  shot("controls-end")
  Kit.tap("start", 6)
  shot("controls-reset")
  equal(controls()._confirm.index, 2, "it asks, on NO")
  Kit.tap("left", 6)
  equal(controls()._confirm.index, 1, "left goes to YES")
  Kit.tap("a", 6)
  check(not controls()._confirm and Kit.game.options.bindings == nil, "and all are the game's")
  Kit.game.options.bindings = before
  Kit.tap("b", 10)
  equal(layer(), "option", "B goes back to")
end

local function to(test)
  return Kit.press("down", function()
    local row = mods():focusedRow()
    return row and test(row)
  end, 60)
end

local function isMod(id) return function(row) return row.mod and row.mod.id == id end end
local function isLabel(text) return function(row) return tostring(row.label):find(text, 1, true) end end

local function enabled(id) return mods().byId[id].enabled and true or false end

local function toggling(id)
  to(isMod(id))
  local was = enabled(id)
  Kit.tap("select", 6)
  if mods().overlay then Kit.tap("a", 6) end
  equal(enabled(id), not was, "SELECT changes " .. id)
  shot("mods-waits")
  Kit.tap("start", 6)
  equal(mods().screen, "apply", "START goes to")
  shot("mods-changes")
  to(isLabel("DISCARD"))
  Kit.tap("a", 6)
  equal(enabled(id), was, "DISCARD puts back " .. id)
  shot("mods-notice")
  Kit.press("b", function() return mods().screen == "list" end, 4)
end

local function detail(id)
  to(isMod(id))
  Kit.tap("a", 6)
  shot("mods-detail")
  for _ = 1, 40 do Kit.tap("right", 2) end
  shot("mods-detail-end")
  local at = mods().descScroll
  Kit.tap("left", 4)
  U.wait(4)
  check(at == 1 or mods().descScroll == at - 1, "what it says stops at its end: " .. at)
  if to(isLabel("PERMISSIONS")) then
    Kit.tap("a", 6)
    shot("mods-permissions")
    Kit.tap("b", 6)
  end
  if to(isLabel("LOAD #")) then shot("mods-order") end
  Kit.press("b", function() return mods().screen == "list" end, 4)
end

-- One of the options of a mod, if any has them.
local function ownOptions()
  for _, mod in ipairs(mods().status.available) do
    if mod.enabled and mods():schemaFor(mod) then
      to(isMod(mod.id))
      Kit.tap("a", 6)
      to(isLabel("OPTIONS"))
      Kit.tap("a", 6)
      equal(mods().screen, "options", mod.id .. " has")
      shot("mods-options")
      check(farthest > 0, "they are drawn, down to the buttons")
      local row = mods().optionRows[1]
      local before = row.value(mods().game)
      Kit.tap("right", 4)
      check(row.value(mods().game) ~= before, "right changes " .. row.id)
      Kit.tap("left", 4)
      equal(row.value(mods().game), before, "and left puts it back")
      Kit.press("up", function() return mods().cursor == #mods().optionRows end, 3)
      shot("mods-options-end")
      Kit.press("b", function() return mods().screen == "list" end, 6)
      return
    end
  end
end

local function tabs()
  Kit.tap("right", 6)
  equal(mods().tab, 2, "PROFILES is tab")
  shot("mods-profiles")
  to(isLabel("SAVE CURRENT"))
  shot("mods-profiles-save")
  mods().status.errors = { "one: attempt to index a nil value (field 'here') at src/Thing.lua:12",
    ("another: "):rep(60) }
  Kit.tap("right", 6)
  shot("mods-errors")
  Kit.tap("up", 6)
  shot("mods-errors-end")
  mods().status.errors = {}
  shot("mods-no-errors")
  Kit.tap("right", 6)
end

local function holding()
  local shown, steps = mods(), 0
  local move = shown.moveCursor
  function shown.moveCursor(...)
    steps = steps + 1
    return move(...)
  end
  U.hold(Kit.game, "down", 60)
  U.wait(4)
  shown.moveCursor = nil
  check(steps > 3, "down goes on while it is held: " .. steps)
end

local function asking()
  local answer
  mods():openConfirm({ "Advance Fairy NEEDS THIS.", "DISABLE BOTH?" }, function() answer = true end)
  shot("mods-asks")
  Kit.tap("right", 4)
  equal(mods().overlay.index, 2, "right goes to NO")
  Kit.tap("left", 4)
  Kit.tap("a", 6)
  equal(answer, true, "and left to YES")
end

local function managing()
  open("mods")
  shot("mods")
  equal(#mods().status.available > 0, true, "there are mods")
  holding()
  asking()
  toggling("adv_across_the_sea")
  detail("adv_across_the_sea")
  ownOptions()
  tabs()
  manager()._prompt = { kind = "qty", title = "HOW MANY?", value = 5, max = 99 }
  shot("mods-how-many")
  Kit.tap("b", 6)
  Kit.press("b", function() return not manager().open end, 6)
  equal(layer(), "option", "B goes back to")
end

local function filters()
  open("shaderfx")
  shot("shaders")
  local states = shaders()._st.states
  local real = states[1].items
  states[1].items = { real[1], { label = "crt-royale-with-a-very-long-name-of-a-file.slangp" },
    { label = "lcd-grid", right = "CONVERT", muted = true }, real[#real] }
  Kit.tap("down", 6)
  shot("shaders-many")
  states[1].items = real
  local ChoiceBox = require("src.ui.ChoiceBox")
  local answer
  shaders()._st.host.stack:push(ChoiceBox.new(shaders()._st.host, function(yes) answer = yes end, { defaultNo = true }))
  shot("shaders-asks")
  Kit.tap("left", 6)
  Kit.tap("a", 30)
  equal(answer, true, "left and A say yes")
  Kit.press("b", function() return not shaders().isOpen() end, 6)
  equal(layer(), "option", "B goes back to")
end

return Kit.run("padsettings", { begin, bindings, managing, filters })
