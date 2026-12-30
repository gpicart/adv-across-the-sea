-- What the officers of the National Park's gates say about the BUG-CATCHING
-- CONTEST (src/BugContest.lua), and what is heard inside the park.
local ContestLineUp = require((...):gsub("[^.]+$", "") .. "ContestLineUp")

local ContestSteps = {}

local PARK, JUDGES = "JO_NATIONAL_PARK_CONTEST", "JO_ROUTE_36_GATE"
local RUNNING, OVER = 1, 2 -- the variable CONTEST

local function begin(x, y)
  return {
    { "call", "contestStart" },
    { "got", "{PLAYER} received\n20 PARK BALLS!" },
    { "say", "Whoever brings the strongest bug wins.\nYou have 20 minutes.\\p"
      .. "Without PARK BALLS you're done, too.\\p"
      .. "And you can keep only one POKéMON at a\ntime.\\p"
      .. "Good luck out there!" },
    { "go", PARK, x, y },
  }
end

local REFUSED = { { "say", "All right. Maybe the next one, then!" } }

local function explain(x, y)
  return {
    { "call", "contestReady", cases = {
      begin(x, y),
      { { "ask", "Only one POKéMON may take part. That\nwould be your {STR_VAR_1}.\\p"
        .. "We'll look after the others until\nyou're back. Is that all right?", yes = begin(x, y), no = {
          { "say", "Then put another one first in your\nparty, and come back to me." },
        } } },
      { { "say", "Oh, but the first of your party can't\nbattle now.\\p"
        .. "Put the one you want to use first,\nand come back to me." } },
      { { "say", "Oh, but you've no room left, in your\nparty or in your BOXES.\\p"
        .. "You couldn't keep what you catch!" } },
    } },
  }
end

-- The talk of an officer.  `x`, `y`: where one comes out of that gate.
local function offer(x, y)
  return {
    { "call", "contestOpen", cases = {
      { { "ask", "Today is the BUG-CATCHING CONTEST!\\p"
        .. "With just one POKéMON, you catch a bug\nof the park, and we judge it.\\p"
        .. "Would you like to take part?", yes = explain(x, y), no = REFUSED } },
      { { "say", "Today's CONTEST is over. Come again on\nthe next one!" } },
    }, no = {
      { "say", "This way to the NATIONAL PARK.\\p"
        .. "There's a BUG-CATCHING CONTEST on\nTuesdays, Thursdays and Saturdays." },
    } },
  }
end

-- The officer of a gate, behind the counter; on the days of the contest, by the
-- door of the park.  `desk` and `door`: { x, y, facing }; `x`, `y` as above.
function ContestSteps.officers(desk, door, x, y)
  local talk = offer(x, y)
  local function officer(at, name, flag)
    return { "OBJ_EVENT_GFX_POLICEMAN", at[1], at[2], at[3], name = name, hidden = flag, talk = talk }
  end
  return officer(desk, "officer", "PARK_OFFICER_OFF_DESK"), officer(door, "doorOfficer", "PARK_OFFICER_OFF_DOOR")
end

local AT_THE_DESK = { { "clear", "PARK_OFFICER_OFF_DESK" }, { "set", "PARK_OFFICER_OFF_DOOR" } }
local BY_THE_DOOR = { { "set", "PARK_OFFICER_OFF_DESK" }, { "clear", "PARK_OFFICER_OFF_DOOR" } }
-- What is done on the way into a gate: it is seen in one of the two places.
ContestSteps.ARRIVES = {
  { "call", "contestOpen", cases = { BY_THE_DOOR, BY_THE_DOOR }, no = AT_THE_DESK },
}

-- And at the judges': all who took part are there to hear them.
local function gathered()
  return { { "call", "contestLineUp" }, unpack(AT_THE_DESK) }
end

function ContestSteps.judgesArrive()
  local steps = ContestLineUp.away()
  steps[#steps + 1] = { "ifIs", "CONTEST", OVER, yes = gathered(), no = ContestSteps.ARRIVES }
  return steps
end

-- Each with its jingle.
local function place(number, name, jingle)
  return { "call", "contestPlace", number },
    { "got", name .. ": {STR_VAR_1}\nwith a {STR_VAR_2}, {STR_VAR_3} points!", jingle }
end

local PLACES = { { "Third place", "MUS_LEVEL_UP" }, { "Second place", "MUS_OBTAIN_ITEM" },
  { "And the winner", "MUS_OBTAIN_SYMBOL" } }

local function prize(words, item)
  return { { "say", words }, { "item", item } }
end

-- The winners, the prizes and what was caught.
local function results()
  local steps = { { "walk", "player", "look up" }, { "call", "contestJudge", cases = {
      { { "say", "Welcome back! Your other POKéMON were\nas good as gold. Here they are!" } },
    } },
    { "say", "Attention, please! We've judged every\nPOKéMON, and here are the winners." } }
  for number, row in ipairs(PLACES) do
    local call, say = place(4 - number, row[1], row[2])
    steps[#steps + 1], steps[#steps + 2] = call, say
  end
  steps[#steps + 1] = { "call", "contestPrize", cases = {
    prize("Congratulations, {PLAYER}! You won!\nThis is for you.", "ITEM_SUN_STONE"),
    prize("Congratulations! You came second.\nThis is for you.", "ITEM_EVERSTONE"),
    prize("Congratulations! You came third.\nThis is for you.", "ITEM_SITRUS_BERRY"),
  }, no = prize("Thank you for taking part! Here's\nsomething for your trouble.", "ITEM_ORAN_BERRY") }
  steps[#steps + 1] = { "call", "contestBug", cases = {
    { { "got", "{STR_VAR_1} joined\n{PLAYER}'s party!" } },
    { { "got", "{STR_VAR_1} was sent to\n{PLAYER}'s BOX!" } },
  } }
  steps[#steps + 1] = { "say", "We hope to see you at the next\nBUG-CATCHING CONTEST!" }
  return steps
end

-- In the dark of the way there everybody comes to the judges.
local function toTheJudges()
  return { "call", "contestOver" }, { "go", JUDGES, unpack(ContestLineUp.PLAYER) }
end

local function leaving(x, y)
  return {
    { "call", "contestLeft" },
    { "ask", "You still have {STR_VAR_1} minutes.\nDo you want to finish now?",
      yes = { { "say", "Good! Wait here while we judge." }, toTheJudges() },
      no = { { "say", "Then hurry back, before the time runs\nout!" }, { "go", PARK, x, y } } },
  }
end

-- What happens on coming into a gate during the contest, and at its end.
function ContestSteps.scenes(x, y) return { { var = "CONTEST", is = RUNNING, steps = leaving(x, y) } } end

function ContestSteps.judgesScenes(x, y)
  local scenes = ContestSteps.scenes(x, y)
  scenes[2] = { var = "CONTEST", is = OVER, steps = results() }
  return scenes
end

local function over(words)
  return { { "sound", "SE_DING_DONG" }, { "say", words }, toTheJudges() }
end

-- The park's own scripts: BugContest:news says when.
ContestSteps.NEWS = {
  caught = {
    { "call", "contestCaught", cases = {
      { { "ask", "You caught {STR_VAR_1}.\\p"
        .. "But you can only keep one, and you\nhave {STR_VAR_2}.\\pChange it for the new one?",
        yes = { { "call", "contestKeep" }, { "say", "You let the other one go." } },
        no = { { "say", "You let the new one go." } } } },
    }, no = { { "say", "{STR_VAR_1} will be judged, unless you\ncatch a better one!" } } },
  },
  empty = over("Ding-dong! Announcement: you've used\nall your PARK BALLS.\\pThe CONTEST is over for you!"),
  late = over("Ding-dong! Announcement: time's up!\\pThe CONTEST is over for you!"),
  fainted = over("Your POKéMON can't go on. The CONTEST\nis over for you!"),
}

return ContestSteps
