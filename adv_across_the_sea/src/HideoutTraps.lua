-- The first floor of TEAM ROCKET's hideout: two cameras that call a guard
-- each, until a secret switch is turned off, and a floor full of traps that
-- let a wild POKéMON out, once each.
local HideoutTraps = {}

local OFF = 9 -- the variable CAMERAS once the switch is off

local function repeated(count, way)
  local out = {}
  for i = 1, count do out[i] = way end
  return unpack(out)
end

local function column(x, from, to)
  local out = {}
  for y = from, to do out[#out + 1] = { x, y } end
  return out
end

-- The guard comes out of the storeroom's way, `steps` cells to a side.
local function alarm(guard, flag, way, steps, looks, words, seen)
  local back = way == "left" and "right" or "left"
  local run, off = { "walk", guard, repeated(4, "up") }, { "walk", guard }
  for _ = 1, steps do run[#run + 1], off[#off + 1] = way, back end
  for _ = 1, 4 do off[#off + 1] = "down" end
  return {
    { "sound", "SE_FAILURE" },
    { "walk", "player", "!", "wait" },
    { "clear", flag },
    { "appear", guard },
    run,
    { "walk", "player", "look " .. looks },
    { "say", words },
    { "fight", guard, won = { { "say", "Ugh! But there are more of us.\\p"
      .. "The cameras in the statues see you,\nand we'll keep coming!" } } },
    off,
    { "leave", guard },
    { "set", flag },
    { "var", "CAMERAS", seen },
  }
end

HideoutTraps.SWITCH = {
  { "ifIs", "CAMERAS", OFF, yes = {
    { "say", "The switch of the cameras is off." },
  }, no = {
    { "ask", "A secret switch! Do you want to press\nit?", yes = {
      { "sound", "SE_SWITCH" },
      { "var", "CAMERAS", OFF },
      { "say", "The cameras went off." },
    } },
  } },
}

-- { cells, the POKéMON that comes out, its level }, and there is always a way
-- between them.
local TRAPS = {
  { { { 27, 7 }, { 28, 7 }, { 30, 7 } }, "VOLTORB", 21 },
  { { { 27, 8 }, { 31, 8 }, { 31, 9 } }, "KOFFING", 21 },
  { { { 27, 9 }, { 28, 9 }, { 29, 10 } }, "GEODUDE", 21 },
  { { { 27, 11 }, { 28, 11 }, { 31, 11 } }, "VOLTORB", 23 },
  { { { 28, 12 }, { 31, 12 } }, "KOFFING", 21 },
}

local function trap(index, row)
  local name = "TRAP_" .. index
  return { cells = row[1], var = name, is = 0, steps = {
    { "sound", "SE_M_EXPLOSION" },
    { "walk", "player", "!" },
    { "say", "KABOOM! It was a TRAP!" },
    { "var", name, 1 },
    { "wild", row[2], row[3] },
  } }
end

function HideoutTraps.scenes()
  local out = {
    { cells = column(12, 3, 5), var = "CAMERAS", is = 0,
      steps = alarm("guard1", "GUARD_1_AWAY", "left", 5, "right", "ALARM! ALARM!\nAn intruder!", 1) },
    { cells = column(24, 3, 5), var = "CAMERAS", is = 1,
      steps = alarm("guard2", "GUARD_2_AWAY", "right", 4, "left", "You again! There's no way out!", 2) },
  }
  for index, row in ipairs(TRAPS) do out[#out + 1] = trap(index, row) end
  return out
end

return HideoutTraps
