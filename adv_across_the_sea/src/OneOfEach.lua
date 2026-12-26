-- There is one of each POKéMON of legend, though more than one region has a
-- place for RAIKOU, ENTEI, SUICUNE, LUGIA and HO-OH: once the player caught
-- one, the others are gone.  Until then each region has its own, and who was
-- beaten in one may still be caught in another.
--
-- The POKéDEX says who was caught.
local OneOfEach = {}
OneOfEach.__index = OneOfEach

-- Who walks from route to route in Kanto, too.
OneOfEach.WALKERS = { "RAIKOU", "ENTEI", "SUICUNE" }

-- By region, the flag that says one was caught there.  Johto's own are asked
-- for by its places (PlaceTinTower.lua, PlaceWhirlIslands.lua).
OneOfEach.FLAGS = {
  hoenn = { LUGIA = "FLAG_CAUGHT_LUGIA", HO_OH = "FLAG_CAUGHT_HO_OH" },
  kanto = { LUGIA = "FLAG_FOUGHT_LUGIA", HO_OH = "FLAG_FOUGHT_HO_OH" },
  johto = { LUGIA = "LUGIA_CAUGHT", HO_OH = "HO_OH_CAUGHT", SUICUNE = "SUICUNE_CAUGHT" },
}

-- `numbers`: by region, a function that gives a flag's number by its name.
function OneOfEach.new(engine, numbers)
  local self = setmetatable({ engine = engine, flags = {}, walks = {} }, OneOfEach)
  self.species = engine.Constants.of(engine.GameVersion.get()).species.byName
  for _, name in ipairs(OneOfEach.WALKERS) do self.walks[self.species["SPECIES_" .. name]] = true end
  for region, flags in pairs(OneOfEach.FLAGS) do
    for name, flag in pairs(flags) do
      self.flags[#self.flags + 1] = { species = self.species["SPECIES_" .. name],
        number = assert(numbers[region](flag), flag) }
    end
  end
  return self
end

function OneOfEach:isCaught(session, species)
  return self.engine.Dex.isCaught(session.dex, species) == true
end

-- One that walks stops when another like it was caught.
function OneOfEach:stop(session, walker)
  local species = type(walker) == "table" and tonumber(walker.species)
  if species and self.walks[species] and self:isCaught(session, species) then walker.active = false end
end

-- Before the scripts of a map look at their flags.
function OneOfEach:refresh(session)
  local store = self.engine.Space.getStore()
  for _, one in ipairs(self.flags) do
    if self:isCaught(session, one.species) then self.engine.Flags.setFlag(store, nil, one.number, true) end
  end
  self:stop(session, session.roamer)
end

-- `roamers`: src/RegionRoamers.lua, before anybody else asks it.
function OneOfEach:install(roamers)
  roamers:onEnter(function(session) self:refresh(session) end)
end

return OneOfEach
