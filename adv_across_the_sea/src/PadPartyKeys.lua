-- What each button does on the POKéPAD's team, by what the engine's party
-- menu is doing, and where its cursor goes.  What is not here has no drawing
-- (src/PadParty.lua).
local PadPartyKeys = {}

PadPartyKeys.READY = 7 -- the engine's place after the six, when several are chosen
PadPartyKeys.MOST = 6 -- actions in one column

local BACK, NONE = { "B", "Back" }, {}
local CHOOSE = { { "A", "Choose" }, BACK }
local READY = { { "A", "Ready" }, BACK }

-- While the cursor goes along the team.
local WALKS = {
  list = CHOOSE, choose = CHOOSE, battle_switch = CHOOSE, battle_faint = { { "A", "Choose" } },
  switch = { { "A", "Put it here" }, { "B", "Cancel" } }, softboiled = { { "A", "Give HP" }, { "B", "Cancel" } },
  use = { { "A", "Use" }, BACK }, give = { { "A", "Give" }, BACK }, move_tutor = { { "A", "Teach" }, BACK },
  choose_multi = { { "A", "Choose" }, { "START", "Ready" }, BACK },
}
-- While it does not.  A box covers the line of buttons in the last three.
local STAYS = { action = CHOOSE, item_action = CHOOSE, forget = CHOOSE, message = NONE, yesno = NONE,
  stat_growth = NONE }

function PadPartyKeys.knows(menu) return WALKS[menu.mode] ~= nil or STAYS[menu.mode] ~= nil end

function PadPartyKeys.walks(menu) return WALKS[menu.mode] ~= nil end

-- What the team was opened for, also while something is asked or said.
function PadPartyKeys.purpose(menu)
  return WALKS[menu.mode] and menu.mode or menu._previousMode
end

-- { button, what it does } each.  `isMachine`: a TM or an HM is in hand.
function PadPartyKeys.of(menu, isMachine)
  if menu.mode == "use" and isMachine then return WALKS.move_tutor end
  if menu.mode == "choose_multi" and menu.cursor == PadPartyKeys.READY then return READY end
  return WALKS[menu.mode] or STAYS[menu.mode]
end

-- The next place up (-1) or down (1), round the ends.  The engine has CANCEL
-- after the last one; here B leaves.
function PadPartyKeys.step(menu, by)
  local places, at = {}, nil
  local last = menu.mode == "choose_multi" and PadPartyKeys.READY or PadPartyKeys.READY - 1
  for place = 1, last do
    if place == PadPartyKeys.READY or menu._party[place] then places[#places + 1] = place end
    if place == menu.cursor then at = #places end
  end
  if #places == 0 then return menu.cursor end
  at = at or by < 0 and 1 or #places
  return places[(at - 1 + by) % #places + 1]
end

-- How many actions there are in each column.
function PadPartyKeys.half(count)
  return count > PadPartyKeys.MOST and math.ceil(count / 2) or count
end

-- The action beside this one, in the other column.
function PadPartyKeys.across(count, chosen)
  local half = PadPartyKeys.half(count)
  if half == count then return chosen end
  return chosen > half and chosen - half or math.min(count, chosen + half)
end

return PadPartyKeys
