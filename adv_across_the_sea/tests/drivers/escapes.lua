-- The ESCAPE ROPE and DIG in Johto by the buttons' ways: out of SPROUT TOWER
-- and of ILEX FOREST, not from a GYM; and from every place where they work
-- one lands on a cell that is walked.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/escapes.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local SOURCE = "mods.adv_across_the_sea.src."
local Johto, OwnEscapes = require(SOURCE .. "Johto"), require(SOURCE .. "OwnEscapes")

local ROPE, STILL = 85, 30
local OPEN = { true, true, true } -- the kinds of map in the open
local NEVER = "JO_ROUTE_28 34,8" -- the side of a gate that is against the rock
local IN = { door = true, opening = true, down = true, up = true, left = true, right = true }

local function moves() return require("src.core.game3.field_moves") end

local function canDig()
  local def = Kit.game.data.maps[M.Map.current]
  return moves().digFromMenu({ session = Kit.session(), party = {}, mapType = def.mapType, mon = {},
    canEscapeRope = tonumber(def.allowEscaping) == 1 }).ok
end

local function rope() return require("src.core.game3.item_use").useField(Kit.session(), Kit.session().bag, ROPE) end

local function escapes(to, x, y)
  check(canDig(), "DIG works in " .. M.Map.current)
  require("src.core.game3.bag").add(Kit.session().bag, ROPE, 1)
  check(rope(), "the ESCAPE ROPE too")
  Kit.waitFor(function()
    if M.Message.isOpen() then Kit.tap("a", 4) end
    return M.Map.current == to and not M.Warp._busy
  end, 900)
  U.wait(STILL)
  equal(Kit.where(), ("%s %d,%d"):format(to, x, y), "out in the open")
end

local function tower()
  J.begin("JO_VIOLET_CITY", 23, 12)
  J.through("JO_VIOLET_CITY", 23, 10, "up", "JO_SPROUT_TOWER_1F", "into the tower")
  Kit.go("JO_SPROUT_TOWER_3F", 9, 11, "up")
  escapes("JO_VIOLET_CITY", 23, 10)
  Kit.shot("escapes-tower")
end

local function forest()
  J.through("JO_ROUTE_34", 21, 36, "down", "JO_ROUTE_34_GATE", "into the gate")
  Kit.go("JO_ILEX_FOREST", 6, 8, "up")
  J.through("JO_ILEX_FOREST", 6, 8, "up", "JO_ROUTE_34_GATE", "back to the gate")
  Kit.go("JO_ILEX_FOREST", 6, 10, "down")
  escapes("JO_ROUTE_34", 21, 36)
  Kit.shot("escapes-forest")
end

local function gym()
  Kit.go("JO_VIOLET_GYM", 11, 18, "up")
  check(not canDig(), "no DIG in a GYM")
  check(not rope(), "nor an ESCAPE ROPE")
  Kit.finish("a")
end

-- Every way from the open to an inside.
local function landings()
  local places, session, count = {}, {}, 0
  for _, place in ipairs(Johto.places) do places[place.id] = place end
  local keep = OwnEscapes.keeper(places, function() return session end)
  for _, place in ipairs(Johto.places) do
    for _, door in ipairs(OPEN[place.mapType] and place.id ~= "JO_ILEX_FOREST" and place.doors or {}) do
      if IN[door[3]] and places[door.to] and not OPEN[places[door.to].mapType] then
        session.escapeWarp = { map = place.id, x = door[1], y = door[2] + 1 }
        keep()
        local at = session.escapeWarp
        M.Collision.bindMap(Kit.game, place.id, Kit.game.data.maps[place.id])
        count = count + 1
        local where = ("%s %d,%d"):format(place.id, at.x, at.y)
        if where ~= NEVER and not (M.Collision.inBounds(at.x, at.y) and M.Collision.isWalkable(at.x, at.y)) then
          check(false, ("out of %s to %s"):format(door.to, where))
        end
      end
    end
  end
  check(count > 100, count .. " ways in from the open")
end

return Kit.run("escapes", { tower, forest, gym, landings })
