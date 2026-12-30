-- TEAM ROCKET's hideout in Mahogany: a camera calls two guards, one after the
-- other, each with his siren, and the siren is a file of ours.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Traps, Sounds = Kit.module("HideoutTraps"), Kit.module("OwnSounds")

local function namesOf(steps, step)
  local out = {}
  for _, row in ipairs(steps) do
    if row[1] == step then out[#out + 1] = row[2] end
  end
  return table.concat(out, " ")
end

local cameras = 0
for _, scene in ipairs(Traps.scenes("FLOOR")) do
  if scene.var:find("^CAMERA_") then
    cameras = cameras + 1
    local last = scene.steps[#scene.steps]
    t.equal(namesOf(scene.steps, "fight"), "guard1 guard2", scene.var .. ": two guards")
    t.equal(namesOf(scene.steps, "sound"), "ALARM ALARM", scene.var .. ": a siren for each")
    t.equal(namesOf(scene.steps, "var"), scene.var, scene.var .. ": quiet only at the end")
    t.equal(last[1], "var", "once both are gone")
  end
end
t.equal(cameras, 9, "every cell that a camera looks at")

local files = {}
Sounds.register({ sfx = { register = function(_, id, row) files[id] = row.file end } }, "adv_across_the_sea")
local played
local engine = { Audio = { playSe = function(id) played = id end } }
local specials = Sounds.new(engine):handlers()
for name, special in pairs(Sounds.STEPS) do
  specials[special]()
  local file = files[played] and io.open(files[played], "rb")
  t.check(file, name .. " has its file")
  if file then
    t.equal(file:read(4), "OggS", name .. " is an OGG")
    file:close()
  end
end

t.finish()
