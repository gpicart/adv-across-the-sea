-- Whoever has something to say in Johto walks up to the player, as in Crystal:
-- in each scene, who speaks stands beside them at the first words, and nobody
-- stands still who should walk.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/scene_walks.lua
--
-- PART=<name> is one of them.  SHOT_DIR gets a picture of each every EVERY
-- frames (30).
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local Story = require("tests.drivers.em_story_util")
local M, U, check = Kit.M, Kit.U, Kit.check
local Johto = require("mods.adv_across_the_sea.src.Johto")
local HallOfFame = require("src.ui.game3.hall_of_fame")

local MISSED = 2 -- steps that a press may hide
local STRONG = 100 -- the level of who fights
local QUIET = 150 -- frames without anything: the scene is over
local LONG, EVERY = 6000, tonumber(os.getenv("EVERY") or 30)

-- Where the step or the talk begins, and the way; `who` speaks, `steps` how
-- many cells they walk at least; `gone`: whether they have left at the end;
-- `comes`: it begins on coming in from there, or `climbs`, from those stairs;
-- `far`: who does not need to be beside the player.
-- `items` are in the BAG, and `badges` all of them won.
local WALKS = {
  { "bridget", "JO_GOLDENROD_GYM", 15, 8, "down", who = "bridget", steps = 2, vars = { WHITNEY = 1 } },
  { "eusine-hello", "JO_BURNED_TOWER_1F", 7, 16, "up", who = "eusine", steps = 10, vars = { EUSINE_MET = 0 },
    comes = "JO_ECRUTEAK_CITY" },
  { "burned-silver", "JO_BURNED_TOWER_1F", 10, 10, "left", who = "silver", steps = 3,
    vars = { BURNED = 0, EUSINE_MET = 1 } },
  { "burned-fall", "JO_BURNED_TOWER_1F", 9, 10, "left", who = "silver", steps = 0, far = true,
    vars = { BURNED = 1, EUSINE_MET = 1 } },
  { "beasts", "JO_BURNED_TOWER_B1F", 14, 11, "up", who = "suicune", steps = 4, far = true, vars = { BEASTS = 0 } },
  { "eusine-thanks", "JO_BURNED_TOWER_B1F", 14, 14, "down", who = "eusine", steps = 6, gone = true,
    vars = { BEASTS = 1 }, flags = { EUSINE_OFF_CELLAR = false } },
  { "toll", "JO_ROUTE_43_GATE", 4, 6, "up", who = "taker", steps = 2, vars = { TOLL = 0 } },
  { "toll-edge", "JO_ROUTE_43_GATE", 3, 6, "up", who = "taker", steps = 4, vars = { TOLL = 0 } },
  { "bill", "JO_ECRUTEAK_CENTER", 9, 5, "right", who = "bill", steps = 6, talks = true, gone = true },
  { "seller", "JO_MAHOGANY_TOWN", 17, 14, "right", who = "seller", steps = 2, vars = { ROAD_CLOSED = 0, RADIO = 0 } },
  { "seller-below", "JO_MAHOGANY_TOWN", 17, 15, "right", who = "seller", steps = 4,
    vars = { ROAD_CLOSED = 0, RADIO = 0 } },
  { "shop", "JO_MAHOGANY_SHOP", 4, 7, "up", who = "lance", steps = 7, gone = true, comes = "JO_MAHOGANY_TOWN",
    vars = { ROCKETS = 2 }, flags = { LANCE_OFF_SHOP = false } },
  { "ashore", "JO_ROUTE_27", 24, 9, "up", who = "welcome", steps = 14, vars = { LEAGUE_ROAD = 0 } },
  { "guard-32", "JO_ROUTE_32", 22, 9, "down", who = "guard", steps = 4, vars = { ROUTE_32 = 0 } },
  { "ruins", "JO_RUINS_RESEARCH_CENTER", 3, 6, "up", who = "counter", steps = 2, vars = { RUINS = 1 } },
  { "keeper", "JO_ECRUTEAK_CITY", 46, 17, "up", who = "keeper", steps = 1, talks = true, gone = true,
    items = { "ITEM_CLEAR_BELL" } },
  { "sage", "JO_SAGES_HALL", 7, 4, "up", who = "guard", steps = 1, talks = true, gone = true, badges = true },
  { "jasmine", "JO_LIGHTHOUSE_6F", 5, 8, "right", who = "jasmine", steps = 8, talks = true, gone = true,
    items = { "ITEM_SECRETPOTION" } },
  { "jasmine-below", "JO_LIGHTHOUSE_6F", 6, 9, "up", who = "jasmine", steps = 12, talks = true, gone = true,
    items = { "ITEM_SECRETPOTION" }, flags = { JASMINE_OFF_TOWER = false } },
  { "floria", "JO_ROUTE_36", 33, 13, "up", who = "floria", steps = 8, talks = true, gone = true },
  { "tree", "JO_ROUTE_36", 35, 10, "up", who = "tree", steps = 0, talks = true },
  { "mom", "JO_PLAYERS_HOUSE_1F", 10, 2, "left", who = "mom", steps = 4, climbs = "JO_PLAYERS_HOUSE_2F",
    vars = { MOM_CAME = 0, ELM = 0 } },
  { "wait", "JO_ELMS_LAB", 6, 7, "down", who = "elm", steps = 0, far = true, vars = { ELM = 1 } },
  { "aide", "JO_ELMS_LAB", 6, 8, "down", who = "aide", steps = 6, vars = { ELM = 2, AIDE = 1 } },
  { "egg", "JO_MR_POKEMONS_HOUSE", 5, 7, "up", who = "oak", steps = 4, comes = "JO_ROUTE_30", gone = true,
    vars = { ELM = 2 } },
  { "new-bark-silver", "JO_NEW_BARK_TOWN", 17, 8, "right", who = "silver", steps = 2, talks = true, vars = { ELM = 0 },
    flags = { SILVER_GONE = false } },
  { "lake-lance", "JO_LAKE_OF_RAGE", 21, 31, "up", who = "lance", steps = 7, talks = true, gone = true,
    flags = { LANCE_OFF_LAKE = false } },
  { "clair", "JO_DRAGON_SHRINE", 5, 3, "up", who = "master", steps = 4, far = true, talks = true,
    vars = { DRAGONS = 1 }, answers = { "no", "yes", "no", "yes", "no" } },
  { "clair-left", "JO_DRAGON_SHRINE", 4, 2, "right", who = "master", steps = 4, far = true, talks = true,
    vars = { DRAGONS = 1 }, answers = { "no", "yes", "no", "yes", "no" } },
  { "clair-right", "JO_DRAGON_SHRINE", 6, 2, "left", who = "master", steps = 4, far = true, talks = true,
    vars = { DRAGONS = 1 }, answers = { "no", "yes", "no", "yes", "no" } },
  { "eusine-beach", "JO_CIANWOOD_CITY", 11, 17, "up", who = "eusine", steps = 16, gone = true, vars = { BEASTS = 2 },
    flags = { EUSINE_OFF_CIANWOOD = true } },
  { "suicune-42", "JO_ROUTE_42", 32, 19, "up", who = "suicune", steps = 6, far = true, gone = true,
    vars = { BEASTS = 3 }, flags = { SUICUNE_OFF_ROUTE_42 = false } },
  { "tin-left", "JO_TIN_TOWER_1F", 7, 17, "up", who = "eusine", steps = 2, gone = true, vars = { TIN_TOWER = 0 } },
  { "tin-right", "JO_TIN_TOWER_1F", 8, 17, "up", who = "eusine", steps = 2, gone = true, vars = { TIN_TOWER = 0 } },
  { "azalea-silver", "JO_AZALEA_TOWN", 12, 12, "left", who = "silver", steps = 14, gone = true,
    vars = { AZALEA = 1 } },
  { "road-silver", "JO_CHERRYGROVE_CITY", 41, 10, "right", who = "silver", steps = 18, gone = true,
    vars = { GUIDE = 2, ELM = 3 } },
  { "olivine-silver", "JO_OLIVINE_CITY", 7, 12, "right", who = "silver", steps = 8, gone = true,
    vars = { OLIVINE = 0 } },
  { "olivine-round", "JO_OLIVINE_CITY", 13, 12, "left", who = "silver", steps = 13, gone = true,
    vars = { OLIVINE = 0 } },
  { "olivine-road", "JO_OLIVINE_CITY", 14, 14, "up", who = "silver", steps = 14, gone = true, vars = { OLIVINE = 0 } },
  { "last-silver", "JO_VICTORY_ROAD", 14, 7, "up", who = "silver", steps = 26, gone = true,
    vars = { VICTORY_ROAD = 0 } },
  { "hideout-silver", "JO_ROCKET_HIDEOUT_B3F", 9, 13, "left", who = "silver", steps = 26, gone = true,
    vars = { ROCKETS = 4 } },
  { "ambush", "JO_ROCKET_HIDEOUT_B2F", 14, 17, "down", who = "ariana", steps = 20, far = true, gone = true,
    vars = { ROCKETS = 6 }, helper = "SPECIES_METAGROSS" },
  { "red", "JO_LAKE_OF_RAGE", 18, 25, "up", who = "lance", steps = 7, far = true, talks = true, vars = { ROCKETS = 0 },
    flags = { RED_GYARADOS_GONE = false, LANCE_OFF_LAKE = true } },
  { "tower-end", "JO_RADIO_TOWER_5F", 16, 6, "right", who = "director", steps = 18, gone = true, vars = { RADIO = 4 },
    flags = { RADIO_ROCKETS_OFF = false } },
  { "sprout-silver", "JO_SPROUT_TOWER_3F", 6, 9, "up", who = "silver", steps = 1, gone = true, vars = { TOWER = 0 } },
  { "apprentice", "JO_ILEX_FOREST", 11, 31, "up", who = "duck", steps = 4, far = true, talks = true,
    vars = { DUCK = 0 } },
  { "clair-sorry", "JO_DRAGONS_DEN_B1F", 19, 30, "down", who = "clair", steps = 8, comes = "JO_DRAGON_SHRINE",
    vars = { DRAGONS = 2 } },
  { "champion", "JO_LANCES_ROOM", 5, 6, "up", who = "mary", steps = 6,
    helper = "SPECIES_METAGROSS", vars = { LEAGUE_ROOM = 5 } },
}

local function person(id, name)
  for _, place in ipairs(Johto.places) do
    for i, row in ipairs(place.id == id and place.people or {}) do
      if row.name == name or row[1] == name then return i + (place.keep or 0) end
    end
  end
end

local BADGES = { "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }

local function itemId(name)
  return require("mods.adv_across_the_sea.src.JohtoItems").numbers()[name]
    or M.Constants.of("emerald").items.byName[name]
end

local function set(row)
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  for name, value in pairs(row.flags or {}) do Kit.setFlag(J.flagId(name), value) end
  for _, badge in ipairs(row.badges and BADGES or {}) do Kit.setFlag(J.flagId(badge .. "_BADGE"), true) end
  for _, item in ipairs(row.items or {}) do
    if J.has(item) == 0 then M.Bag.add(M.Session.bag, itemId(item), 1) end
  end
end

local function begin(row)
  J.begin("JO_VIOLET_CENTER", 7, 6)
  Story.setLevel(M.Session.party[1], STRONG)
  if row.helper then Story.giveMon(row.helper, STRONG) end
  set(row)
  if row.climbs then return J.climb(row.climbs, row[3], row[4], row[5], row[2], "down the stairs") end
  if row.comes then return J.cross(row.comes, row[2]) end
  Kit.go(row[2], row[3], row[4], row[5])
  set(row)
  if row.talks then Kit.press("a", M.Message.isOpen, 200) else Kit.step(row[5]) end
end

local function isBeside(he)
  return math.abs(he.cellX - M.Player.cellX) + math.abs(he.cellY - M.Player.cellY) == 1
end

-- `answers`: which question of a talk this is, and the button for it.
local function button(row, seen)
  local isAsked = row.answers and M.Boxes.isOpen()
  if not isAsked then return "a" end
  seen.asked = (seen.asked or 0) + 1
  return row.answers[seen.asked] == "no" and "b" or "a"
end

-- One frame of a scene, on what was seen until then.
local function look(id, seen)
  local he = M.Objects.find(id)
  local at = he and he.cellX .. "," .. he.cellY
  if at and seen.at and at ~= seen.at then seen.steps = seen.steps + 1 end
  seen.at = at or seen.at
  if he and M.Message.isOpen() and isBeside(he) then seen.beside = true end
end

-- What is said after the battle is a part of the scene.
local function fight()
  if not M.Battle.isActive() then return end
  Story.fight(Kit.game)
end

local function watch(row)
  local id, seen, still = person(row[2], row.who), { steps = 0 }, 0
  for frame = 1, LONG do
    fight()
    still = Kit.busy() and 0 or still + 1
    if still > QUIET or HallOfFame.isOpen() then break end
    look(id, seen)
    if frame % EVERY == 0 then Kit.shot(("%s-%04d"):format(row[1], frame)) end
    if M.Message.isOpen() or M.Boxes.isOpen() then Kit.tap(button(row, seen), 2) else U.wait(1) end
  end
  local he = M.Objects.find(id)
  seen.isGone = not he or he.hidden or he.visible == false
  return seen
end

local function walk(row)
  begin(row)
  local seen = watch(row)
  check(seen.steps >= row.steps - MISSED, ("%s: %s walks: %d"):format(row[1], row.who, seen.steps))
  check(seen.beside or row.far, row.who .. " stands beside the player to speak")
  if row.gone then check(seen.isGone, row.who .. " has left") end
  check(not Kit.busy() or HallOfFame.isOpen(), "and the player walks on")
  Kit.shot(row[1] .. "-end")
end

local function all()
  local only, shard, of = os.getenv("PART"), (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  for i, row in ipairs(WALKS) do
    local isAsked = not only or (" " .. only .. " "):find(" " .. row[1] .. " ", 1, true)
    if isAsked and i % tonumber(of) == tonumber(shard) then
      Kit.said = {}
      walk(row)
    end
  end
end

return Kit.run("scene_walks", { all })
