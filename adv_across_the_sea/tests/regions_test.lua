-- The region table: two regions never share a name or a number.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Regions = Kit.module("Regions")

local seen = {}
local function unique(kind, value, id)
  local key = kind .. " " .. tostring(value)
  t.check(value ~= nil and not seen[key], ("%s: %s is its own"):format(id, key))
  seen[key] = true
end

local Johto = Kit.module("Johto")
for _, region in ipairs({ Johto, unpack(Regions) }) do
  for _, field in ipairs({ "id", "tag", "flags", "vars", "sprites", "trainers", "heals",
    "mapGroups", "layouts", "lists", "specials", "classes" }) do unique(field, region[field], region.id) end
  for _, prefix in ipairs(region.mapPrefixes) do
    unique("map", prefix, region.id)
    t.check(prefix ~= "EM_", region.id .. " leaves Emerald's maps alone")
  end
  t.check(region.games and #region.games > 0 or region.places and #region.places > 0,
    region.id .. " can be read from a game, or is written here")
  t.check(region.flags >= 0x1000 and region.vars >= 0x10000, region.id .. " is past Emerald's flags and variables")
  t.check(region.flags + 0x1000 <= 0x4000, region.id .. "'s flags fit in a script's variable")
  t.check(region.sprites > 255, region.id .. " is past Emerald's pictures")
end

t.equal(Johto.flags, 0x3000, "Johto's flags are in saves: never move them")
t.equal(Johto.vars, 0x30000, "Johto's variables are in saves: never move them")
t.equal(Johto.trainers, 12000, "Johto's trainers are in saves: never move them")
t.check(Johto.trainers + 1000 <= 0x4000, "Johto's trainers are not taken for variables")

local kanto = Regions[1]
t.equal(kanto.flags, 0x2000, "Kanto's flags are in saves: never move them")
t.equal(kanto.vars, 0x20000, "Kanto's variables are in saves: never move them")
t.equal(kanto.trainers, 8000, "Kanto's trainers are in saves: never move them")
t.finish()
