-- Who else takes part in the BUG-CATCHING CONTEST (src/BugContest.lua): how
-- they look, and where they wait at the gate while the POKéMON are judged.
local folder = (...):gsub("[^.]+$", "")
local ContestScore = require(folder .. "ContestScore")

local ContestLineUp = { PLAYER = { 6, 4 } } -- where the player hears it, before the officer

-- In the order of ContestScore.RIVALS: their name, FireRed's for their looks,
-- and what they say once it is over.
ContestLineUp.LIST = {
  { "DON", "BUG_CATCHER", "I've been here since six.\nTomorrow I'll come at five!" },
  { "ED", "BUG_CATCHER", "Did you see mine?\nIsn't it a beauty?" },
  { "NICK", "COOLTRAINER_M", "It was a fast one. The judges\nblinked and missed it." },
  { "WILLIAM", "GENTLEMAN", "I met a rare POKéMON or two.\nThat's prize enough for me." },
  { "BENNY", "BUG_CATCHER", "I held my breath too long.\nI'm still a little dizzy." },
  { "BARRY", "CAMPER", "First make it weak, then the\nBALL. I forgot the first bit." },
  { "CINDY", "PICNICKER", "Mine was the cutest. They\ndon't give points for that!" },
  { "JOSH", "BUG_CATCHER", "I dreamed of this all week.\nI'll dream of the next one!" },
  { "SAMUEL", "YOUNGSTER", "I ran out of BALLS, and I\nhadn't even been chatting." },
  { "KIPP", "BOY", "There must be a fifth book\nabout bugs. I need it." },
}

-- Around the player, over the box of the text, with room to walk out.
local SPOTS = { { 4, 4 }, { 8, 4 }, { 3, 5 }, { 9, 5 }, { 7, 5 } }

function ContestLineUp.flag(name) return "JUDGED_" .. name .. "_AWAY" end

-- The people of the gate.
function ContestLineUp.people()
  local out = {}
  for i, row in ipairs(ContestLineUp.LIST) do
    local spot = SPOTS[(i - 1) % #SPOTS + 1]
    out[i] = { "OBJ_EVENT_GFX_" .. row[2], spot[1], spot[2], "up", name = row[1], hidden = ContestLineUp.flag(row[1]),
      talk = { { "say", row[1] .. ": " .. row[3] } } }
  end
  return out
end

-- The steps that take them all away.
function ContestLineUp.away()
  local out = {}
  for i, row in ipairs(ContestLineUp.LIST) do out[i] = { "set", ContestLineUp.flag(row[1]) } end
  return out
end

-- Those who came today, each on a spot.  `rivals`: their places in the list;
-- `before`: how many people the gate has before them; `show(flag)` and
-- `put(number, x, y)`.
function ContestLineUp.gather(rivals, before, show, put)
  assert(#ContestLineUp.LIST == #ContestScore.RIVALS)
  for i, index in ipairs(rivals) do
    show(ContestLineUp.flag(ContestLineUp.LIST[index][1]))
    put(before + index, SPOTS[i][1], SPOTS[i][2])
  end
end

return ContestLineUp
