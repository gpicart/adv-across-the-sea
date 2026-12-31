-- Those of the player's team who do not take part in the BUG-CATCHING CONTEST
-- (src/BugContest.lua): the officer looks after them until it is over.  They
-- wait in the contest's part of the save, so that a game saved in the middle
-- of it still has them.
local ContestTeam = {}

local PARTY = 6

-- Leaves `party` with the one at `place` alone; what to keep of the others.
function ContestTeam.setAside(party, place)
  local others, entrant = {}, party[place]
  for i, mon in ipairs(party) do
    if i ~= place then others[#others + 1] = mon end
  end
  for i = #party, 1, -1 do party[i] = nil end
  party[1] = entrant
  return { place = place, mons = others }
end

-- The team as it was, in its order.  Whoever came to it meanwhile goes after
-- them, or to a BOX with `toBox(mon)` when there is no room; nobody is left
-- out if there is none there either.
function ContestTeam.giveBack(party, kept, toBox)
  local came = {}
  for i = #party, 2, -1 do table.insert(came, 1, table.remove(party, i)) end
  for i, mon in ipairs(kept.mons) do
    if i < kept.place then table.insert(party, i, mon) else party[#party + 1] = mon end
  end
  for _, mon in ipairs(came) do
    if #party < PARTY or not toBox(mon) then party[#party + 1] = mon end
  end
end

return ContestTeam
