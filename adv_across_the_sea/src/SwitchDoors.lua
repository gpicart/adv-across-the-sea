-- The switch room under Goldenrod City: three switches and eleven shutters.
-- What counts is the sum of the numbers of those that are on, and each sum
-- moves only some of the shutters: the others stay as they were, so the order
-- matters.  A fourth one, for an EMERGENCY, puts them as after 3, 2 and 1.
local SwitchDoors = {}

local FRONT, ACROSS = "frontShutter", "acrossShutter"

-- Each of them, and the cell of its corner.
local DOORS = {
  { FRONT, 17, 6 }, { FRONT, 11, 6 }, { FRONT, 3, 6 }, { FRONT, 3, 10 }, { FRONT, 11, 10 }, { FRONT, 17, 10 },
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
local EMERGENCY = { open = { 3, 5, 6, 8, 9, 11 }, shut = { 1, 2, 4, 7, 10 } }

function SwitchDoors.gates()
  local out = {}
  for i, door in ipairs(DOORS) do out[i] = { "DOOR_" .. i, door[1], door[2], door[3] } end
  return out
end

local function moved(row)
  local out = { { "sound", "SE_BREAKABLE_DOOR" } }
  for _, door in ipairs(row.open) do out[#out + 1] = { "set", "DOOR_" .. door } end
  for _, door in ipairs(row.shut) do out[#out + 1] = { "clear", "DOOR_" .. door } end
  out[#out + 1] = { "gates" }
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

function SwitchDoors.switch(number)
  return with("It says SWITCH " .. number .. ".", turned("SWITCH_" .. number, function() return bySum(1, 0) end))
end

function SwitchDoors.emergency()
  return with("It says EMERGENCY.", turned("EMERGENCY", function(isOn)
    local out = moved(isOn and EMERGENCY or SUMS[0])
    for i = 1, 3 do table.insert(out, 1, { isOn and "set" or "clear", "SWITCH_" .. i }) end
    return out
  end))
end

return SwitchDoors
