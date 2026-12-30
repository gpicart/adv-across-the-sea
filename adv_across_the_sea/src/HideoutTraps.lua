-- The first floor of TEAM ROCKET's hideout: five cameras that call two guards
-- each, until a secret switch is turned off, a floor full of traps that let a
-- wild POKéMON out, and a plate that leads out of it.
local HideoutTraps = {}

local OFF = 9 -- the variable of each camera once the switch is off

local function add(list, word, times)
  for _ = 1, times do list[#list + 1] = word end
end

-- What each of the two guards says when he comes, and once beaten.
local WORDS = {
  { "ALARM! ALARM!\nAn intruder!", "Ugh! But I'm not the only one here!" },
  { "It's my turn! There's no way out!", "The cameras in the statues see you.\\p"
    .. "We'll keep coming, unless somebody\nfinds the secret switch!" },
}

-- Each statue looks at the cells of a column that are below it:
-- { column, rows, the column its guard comes from }.
local CAMERAS = {
  { 24, { 3, 4 }, 16 }, { 6, { 3, 4 }, 14 }, { 24, { 8, 9, 10 }, 16 }, { 22, { 23 }, 14 }, { 8, { 23 }, 16 },
}

-- The way of a guard up to the player's side, and back.
local function run(index, camera, y)
  local isLeft = camera[3] > camera[1]
  local way, back = isLeft and "left" or "right", isLeft and "right" or "left"
  local come, leave = { "walk", "guard" .. index }, { "walk", "guard" .. index }
  local down, across = y - camera[2][1], math.abs(camera[3] - camera[1]) - 1
  add(come, "down", down)
  add(come, way, across)
  add(leave, back, across)
  add(leave, "up", down)
  return come, leave, "look " .. back
end

-- The siren, alone, until the player knows what it is.
local function siren()
  return { { "silence" }, { "sound", "ALARM" },
    { "walk", "player", "!", "wait", "wait", "wait", "wait", "wait", "wait" } }
end

-- One of the two guards, from the siren until he is gone.
local function comes(who, index, camera, y)
  local guard, flag = "guard" .. index, "GUARD_" .. index .. "_AWAY"
  local come, leave, looks = run(index, camera, y)
  local steps = siren()
  for _, step in ipairs({
    { "song", "MUS_RG_ENCOUNTER_ROCKET" },
    { "clear", flag },
    { "appear", guard },
    come,
    { "walk", "player", looks },
    { "say", WORDS[who][1] },
    { "fight", "guard" .. who, won = { { "say", WORDS[who][2] } } },
    leave,
    { "leave", guard },
    { "set", flag },
  }) do steps[#steps + 1] = step end
  return steps
end

-- Both come, one after the other, and then that camera is quiet.
local function alarm(index, camera, y)
  local steps = comes(1, index, camera, y)
  for _, step in ipairs(comes(2, index, camera, y)) do steps[#steps + 1] = step end
  steps[#steps + 1] = { "var", "CAMERA_" .. index, 1 }
  return { cells = { { camera[1], y } }, var = "CAMERA_" .. index, is = 0, steps = steps }
end

function HideoutTraps.guards()
  local out = {}
  for i, camera in ipairs(CAMERAS) do
    out[i] = { "OBJ_EVENT_GFX_ROCKET_M", camera[3], camera[2][1], "down", name = "guard" .. i,
      hidden = "GUARD_" .. i .. "_AWAY" }
  end
  return out
end

local function switchOff()
  local out = { { "sound", "SE_SWITCH" } }
  for i = 1, #CAMERAS do out[#out + 1] = { "var", "CAMERA_" .. i, OFF } end
  out[#out + 1] = { "say", "The cameras went off." }
  return out
end

HideoutTraps.SWITCH = {
  { "ifIs", "CAMERA_1", OFF, yes = {
    { "say", "The switch of the cameras is off." },
  }, no = {
    { "ask", "A secret switch! Do you want to press\nit?", yes = switchOff() },
  } },
}

-- Row by row, { columns, the POKéMON that comes out, its level }: each row
-- goes off once, and there is always a way between them.
local ROWS = { 10, 11, 13, 14, 16, 17, 19 }
local TRAPS = {
  { { 2, 3, 4 }, "VOLTORB", 30 }, { { 1, 3, 5 }, "KOFFING", 30 }, { { 3, 4 }, "GEODUDE", 30 },
  { { 1, 2, 3, 5 }, "VOLTORB", 30 }, { { 2, 4 }, "GEODUDE", 30 }, { { 1, 2, 4, 5 }, "KOFFING", 30 },
  { { 1, 3, 4, 5 }, "VOLTORB", 32 },
}

local function trap(index, row)
  local name, cells = "TRAP_" .. index, {}
  for i, x in ipairs(row[1]) do cells[i] = { x, ROWS[index] } end
  return { cells = cells, var = name, is = 0, steps = {
    { "sound", "SE_M_EXPLOSION" },
    { "walk", "player", "!" },
    { "say", "KABOOM! It was a TRAP!" },
    { "var", name, 1 },
    { "wild", row[2], row[3] },
  } }
end

-- `out`: the cell the plate leads to.
local function plate(floor, x, y, out)
  return { cells = { { x, y } }, var = "GYM_FLOOR", is = 0, steps = {
    { "sound", "SE_WARP_IN" },
    { "go", floor, out[1], out[2] },
  } }
end

function HideoutTraps.scenes(floor)
  local out = { plate(floor, 5, 22, { 25, 3 }) }
  for index, camera in ipairs(CAMERAS) do
    for _, y in ipairs(camera[2]) do out[#out + 1] = alarm(index, camera, y) end
  end
  for index, row in ipairs(TRAPS) do out[#out + 1] = trap(index, row) end
  return out
end

return HideoutTraps
