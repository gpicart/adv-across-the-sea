-- Chooses who battles beside an ally on the team's screen
-- (src/PartnerChoice.lua), by the buttons.
--
--   dofile(HERE .. "partner_kit.lua")(Kit, name, { 3, 1, 5 })
local CONFIRM = 7

return function(Kit, name, places)
  local menu = require("src.ui.game3.party_menu")
  local function to(place) Kit.press("down", function() return menu.cursor == place end, 9) end
  Kit.check(Kit.press("a", function() return menu.open end, 900), name .. ": the team opens")
  Kit.U.wait(40)
  Kit.shot(name .. "-choice-1")
  Kit.press("a", function() return menu.mode == "choose_multi" end, 9)
  Kit.tap("b", 10)
  Kit.check(menu.open and menu.mode == "message", name .. ": nobody leaves")
  Kit.shot(name .. "-choice-2-waits")
  Kit.press("a", function() return menu.mode == "choose_multi" end, 9)
  to(places[1])
  Kit.tap("a", 10)
  Kit.tap("a", 10)
  Kit.equal(#menu.chosenOrder(), 1, name .. ": one is chosen")
  Kit.tap("b", 10)
  Kit.equal(#menu.chosenOrder(), 0, name .. ": and B takes it back")
  for _, place in ipairs(places) do
    to(place)
    Kit.tap("a", 10)
    Kit.tap("a", 10)
  end
  Kit.equal(table.concat(menu.chosenOrder(), " "), table.concat(places, " "), name .. ": in that order")
  Kit.shot(name .. "-choice-3-chosen")
  to(CONFIRM)
  Kit.tap("a", 10)
end
