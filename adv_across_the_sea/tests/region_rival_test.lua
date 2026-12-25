-- The region's rival by the name the player gave him, in battle and in text.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local RegionRival = Kit.module("RegionRival")

local rivals = RegionRival.trainers(kanto, numbers, {
  [326] = { class = 81 }, [434] = { class = 89 }, [438] = { class = 90 }, [414] = { class = 84 },
})
t.check(rivals[8326] and rivals[8434] and rivals[8438], "early, late and as the Champion")
t.check(not rivals[8414] and not rivals[326], "Brock is not, and neither is Emerald's trainer of that number")

-- As the engine's: a new table each time, and a rival's name on some kinds.
local people = { [8326] = { name = "TERRY", class = 1052 }, [8414] = { name = "BROCK", class = 1055 },
  [5] = { name = "ISAAC", class = 81 } }
local trainers = {}
function trainers.get(id)
  local row = people[tonumber(id)]
  return row and { name = row.name, class = row.class }
end
function trainers.info(id, opts)
  local trainer = trainers.get(id)
  if trainer and trainer.class == 81 and opts and opts.rivalName then trainer.name = opts.rivalName end
  if trainer then trainer.gift = opts and opts.gift end
  return trainer
end
local known, name = nil, "GARY"
RegionRival.wrapBattles(trainers, function() return known end, function() return name end)
t.equal(trainers.get(8326).name, "TERRY", "before the region is there, nothing changes")
known = rivals
t.equal(trainers.get(8326).name, "GARY", "his name")
t.equal(trainers.info("8326", { rivalName = "GARY", gift = 1 }).name, "GARY", "also as the battle asks for it")
t.equal(trainers.info(8414, { rivalName = "GARY" }).name, "BROCK", "the others keep theirs")
local isaac = trainers.info(5, { rivalName = "GARY", gift = 1 })
t.check(isaac.name == "ISAAC" and isaac.gift == 1, "and Hoenn's people of FireRed's numbers do too")
t.check(trainers.get(99) == nil and trainers.info(99) == nil, "nobody is nobody")

local words = { byGender = { RIVAL = { male = "MAY", female = "BRENDAN" }, KUN = { male = "a", female = "b" } }, x = 1 }
local textIR = { placeholdersFor = function() return words end }
local speaks = false
RegionRival.wrapTexts(textIR, function() return speaks end, function() return name end)
t.equal(textIR.placeholdersFor({}).byGender.RIVAL.male, "MAY", "Hoenn's rival in Hoenn")
speaks = true
local inKanto = textIR.placeholdersFor({})
t.check(inKanto.byGender.RIVAL.male == "GARY" and inKanto.byGender.RIVAL.female == "GARY", "Kanto's in Kanto")
t.check(inKanto.byGender.KUN.female == "b" and inKanto.x == 1, "with the other words")
t.equal(textIR.placeholdersFor({ rivalName = "BLUE" }).byGender.RIVAL.male, "BLUE", "as the speech says it first")
t.equal(words.byGender.RIVAL.male, "MAY", "the game's own words stay")
t.finish()
