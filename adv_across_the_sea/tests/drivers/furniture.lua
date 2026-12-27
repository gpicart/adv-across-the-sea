-- Nobody of Johto stands on a wall or on the furniture: every one of its
-- people is on a cell that is walked, or on the water, also in the rooms that
-- are FireRed's (`like`), which the suites can't see.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/furniture.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, check = Kit.M, Kit.check
local Johto = require("mods.adv_across_the_sea.src.Johto")

-- The three POKé BALLS on PROF. ELM's table.
local LAID = { ["JO_ELMS_LAB grass"] = true, ["JO_ELMS_LAB fire"] = true, ["JO_ELMS_LAB water"] = true }

-- Rooms of FireRed's with Johto's people in them, and from where they are seen.
local VISITS = {
  { "JO_CHERRYGROVE_MART", 5, 6 }, { "JO_VIOLET_MART", 5, 6 }, { "JO_AZALEA_MART", 5, 6 },
  { "JO_ECRUTEAK_MART", 6, 6 }, { "JO_OLIVINE_MART", 5, 6 }, { "JO_BLACKTHORN_MART", 6, 6 },
  { "JO_ECRUTEAK_CENTER", 9, 8 }, { "JO_CIANWOOD_CENTER", 9, 8 }, { "JO_LEAGUE_CENTER", 14, 15 },
}

local function stands(x, y)
  local collision = M.Collision
  return collision.isWalkable(x, y) or collision.isSurfable(collision.behavior(x, y))
end

local function everybody()
  J.begin("JO_NEW_BARK_TOWN", 12, 12)
  local maps, places, people = Kit.game.data.maps, 0, 0
  for _, place in ipairs(Johto.places) do
    M.Collision.bindMap(Kit.game, place.id, maps[place.id])
    places = places + 1
    for _, row in ipairs(place.people or {}) do
      people = people + 1
      local name = row.name or tostring(row[1])
      if not (LAID[place.id .. " " .. name] or stands(row[2], row[3])) then
        check(false, ("%s: %s at %d,%d"):format(place.id, name, row[2], row[3]))
      end
    end
  end
  check(places > 100 and people > 300, ("%d places with %d people"):format(places, people))
end

local function look()
  for _, visit in ipairs(VISITS) do
    Kit.go(visit[1], visit[2], visit[3], "up")
    Kit.shot("furniture-" .. visit[1])
  end
end

return Kit.run("furniture", { everybody, look })
