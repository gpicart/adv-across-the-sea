-- Silver's scenes in Johto: when he speaks to the player he has come next to
-- them, they look at each other, and it is his song that sounds.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/silver_scenes.lua
--
-- With an import of Crystal the song is Crystal's (see johtoair.lua).
-- SHOT_DIR gets a picture of each one.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J, crystal = dofile(HERE .. "johto_kit.lua"), dofile(HERE .. "lib/crystal_songs.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Johto = require("mods.adv_across_the_sea.src.Johto")

local STILL, LONG = 100, 900
local MONDAY = 2 -- when he is at the LEAGUE

local date = os.date
rawset(os, "date", function(format, at)
  local out = date(format, at)
  if type(out) == "table" then out.wday = MONDAY end
  return out
end)

local AWAY = { down = { 0, 1 }, up = { 0, -1 }, left = { -1, 0 }, right = { 1, 0 } }

-- The last step to each one, or who is talked to, and what he says there.
local OLIVINE, TOWER = "JO_OLIVINE_CITY", "JO_SPROUT_TOWER_3F"
local SCENES = {
  { "road", "JO_CHERRYGROVE_CITY", says = "The one from", vars = { ELM = 3 }, gate = true },
  { "tower-right", TOWER, 9, 9, "up", says = "calls himself" },
  { "tower-left", TOWER, 6, 7, "down", says = "calls himself" },
  { "azalea", "JO_AZALEA_TOWN", 12, 12, "left", says = "Tell me something", vars = { AZALEA = 1 } },
  { "burned", "JO_BURNED_TOWER_1F", 10, 10, "left", says = "It's you", vars = { EUSINE_MET = 1 } },
  { "olivine-left", OLIVINE, 6, 14, "up", says = "You again" },
  { "olivine-right", OLIVINE, 14, 14, "up", says = "You again" },
  { "olivine-near", OLIVINE, 10, 14, "up", says = "You again" },
  { "olivine-beside", OLIVINE, 13, 12, "left", says = "You again" },
  { "hideout", "JO_ROCKET_HIDEOUT_B3F", says = "finish TEAM", vars = { ROCKETS = 4 }, gate = true },
  { "underground", "JO_GOLDENROD_SWITCH_ROOM", 21, 4, "left", says = "Stop right", vars = { RADIO = 2 } },
  { "victory-road", "JO_VICTORY_ROAD", 15, 7, "up", says = "going to the LEAGUE" },
  { "den", "JO_DRAGONS_DEN_B1F", 21, 23, "left", says = "So it's you", talks = true, on = { "CHAMPION" } },
  { "league", "JO_LEAGUE_CENTER", 4, 3, "up", says = "Going to the ELITE", vars = { SILVER_WAITS = 1 },
    on = { "CHAMPION", "SILVER_ANSWERED" } },
}

local function placeOf(id)
  for _, place in ipairs(Johto.places) do if place.id == id then return place end end
end

local function silver(id)
  for i, row in ipairs(placeOf(id).people) do if row[1] == "silver" then return M.Objects.find(i) end end
end

-- The cell beside the first of a scene's that is walked, and the way to it.
local function gateOf(row)
  for _, scene in ipairs(placeOf(row[2]).scenes) do
    local name, value = next(row.vars)
    if scene.var == name and scene.is == value then
      local x, y = scene.cells[1][1], scene.cells[1][2]
      for way, step in pairs(AWAY) do
        Kit.go(row[2], x, y, way)
        if M.Collision.isWalkable(x - step[1], y - step[2]) then return x - step[1], y - step[2], way end
      end
    end
  end
end

local function prepare(row)
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  for _, name in ipairs(row.on or {}) do Kit.setFlag(J.flagId(name)) end
end

local function begin(row)
  local x, y, way = row[3], row[4], row[5]
  if row.gate then x, y, way = gateOf(row) end
  prepare(row)
  Kit.go(row[2], x, y, way)
  prepare(row) -- who comes in may be asked again who is there
  if row.talks then Kit.press("a", M.Message.isOpen, 200) else Kit.step(way) end
end

local function faces(who, x, y)
  local way = AWAY[who.facing]
  return way and who.cellX + way[1] == x and who.cellY + way[2] == y
end

local function meet(row)
  J.begin("JO_VIOLET_CENTER", 7, 6)
  begin(row)
  Kit.waitFor(function()
    if Kit.wasSaid(row.says) then return true end
    if M.Message.isOpen() then Kit.tap("a", 2) end
  end, LONG)
  check(Kit.wasSaid(row.says), row[1] .. ": he says “" .. row.says .. "”")
  local he, x, y = silver(row[2]), M.Player.cellX, M.Player.cellY
  local far = he and math.abs(he.cellX - x) + math.abs(he.cellY - y)
  equal(far, 1, "from right beside the player")
  check(he.visible and not he.hidden and faces(he, x, y), "he is seen, and looks at the player")
  check(faces({ cellX = x, cellY = y, facing = M.Player.facing }, he.cellX, he.cellY), "who looks at him")
  equal(require("src.core.game3.audio").currentMapMusic(),
    crystal and crystal.LookRival or M.Constants.of("emerald").songs.byName.MUS_RG_ENCOUNTER_RIVAL, "with his song")
  U.wait(STILL)
  Kit.shot("silver-" .. row[1])
end

local function all()
  local only, shard, of = os.getenv("PART"), (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  for i, row in ipairs(SCENES) do
    if (not only or only == row[1]) and i % tonumber(of) == tonumber(shard) then
      Kit.said = {}
      meet(row)
    end
  end
end

return Kit.run("silver scenes", { all })
