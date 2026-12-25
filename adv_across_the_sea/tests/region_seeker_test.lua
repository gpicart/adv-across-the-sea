-- The Vs. Seeker and what is hidden on the floors, on stand-ins for the
-- engine's pieces.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local inKanto = false
local function here() return inKanto end

local SKIP, SEEKER = 0xFFFF, 362
local data = { SKIP = SKIP, TRAINER_NONE = 0, REMATCHES = { { 89, 101, SKIP, 498 }, { 90, 90 } } }
local asked = {}
local types = { canon = function() return "translated" end }
local seeker = {
  FLAG_SYS_VS_SEEKER_CHARGING = 0x801, TIER_FLAGS = { 0x292 }, EXCLUDED_PRET_MAPS = { "MAP_A" },
  ITEM_VS_SEEKER = SEEKER,
  runningBehavior = function(picture) return picture end,
  canUseHere = function(session) return session.outside end,
  notTimeText = function() return "not now" end,
  rematchTrainerId = function(id) return id + 1 end,
  isTrainerReadyForRematch = function(id, talked) return id == 8089 and talked == 4 end,
  clearRematchStateByTrainerId = function(id) asked.cleared = id .. " " .. tostring(types.canon("emerald", 8)) end,
  clearRematchStateOfLastTalked = function(talked) asked.last = talked end,
  startAllRespondantIdleMovements = function() error("broken", 0) end,
  resetObjectMovementAfterChargeComplete = function() end, mapReset = function() end,
}
local rematch = {
  rematchTrainerId = function() return "own" end, isTrainerReadyForRematch = function() return "own" end,
  onTrainerBattleWon = function() return "own" end, onRematchBattleWon = function() return "own" end,
}
local items = { useField = function() return "own" end }
local rules = {}
local RegionVsSeeker = Kit.module("RegionVsSeeker")
RegionVsSeeker.install(kanto, numbers, {
  VsSeeker = seeker, VsSeekerData = data, MovementTypes = types, ItemUse = items, SaveRules = rules,
  ItemsData = { toNumericId = tonumber }, Rse = { system = function() return rematch end },
  Flags = { getVar = function() return 4 end }, Space = {}, Ctx = { VAR_LAST_TALKED = 0x800F },
}, here, { "FR_A" })

t.equal(table.concat(data.REMATCHES[1], " "), "8089 8101 65535 8498", "who fights again, by the moved numbers")
t.check(data.byBase[8089] == 1 and data.byAny[8498] == 1 and data.byAny[SKIP] == nil, "and their places in the list")
t.check(seeker.FLAG_SYS_VS_SEEKER_CHARGING == 0x2801 and seeker.TIER_FLAGS[1] == 0x2292, "its flags")
t.equal(seeker.EXCLUDED_PRET_MAPS[2], "FR_A", "where it cannot be used")
t.equal(seeker.runningBehavior(10020), 20, "how a person of Kanto runs")
t.equal(items.useField({}, {}, SEEKER), "own", "in Hoenn it is any other item")
inKanto = true
t.equal(select(2, items.useField({ outside = true }, {}, SEEKER)), "vs_seeker", "in Kanto it is used")
local ok, kind, why = items.useField({}, {}, SEEKER)
t.check(ok == false and kind == "vs_seeker" and why == "not now", "but not indoors")
t.equal(items.useField({}, {}, 13), "own", "any other item is Emerald's")
t.check(rematch.rematchTrainerId(nil, 8089) == 8090 and rematch.rematchTrainerId(nil, 89) == "own", "who comes back")
t.equal(rematch.isTrainerReadyForRematch(nil, 8089), true, "who raised a hand")
rematch.onRematchBattleWon(nil, 8089)
t.check(asked.cleared == "8089 8" and asked.last == 4, "won: the hand goes down, with the engine's own movements")
local fine, message = pcall(seeker.startAllRespondantIdleMovements)
t.check(not fine and message == "broken" and types.canon() == "translated", "put back after an error")
t.check(rules.restoreVsSeeker("bad") == nil and rules.restoreVsSeeker(data) == data, "its charge is kept in the save")

-- What is hidden.
local engineProfile = { family = function() return "rse" end }
local adapters = { stdString = function(id) return "own " .. id end }
local function find()
  return engineProfile.family() .. ", " .. engineProfile.family() .. ", " .. adapters.stdString(7)
end
local field = { pickUpHiddenItem = find, digUpUnderfootItem = find }
local renewable = { onStep = function(ctx) return ctx end, tryRegenerate = function(ctx, map) return ctx or map end }
Kit.module("RegionFinds").install(kanto, { Field = field, Profile = engineProfile, Adapters = adapters,
  RomText = { plain = function(key) return key end }, Renewable = renewable }, here)
t.equal(field.pickUpHiddenItem(nil, { item = 0 }), "frlg, rse, kanto:stdstring:7", "coins of Kanto")
t.equal(field.pickUpHiddenItem(nil, { item = 13 }), "rse, rse, own 7", "an item is found as in Emerald")
t.equal(field.digUpUnderfootItem(nil, { item = 13 }), "frlg, rse, kanto:stdstring:7", "and dug up as in Kanto")
t.equal(adapters.stdString(7), "own 7", "all is put back")
inKanto = false
t.equal(field.pickUpHiddenItem(nil, { item = 0 }), "rse, rse, own 7", "nothing changes in Hoenn")
t.check(renewable.onStep({}) == nil and renewable.tryRegenerate({}, "beach") == "beach", "what grows back is Kanto's")
t.finish()
