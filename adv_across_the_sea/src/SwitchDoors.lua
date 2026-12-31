-- The switch room under Goldenrod City: three switches and eleven shutters.
-- What counts is the sum of the numbers of those that are on, and each sum
-- moves only some of the shutters: the others stay as they were, so the order
-- matters.  A fourth one, for an EMERGENCY, opens them all, and while it is on
-- the others don't move.  Each is drawn as it is: on, by a gate over the one
-- that is off (src/UndergroundThings.lua).
local SwitchDoors = {}

local FRONT, ACROSS = "frontShutter", "acrossShutter"

-- Each of them, and the cell of its corner.
local DOORS = {
  { FRONT, 17, 5 }, { FRONT, 11, 5 }, { FRONT, 3, 5 }, { FRONT, 3, 9 }, { FRONT, 11, 9 }, { FRONT, 17, 9 },
  { ACROSS, 13, 7 }, { ACROSS, 7, 7 }, { ACROSS, 13, 11 }, { ACROSS, 7, 11 }, { ACROSS, 19, 11 },
}

local ALL = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }
-- What opens and what shuts with each sum.
local SUMS = {
  [0] = { open = {}, shut = ALL },
  { open = { 1, 7, 10 }, shut = { 6, 8, 9, 11 } },
  { open = { 2, 8, 9 }, shut = { 5, 7, 10, 11 } },
  { open = { 3, 7, 10 }, shut = { 4, 8, 9, 11 } },
  { open = { 4, 8, 9 }, shut = { 3, 7, 10, 11 } },
  { open = { 5, 7, 10 }, shut = { 2, 8, 9, 11 } },
  { open = { 6, 8, 9, 11 }, shut = { 1, 7, 10 } },
}
local EMERGENCY = { open = ALL, shut = {} }

-- Each switch: its flag, its piece and the cell of its corner.
local SWITCHES = {
  { "SWITCH_1", "switch1", 17, 0 }, { "SWITCH_2", "switch2", 11, 0 }, { "SWITCH_3", "switch3", 3, 0 },
  { "EMERGENCY", "switchSOS", 21, 10 },
}

function SwitchDoors.gates()
  local out = {}
  for i, door in ipairs(DOORS) do out[i] = { "DOOR_" .. i, door[1], door[2], door[3] } end
  for _, one in ipairs(SWITCHES) do out[#out + 1] = { one[1], one[2] .. "On", one[3], one[4], after = true } end
  return out
end

-- The switches as they are when off, for the `things` of the room.
function SwitchDoors.things()
  local out = {}
  for i, one in ipairs(SWITCHES) do out[i] = { one[2], one[3], one[4] } end
  return out
end

local function placed(row)
  local out = {}
  for _, door in ipairs(row.open) do out[#out + 1] = { "set", "DOOR_" .. door } end
  for _, door in ipairs(row.shut) do out[#out + 1] = { "clear", "DOOR_" .. door } end
  out[#out + 1] = { "gates" }
  return out
end

local function moved(row)
  local out = placed(row)
  table.insert(out, 1, { "sound", "SE_BREAKABLE_DOOR" })
  return out
end

-- Asks about the switches from `number` on, and moves what their sum says.
local function bySum(number, sum)
  if number > 3 then return moved(SUMS[sum]) end
  return { { "ifSet", "SWITCH_" .. number, yes = bySum(number + 1, sum + number), no = bySum(number + 1, sum) } }
end

local function turned(flag, after)
  local function to(step)
    local out = { { "sound", "SE_SWITCH" }, { step, flag } }
    for _, one in ipairs(after(step == "set")) do out[#out + 1] = one end
    return out
  end
  return {
    { "ifSet", flag, yes = { { "ask", "It's on. Turn it off?", yes = to("clear") } },
      no = { { "ask", "It's off. Turn it on?", yes = to("set") } } },
  }
end

local function with(words, steps)
  table.insert(steps, 1, { "say", words })
  return steps
end

-- With the EMERGENCY one on all is open, also in a game saved when that one
-- opened only some.
local function held()
  local out = placed(EMERGENCY)
  table.insert(out, 1, { "say", "It won't move: the EMERGENCY switch\nis on, and every shutter is open." })
  return out
end

function SwitchDoors.switch(number)
  local steps = turned("SWITCH_" .. number, function() return bySum(1, 0) end)
  return with("It says SWITCH " .. number .. ".", { { "ifSet", "EMERGENCY", yes = held(), no = steps } })
end

function SwitchDoors.emergency()
  return with("It says EMERGENCY.", turned("EMERGENCY", function(isOn)
    local out = moved(isOn and EMERGENCY or SUMS[0])
    for i = 1, 3 do table.insert(out, 1, { isOn and "set" or "clear", "SWITCH_" .. i }) end
    return out
  end))
end

return SwitchDoors
