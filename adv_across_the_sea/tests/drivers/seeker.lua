-- The Vs. Seeker in Kanto, inside Emerald: used from the bag, a trainer who
-- raises her hand and fights again with a stronger team, its charge in the
-- save; and in Hoenn, where it does nothing.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/seeker.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local VS_SEEKER = 362
local ROUTE = "FR_ROUTE_8"
local MEGAN, MEGAN_AGAIN = 8130, 8648
local GOT_IT, CELADON, FUCHSIA, CHARGING = 0x2292, 0x2896, 0x2897, 0x2801
local Seeker

local function use() return require("src.core.game3.item_use").useField(Kit.session(), Kit.session().bag, VS_SEEKER) end

local function trainer(id)
  local sight = require("src.core.game3.trainer_sight")
  for _, lid in ipairs(M.Objects.listActive()) do
    local person = M.Objects.find(lid)
    if person and sight.getTrainerId(person) == id then return person end
  end
end

-- Beside Megan, looking at her.
local function stand()
  Kit.go(ROUTE, 40, 6)
  local her = trainer(MEGAN)
  for _, side in ipairs({ { 1, 0, "left" }, { 0, 1, "up" }, { -1, 0, "right" }, { 0, -1, "down" } }) do
    local x, y = her.cellX + side[1], her.cellY + side[2]
    if M.Collision.canEnter(Kit.game, x, y, {}) and not M.Objects.at(x, y) then
      Kit.go(ROUTE, x, y, side[3])
      return trainer(MEGAN)
    end
  end
end

local function prepare()
  Seeker = require("src.core.game3.vs_seeker")
  local session = Kit.session()
  M.Party.giveMon(session, 6, 60)
  M.Bag.add(session.bag, VS_SEEKER, 1)
  for _, id in ipairs({ GOT_IT, CELADON, FUCHSIA }) do Kit.setFlag(id) end
  -- The first teams of the whole route are beaten: nobody stops the player.
  for id = 8089, 8500 do Kit.setFlag(M.Flags.trainerFlagId(id)) end
end

local function charging()
  stand()
  Seeker.setBattery(Kit.session(), 98)
  Seeker.onStep(Kit.session())
  Seeker.use(Kit.session(), Kit.game)
  U.wait(30)
  check(Kit.wasSaid("battery") or Kit.wasSaid("charged"), "it asks for one more step: " .. table.concat(Kit.said, " "))
  Kit.finish()
  Seeker.setBattery(Kit.session(), 100)
end

-- From the menu, as a player does: BAG, KEY ITEMS, USE.
local function fromTheBag()
  local Bag = require("src.ui.game3.bag_menu")
  U.wait(60)
  Kit.tap("start", 60)
  local Menu = require("src.ui.game3.start_menu")
  for i, entry in ipairs(Menu.ENTRIES) do
    if entry.id == "bag" then
      while Menu.cursor ~= i do Kit.tap("down", 8) end
    end
  end
  Kit.tap("a", 90)
  Kit.press("right", function()
    for _, row in ipairs(Bag.list(Bag.currentPocket())) do
      if row.id == VS_SEEKER then return true end
    end
  end, 6)
  U.wait(40)
  Kit.shot("seeker-1-bag")
  Kit.tap("a", 30)
  Kit.shot("seeker-2-use")
  Kit.tap("a", 10)
end

local function answered()
  local her = trainer(MEGAN)
  -- She says no three times in ten.
  local Rng = require("src.core.game3.rng")
  local compute = Seeker.computeResponse
  function Seeker.computeResponse(...)
    local random = Rng.Random
    function Rng.Random() return 99 end
    local result = { pcall(compute, ...) }
    Rng.Random = random
    return unpack(result, 2, 4)
  end
  fromTheBag()
  Kit.waitFor(function() return Seeker.getBattery(Kit.session()) == 0 and not M.StepEvents.busy() end, 900)
  Kit.shot("seeker-3-answer")
  Seeker.computeResponse = compute
  her = trainer(MEGAN) or her
  check(Seeker.isRaiseHand(her.movementType), "Megan raises her hand: " .. tostring(her.movementType))
  check(Kit.flag(CHARGING) and not Kit.flag(0x801), "by Kanto's flag")
  Kit.finish()
end

local function rematch()
  Kit.press("a", function() return M.Battle.isActive() end)
  local state = M.Battle.getState()
  equal(state and state.trainerId, MEGAN_AGAIN, "she fights with her second team")
  U.wait(300)
  Kit.shot("seeker-4-battle")
  M.Battle.abort("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
  check(Kit.flag(M.Flags.trainerFlagId(MEGAN_AGAIN)), "which is beaten now")
  check(not Seeker.isRaiseHand(trainer(MEGAN).movementType), "and her hand is down")
  Kit.tap("a", 60)
  Kit.finish()
  check(not M.Battle.isActive(), "without another call she only talks")
end

local function saved()
  Seeker.setBattery(Kit.session(), 42)
  Kit.saveAndContinue()
  equal(Seeker.getBattery(Kit.session()), 42, "the save keeps its charge")
end

local function forbidden()
  Kit.go("FR_VIRIDIAN_FOREST", 28, 40)
  local ok, kind, text = use()
  check(not ok and kind == "vs_seeker" and tostring(text):find("OAK"), "not in Viridian Forest: " .. tostring(text))
  Kit.go("EM_ROUTE_102", 30, 8)
  ok, kind, text = use()
  check(not ok and kind == "none", "nor in Hoenn: " .. tostring(text))
  local battery = Seeker.getBattery(Kit.session())
  Kit.step("left")
  equal(Seeker.getBattery(Kit.session()), battery, "where it does not charge")
end

return Kit.run("seeker", { prepare, charging, answered, rematch, saved, forbidden })
