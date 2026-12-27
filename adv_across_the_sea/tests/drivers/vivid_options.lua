-- The options of Vivid Worlds (wilds_of_hoenn) on the POKéPAD: its page in
-- OPTIONS, on MODS, and the same ones by the list of mods.  Its folder,
-- unpacked from its own Release, goes after the driver:
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/vivid_options.lua <wilds_of_hoenn folder>
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ID, SHOWS, AMOUNT = "wilds_of_hoenn", "enabled", "spawn_amount"
local ours, drawn

local function menu() return require("src.ui.game3.rse.option_menu") end
local function manager() return require("src.ui.game3.mod_manager") end
local function layer() return M.Stack.top() and M.Stack.top().id end

local function watch()
  for path, found in pairs(package.loaded) do
    path = tostring(path)
    if path:find("adv_across_the_sea.*PadOptions$") then
      local draw = found.draw
      function found.draw(self)
        ours = self
        return draw(self)
      end
    end
    if path:find("adv_across_the_sea.*PadPieces$") then
      local draw = found.drawKeys
      function found.drawKeys(...)
        drawn = true
        return draw(...)
      end
    end
  end
end

local function shot(what)
  drawn = false
  Kit.shot("vivid-options-" .. what)
  check(drawn, what .. " is drawn, down to its buttons")
end

local function rowOf(rows, id)
  for at, row in ipairs(rows) do if row.id == id then return row, at end end
end

local function begin()
  watch()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  menu().show({ session = Kit.session(), game = Kit.game })
  U.wait(20)
end

-- As a player goes: to the tile MODS, in, and down to the row.
local function page()
  Kit.press("right", function() return #ours.sections == ours.open end, 1)
  while ours.open ~= #ours.sections do
    Kit.tap(ours.open <= 5 and "down" or "right", 6)
  end
  Kit.tap("a", 6)
  check(Kit.press("down", function() return ours:row().id == "woh_page" end, 12), "VIVID WORLDS is on MODS")
  Kit.shot("vivid-options-row")
  Kit.tap("a", 6)
  check(ours.page and #ours.page.rows > 10, "its page has its options: " .. #ours:rows())
  shot("page")
end

local function changing()
  local rows = ours.page.rows
  local row, at = rowOf(rows, "woh_" .. SHOWS)
  Kit.press("down", function() return ours.chosen == at end, 20)
  local text, count = ours:textOf(row), #rows
  Kit.tap("right", 6)
  check(ours:textOf(row) ~= text and #ours:rows() < count, ("off, %d of %d are left"):format(#ours:rows(), count))
  shot("page-off")
  Kit.tap("left", 6)
  equal(#ours:rows(), count, "on, there are again")
  Kit.press("up", function() return ours.chosen == #ours:rows() end, 20)
  shot("page-end")
  Kit.tap("b", 6)
  check(not ours.page and ours:row().id == "woh_page", "B goes back to its row")
end

local function byTheList()
  Kit.press("up", function() return ours:row().id == "mods" end, 12)
  Kit.tap("a", 20)
  local mods = manager()._mgr
  Kit.press("down", function()
    local row = mods:focusedRow()
    return row and row.mod and row.mod.id == ID
  end, 60)
  Kit.tap("a", 6)
  Kit.press("down", function() return tostring(mods:focusedRow().label):find("OPTIONS", 1, true) end, 20)
  Kit.tap("a", 6)
  equal(mods.screen, "options", "the list of mods has its")
  shot("list")
  local row, at = rowOf(mods.optionRows, AMOUNT)
  Kit.press("down", function() return mods.cursor == at end, 20)
  local text = row.value(mods.game)
  Kit.tap("right", 6)
  check(row.value(mods.game) ~= text, "right changes " .. row.label)
  shot("list-changed")
  Kit.tap("left", 6)
  Kit.press("b", function() return not manager().open end, 8)
  equal(layer(), "option", "B goes back to")
end

return Kit.run("vivid_options", { begin, page, changing, byTheList })
