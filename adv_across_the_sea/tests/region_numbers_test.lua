-- Where each kind of number goes, with the engine's own lists.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local fireRed, emerald = Kit.constants()
local numbers = Kit.numbers()

t.equal(numbers:flag(0x820), 0x2820, "a badge")
t.equal(numbers:flag(0x1F), 0x1F, "a flag the map forgets")
t.equal(numbers:flag(0x4001), 0x4001, "a flag kept nowhere")
t.equal(numbers:flag(0x2820), 0x2820, "moved once only")
t.equal(numbers.sharedFlags[numbers:flag(0x829)], emerald.flags.byName.FLAG_SYS_POKEDEX_GET, "one Pokedex")
t.equal(numbers:var(0x4055), 0x24055, "a variable")
t.equal(numbers:var(0x4001), 0x4001, "a variable the map forgets")
t.equal(numbers:var(0x800D), 0x800D, "a script's own variable")
t.equal(numbers:trainer(414), 8414, "a trainer")
t.equal(numbers:trainer(0x8004), 0x8004, "a trainer named by a variable")
t.equal(numbers:group(3), 303, "a map group")
t.equal(numbers:group(0xFF), 0xFF, "this map")

for name, id in pairs(fireRed.flags.byName) do
  if name:find("^FLAG_") and id < 0x2000 then
    t.check(numbers:flag(id) < 0x4000, name .. " fits in a script's variable")
  end
end

local function name(id)
  return emerald:name("songs", id, "MUS_") or emerald:name("songs", id, "SE_")
end
local songs = fireRed.songs.byName
t.equal(name(numbers:song(songs.MUS_PALLET)), "MUS_RG_PALLET", "Pallet's song")
t.equal(name(numbers:song(songs.SE_PIN)), "SE_PIN", "a sound both have")
t.equal(name(numbers:song(songs.SE_RS_DOOR)), "SE_DOOR", "a sound with another name")
t.equal(numbers:song(0x8005), 0x8005, "a song named by a variable")
local own = emerald.songs.byName
t.equal(name(numbers:regional(own.MUS_VS_WILD)), "MUS_RG_VS_WILD", "a wild battle in Kanto")
t.equal(name(numbers:regional(own.MUS_VS_ELITE_FOUR)), "MUS_RG_VS_GYM_LEADER", "the League's")
t.equal(name(numbers:regional(own.MUS_RG_VS_WILD)), "MUS_RG_VS_WILD", "already Kanto's")

for id, kind in pairs(fireRed.movement.byId["MOVEMENT_TYPE_"]) do
  local other = emerald.movement.byId["MOVEMENT_TYPE_"][numbers:movement(id)]
  t.check(other == kind or not emerald:id("movement", kind) and other == "MOVEMENT_TYPE_WANDER_AROUND",
    ("%s becomes %s"):format(kind, tostring(other)))
end
local classes = fireRed.trainer_classes.byName
t.equal(numbers:trainerClass(classes.TRAINER_CLASS_LASS), emerald.trainer_classes.byName.TRAINER_CLASS_LASS, "a lass")
t.equal(numbers:trainerClass(classes.TRAINER_CLASS_BURGLAR), 1000 + classes.TRAINER_CLASS_BURGLAR, "only Kanto's")
t.equal(numbers:effect(68), 65, "an effect with another number")
t.finish()
