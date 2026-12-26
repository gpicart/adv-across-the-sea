-- What the drivers of Johto's story share (violet.lua, azalea.lua).
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local Spots = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_spots.lua")
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local TYPHLOSION, LEVEL = 157, 60
local SOURCE = "mods.adv_across_the_sea.src."

local JohtoKit = { Kit = Kit }

local function region() return require(SOURCE .. "Johto") end
local function constants() return M.Constants.of("emerald") end

function JohtoKit.flagId(name) return region().flags + region().story.flags[name] end
function JohtoKit.varId(name) return region().vars + region().story.vars[name] end
function JohtoKit.flag(name) return Kit.flag(JohtoKit.flagId(name)) end
function JohtoKit.var(name) return M.Flags.getVar(M.Space.store, nil, JohtoKit.varId(name)) end
function JohtoKit.setVar(name, value) M.Flags.setVar(M.Space.store, nil, JohtoKit.varId(name), value) end
function JohtoKit.has(item)
  local number = constants().items.byName[item] or require(SOURCE .. "JohtoItems").numbers()[item]
  return M.Bag.get(Kit.session().bag, number)
end

-- In `place`, with Elm's errand done and one strong POKéMON.
function JohtoKit.begin(place, x, y)
  M.Session = Kit.session()
  M.Session.party = {}
  Kit.go(place, x, y, "up")
  JohtoKit.setVar("ELM", 5)
  M.Party.giveMonToPlayer(M.Session, TYPHLOSION, LEVEL)
  Kit.setFlag(constants().flags.byName.FLAG_SYS_POKEMON_GET)
  Kit.setFlag(constants().flags.byName.FLAG_SYS_POKEDEX_GET)
end

-- A battle that is about to begin, won, with its picture and what is said
-- after it.
function JohtoKit.win(name)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(200)
  Kit.shot(name .. "-battle")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  M.Party.healAll(M.Session.party)
  Story.setLevel(M.Session.party[1], LEVEL)
end

-- Next to somebody, looking at them.
function JohtoKit.meet(id, name)
  local x, y, way = Spots.beside(id, name)
  Kit.go(id, x, y, way)
end

-- Up to somebody who is a trainer, and beaten.  `away`: where that ends.
function JohtoKit.beat(id, name, away)
  JohtoKit.meet(id, name)
  Kit.shot(name)
  Kit.tap("a", 20)
  JohtoKit.win(name)
  local _, number = require(SOURCE .. "OwnTrainers").named({ region = region() }, name)
  Kit.check(Kit.flag(M.Flags.trainerFlagId(region().trainers + number)), name .. " is beaten")
  Kit.equal(M.Map.current, away or id, "and the player is at")
end

-- From one map into another, by the edge they share or by a door.
function JohtoKit.cross(from, to)
  local x, y, way = Spots.wayOut(from, to)
  Kit.go(from, x, y, way)
  for _ = 1, 4 do
    if M.Map.current == from and not M.Warp._busy then Kit.step(way) end
  end
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, to, "walking " .. way .. " from " .. from)
end

return JohtoKit
