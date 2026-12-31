-- One game with all the homes at once: Celadon City's house, Route 40's with
-- Johto open, and a SECRET BASE.  A year goes by in it, with a decoration and
-- the SHOP in each home, a garden and a pen behind each, and the game saved
-- and continued now and then: nothing of one is ever lost or seen in another.
-- And battles lost in their yards.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 DRIVER_SPEED=4 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_year.lua
--
-- SHOT_DIR gets a picture of each home and yard at the end of the year.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M = Kit.M
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HoennBases = require("mods.adv_across_the_sea.src.HoennBases")
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local HomeGarden = require("mods.adv_across_the_sea.src.HomeGarden")
local HomePen = require("mods.adv_across_the_sea.src.HomePen")
local HomeYard = require("mods.adv_across_the_sea.src.HomeYard")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local PenVisitors = require("mods.adv_across_the_sea.src.PenVisitors")
local Route40House = require("mods.adv_across_the_sea.src.Route40House")
local Base, Decor = require("src.core.game3.rse.secret_base"), require("src.core.game3.rse.decoration")
local Box = require("src.core.game3.rse.decoration_inventory")
local Choice, Objects = require("src.ui.game3.choice"), require("src.core.game3.objects")
local Rse, Trees = require("src.core.game3.rse.init"), require("src.core.game3.rse.berry_trees")
local C = require("src.core.game3.constants").of("emerald")
local OUTSIDE, BASE, BASE_NUMBER = { "EM_ROUTE119", 7, 20 }, "EM_SECRET_BASE_TREE1", 161
local DAY, DAYS_A_YEAR = 24 * 60, 365
local JUMPS = { 1, 3, 9, 27, 60, 85, 90, 90 } -- days between two rounds; a year in all
local DESK = C.decorations.byName.DECOR_HEAVY_DESK -- three by two
local HOURS = { 8, 14, 22 }

-- `desk`: its lower left corner; `doll`, on it, and `clerk`: cells of the room.
-- `at`: before the pen.
local HOMES = {
  { room = CeladonHouse.INSIDE, yard = CeladonHouse.YARD, sold = CeladonHouse.SOLD, present = "CELADON_HOME_PRESENT",
    piece = "PIKACHU_DOLL", desk = { 1, 7 }, doll = { 3, 6 }, clerk = { 4, 5 }, at = { 8, 8 },
    berry = 1, isOpen = true },
  { room = Route40House.INSIDE, yard = Route40House.YARD, sold = Route40House.SOLD, present = "ROUTE_40_HOME_PRESENT",
    piece = "MARILL_DOLL", desk = { 1, 7 }, doll = { 3, 6 }, clerk = { 5, 5 }, at = { 14, 8 },
    berry = 2, isOpen = Kit.hasJohto() },
  { room = BASE, yard = HoennBases.YARD, piece = "TOGEPI_DOLL", desk = { 3, 5 }, doll = { 5, 4 }, clerk = { 4, 2 },
    at = { 11, 14 }, berry = 3, isOpen = true },
}
local homes = {}
for _, home in ipairs(HOMES) do
  if home.isOpen then homes[#homes + 1] = home end
end

local now, pen, clerks, garden = { year = 2026, yday = 1, hour = HOURS[1] }, nil, nil, nil
local pass, showAll, looked = HomePen.pass, HomeClerks.showAll, HomeGarden.looked
function HomePen.pass(self)
  pen, self.world.now = self, function() return now end
  return pass(self)
end
function HomeClerks.showAll(self)
  clerks = self
  return showAll(self)
end
function HomeGarden.looked(self, all)
  garden = self
  return looked(self, all)
end

local function settle()
  Kit.waitFor(function() return not M.Warp._busy end, 600)
  Kit.finish()
end

local function placeOf(home)
  for _, place in ipairs(Homes.places) do
    if place.id == home.yard then return place.yard end
  end
end

local function setFlag(name) Kit.setFlag(Homes.flags + assert(Homes.story.flags[name], name)) end

local function go(home, x, y, facing)
  if home.room == BASE then Rse.setVar("VAR_SECRET_BASE_INITIALIZED", 0, Kit.session()) end
  Kit.go(home.room, x, y, facing or "down")
  settle()
end

local function goYard(home)
  Kit.go(home.yard, home.at[1], home.at[2], "left")
  settle()
end

-- By the game's own scripts, that ask whether this will be the base.
local function makeBase()
  Kit.go(unpack(OUTSIDE))
  settle()
  Base._curId = BASE_NUMBER
  Base.startScript("SecretBase_EventScript_InitSecretBase")
  Kit.waitFor(function() return M.Map.current == BASE end, 600)
  Kit.press("a", function() return Choice.isOpen() end, 60)
  Kit.tap("a", 200)
  settle()
end

local function pieceOf(home) return C.decorations.byName["DECOR_" .. home.piece] end

-- A desk with a doll on it, as the save has them.
local function decorate(home)
  local list = Decor.context(Kit.session(), false)
  for i, piece in ipairs({ { DESK, home.desk }, { pieceOf(home), home.doll } }) do
    Box.add(piece[1], Kit.session())
    list.items[i], list.pos[i] = piece[1], Decor.encodePos(unpack(piece[2]))
  end
end

local function plant(home)
  local yard = placeOf(home)
  for bed = 1, #yard.beds do
    if bed <= 8 then Trees.plant(yard.first + bed - 1, home.berry, 1, true, Kit.session()) end
  end
end

local function own(home)
  if home.sold then
    setFlag(home.sold)
    M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars[home.present], 1)
  else
    makeBase()
  end
  go(home, home.desk[1], home.desk[2] + 1, "down")
  decorate(home)
  if not clerks:isHired("shop") then clerks:hire("shop") end
  clerks:put("shop", home.clerk[1], home.clerk[2])
  plant(home)
end

local function isSeen(x, y)
  for _, id in ipairs(Objects._order) do
    local who = Objects._byId[id]
    if who.cellX == x and who.cellY == y and not who.hidden then return true end
  end
  return false
end

local function checkRoom(home, when)
  go(home, home.desk[1], home.desk[2] + 1, "down")
  local list = Decor.context(Kit.session(), false)
  local stand = {}
  for i, id in ipairs(list.items) do
    if id ~= 0 then stand[#stand + 1] = id .. "@" .. list.pos[i] end
  end
  local want = ("%d@%d %d@%d"):format(DESK, Decor.encodePos(unpack(home.desk)), pieceOf(home),
    Decor.encodePos(unpack(home.doll)))
  Kit.equal(table.concat(stand, " "), want, when .. ": what stands in " .. home.room)
  Kit.check(isSeen(unpack(home.doll)), "and the doll is seen")
  Kit.equal(clerks:at(unpack(home.clerk)), "shop", "its SHOP where it was put")
end

local function visitorsAreRight(home, record)
  local yard, names, spots = placeOf(home), {}, {}
  for _, group in ipairs(PenVisitors.LISTS[yard.pen.list]) do
    for _, name in ipairs(group.species) do names[name] = true end
  end
  for _, one in ipairs(record.visitors) do
    if not names[one.species] or spots[one.spot] then return false end
    spots[one.spot] = true
  end
  for spot, at in ipairs(yard.pen.spots) do
    if isSeen(at[1], at[2]) ~= (spots[spot] or false) then return false end
  end
  return #record.visitors >= 1 and #record.visitors <= PenVisitors.MOST
end

local function checkYard(home, when)
  goYard(home)
  local yard = placeOf(home)
  local record = pen:record(yard)
  local who = {}
  for _, one in ipairs(record.visitors) do who[#who + 1] = one.species end
  Kit.check(visitorsAreRight(home, record), ("%s: %s has %s"):format(when, yard.key, table.concat(who, " ")))
  local basket, others = garden:basket(yard), 0
  for berry in pairs(basket) do others = others + (tonumber(berry) == home.berry and 0 or 1) end
  local count = basket[tostring(home.berry)] or 0
  local isRight = others == 0 and count >= (home.count or 0) and count <= 999
  Kit.check(isRight, "its GARDENER has " .. count .. ", all its own")
  home.count = count
  local first = Trees.get(Kit.session(), yard.first)
  Kit.check(first.berry == home.berry and first.stage > 0, "and its beds are planted")
end

local function wait(days)
  Kit.go(unpack(OUTSIDE))
  now.yday = now.yday + days
  while now.yday > DAYS_A_YEAR do now.year, now.yday = now.year + 1, now.yday - DAYS_A_YEAR end
  Trees.timeUpdate(Kit.session(), days * DAY)
end

local function year()
  M.Party.giveMon(Kit.session(), 25, 40)
  for _, home in ipairs(homes) do own(home) end
  for _, home in ipairs(homes) do setFlag(HomeYard.flag(placeOf(home), "GARDENER")) end
  local passed = 0
  for round, days in ipairs(JUMPS) do
    wait(days)
    passed, now.hour = passed + days, HOURS[round % #HOURS + 1]
    local when = "day " .. passed
    for _, home in ipairs(homes) do
      checkRoom(home, when)
      checkYard(home, when)
    end
    if round % 2 == 0 then
      local home = homes[round / 2 % #homes + 1]
      goYard(home)
      Kit.saveAndContinue()
      Kit.equal(M.Map.current, home.yard, "saved and continued there")
    end
  end
  for i, home in ipairs(homes) do
    go(home, home.desk[1], home.desk[2] + 1, "down")
    Kit.shot("year-room" .. i)
    goYard(home)
    Kit.shot("year-yard" .. i)
  end
end

-- Whoever is in the pen wins.
local function lose(home)
  goYard(home)
  local yard = placeOf(home)
  local at = yard.pen.spots[pen:record(yard).visitors[1].spot]
  Kit.go(home.yard, at[1], at[2] + 1, "up")
  settle()
  local mon = Kit.session().party[1]
  mon.hp = 1
  Kit.tap("a", 20)
  Kit.check(Kit.press("a", M.Battle.isActive, 300), "a battle in " .. yard.key)
  local function isOver() return not M.Battle.isActive() and M.Map.current ~= home.yard end
  Kit.check(Kit.press("a", isOver, 1500), "is lost")
  settle()
  Kit.check(Kit.session().party[1].hp > 1, "the team rests in " .. M.Map.current)
  Kit.check(not Kit.busy(), "and one can walk")
  goYard(home)
  Kit.check(isSeen(at[1], at[2]), "who won is still in the pen")
end

local function losses()
  M.Party.giveMon(Kit.session(), 129, 5) -- a MAGIKARP
  for _, home in ipairs(homes) do own(home) end
  for _, home in ipairs(homes) do lose(home) end
  for _, home in ipairs(homes) do checkRoom(home, "after losing") end
end

local PARTS = { year, losses }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_year", parts)
