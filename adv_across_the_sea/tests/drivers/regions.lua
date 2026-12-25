-- What other mods ask of each region (src/RegionRows.lua), in the real game.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/regions.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

local function exports() return Kit.game.mods.exports.adv_across_the_sea end

local function order()
  local ids = {}
  for i, region in ipairs(exports().regions()) do ids[i] = region.id end
  return table.concat(ids, " ")
end

local function progress()
  equal(order(), "hoenn kanto", "at home in Hoenn")
  Kit.go("FR_PEWTER_CITY", 17, 26)
  equal(order(), "kanto hoenn", "in Pewter City")
  local kanto, hoenn = unpack(exports().regions())
  kanto.setBadge(1)
  equal(kanto.badges() .. hoenn.badges() .. M.Flags.countBadges(M.Space.store), "101", "a badge of Kanto's")
  Kit.saveAndContinue()
  equal(kanto.badges() .. hoenn.badges(), "10", "and after closing the game")
end

local function trainers()
  local kanto, hoenn = unpack(exports().regions())
  local Trainers = require("src.core.game3.scripting.trainers")
  local brock = Trainers.info(kanto.trainer("TRAINER_LEADER_BROCK"))
  check(brock and tostring(brock.name):upper():find("BROCK"), "Brock by his name: " .. tostring(brock and brock.name))
  equal(hoenn.ownTrainer(kanto.trainer("TRAINER_LEADER_BROCK")), nil, "is not Hoenn's")
end

local function landing()
  exports().tests.land("hoenn")
  check(Kit.waitFor(function() return M.Map.current == "EM_ROUTE104" end, 3000), "landed in Hoenn: " .. Kit.where())
end

return Kit.run("regions", { progress, trainers, landing })
