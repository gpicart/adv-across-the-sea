-- Who takes the player somewhere in Johto: they walk together, one behind the
-- other, with the song of Crystal's walks, and arrive.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/guides.lua
--
-- With an import of Crystal the song is Crystal's (see johtoair.lua).
-- PART=<name> is one of them.  SHOT_DIR gets pictures of each one.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J, crystal = dofile(HERE .. "johto_kit.lua"), dofile(HERE .. "lib/crystal_songs.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Johto = require("mods.adv_across_the_sea.src.Johto")
local Audio = require("src.core.game3.audio")

local STILL, LONG, EVERY = 60, 4000, 90
local UNOWN = 201
local VIOLET, RUINS, CHERRYGROVE = "JO_VIOLET_CITY", "JO_RUINS_OF_ALPH", "JO_CHERRYGROVE_CITY"

-- Where the last step or the talk is; who guides, and where the player ends.
local WALKS = {
  { "earl-left", VIOLET, 12, 32, "right", who = "earl", talks = true, ends = VIOLET .. " 29,34" },
  { "earl-right", VIOLET, 14, 32, "left", who = "earl", talks = true, ends = VIOLET .. " 29,34" },
  { "earl-below", VIOLET, 13, 33, "up", who = "earl", talks = true, ends = VIOLET .. " 29,34" },
  { "guide-up", CHERRYGROVE, 43, 10, "left", who = "guide", vars = { GUIDE = 0 }, var = "GUIDE",
    ends = CHERRYGROVE .. " 32,14" },
  { "guide-down", CHERRYGROVE, 43, 11, "left", who = "guide", vars = { GUIDE = 0 }, var = "GUIDE",
    ends = CHERRYGROVE .. " 32,14" },
  { "watcher-first", "JO_NEW_BARK_TOWN", 8, 14, "left", who = "watcher", vars = { ELM = 0 }, song = "help",
    ends = "JO_NEW_BARK_TOWN 9,14" },
  { "watcher-last", "JO_NEW_BARK_TOWN", 8, 17, "left", who = "watcher", vars = { ELM = 1 }, song = "help",
    ends = "JO_NEW_BARK_TOWN 9,17" },
  { "ruins-down", RUINS, 12, 16, "right", who = "scholar", vars = { RUINS = 0 }, unown = true, var = "RUINS" },
  { "ruins-side", RUINS, 12, 16, "down", who = "scholar", vars = { RUINS = 0 }, unown = true, var = "RUINS" },
}

-- Asked once the game has loaded its tables.
local function songOf(row)
  local songs = M.Constants.of("emerald").songs.byName
  if row.song == "help" then return crystal and crystal.Mom or songs.MUS_HELP end
  return crystal and crystal.ShowMeAround or songs.MUS_RG_FOLLOW_ME
end

local function placeOf(id)
  for _, place in ipairs(Johto.places) do if place.id == id then return place end end
end

local function person(id, name)
  for i, row in ipairs(placeOf(id).people) do if row[1] == name or row.name == name then return i end end
end

local function begin(row)
  J.begin("JO_VIOLET_CENTER", 7, 6)
  for _, name in ipairs({ "EARL_INSIDE", "GUIDE_INSIDE", "RUINS_SCHOLAR_OFF" }) do
    Kit.setFlag(J.flagId(name), false) -- whoever has gone in is out again
  end
  if row.unown then
    local letters = require("mods.adv_across_the_sea.src.RuinSecrets")
    M.Party.giveMon(M.Session, UNOWN, 5, nil, { fixedPersonality = letters.personality(3, math.random) })
  end
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  Kit.go(row[2], row[3], row[4], row[5])
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  if row.talks then Kit.press("a", M.Message.isOpen, 200) else Kit.step(row[5]) end
end

-- Goes on until nothing is left to see, and says how it went: how many cells
-- they walked together, and whether they were ever more than one apart.
local function follow(row)
  local id, song = person(row[2], row.who), songOf(row)
  local seen = { steps = 0, apart = 0 }
  local lastX, lastY = M.Player.cellX, M.Player.cellY
  for frame = 1, LONG do
    if not Kit.busy() then break end
    local he, x, y = M.Objects.find(id), M.Player.cellX, M.Player.cellY
    if Audio.currentMapMusic() == song then
      seen.song = true
      if (x ~= lastX or y ~= lastY) and he and M.Map.current == row[2] then
        seen.steps = seen.steps + 1
        seen.apart = math.max(seen.apart, math.abs(he.cellX - x) + math.abs(he.cellY - y))
      end
    end
    lastX, lastY = x, y
    if frame % EVERY == 0 then Kit.shot(row[1] .. "-" .. frame) end
    if M.Message.isOpen() then Kit.tap("a", 2) else U.wait(1) end
  end
  return seen
end

local function walk(row)
  begin(row)
  local seen = follow(row)
  check(seen.song, row[1] .. ": the song of the walk sounds")
  check(seen.steps >= 2, "they walk together: " .. seen.steps)
  check(seen.apart <= 2, "one behind the other: " .. seen.apart)
  if row.ends then equal(Kit.where(), row.ends, "and that is where they arrive") end
  if row.var then equal(J.var(row.var), 2, "and it is over") end
  U.wait(STILL)
  check(Audio.currentMapMusic() ~= songOf(row), "then the place's own song again")
  Kit.shot(row[1] .. "-end")
end

local function all()
  local only, shard, of = os.getenv("PART"), (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  for i, row in ipairs(WALKS) do
    if (not only or only == row[1]) and i % tonumber(of) == tonumber(shard) then
      Kit.said = {}
      walk(row)
    end
  end
end

return Kit.run("guides", { all })
