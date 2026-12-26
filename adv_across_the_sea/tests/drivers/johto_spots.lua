-- Where a driver stands in Johto (johto_kit.lua), found in the places' own
-- files: next to a person, and before the way out to another map.  So the
-- drivers need no cells of their own when a map changes.
local SOURCE = "mods.adv_across_the_sea.src."
local WALK, TALL = 0x00, 0x18 -- what a cell that is walked says

local Spots = {}

local WAYS = {
  down = { 0, 1, back = "up" }, up = { 0, -1, back = "down" },
  left = { -1, 0, back = "right" }, right = { 1, 0, back = "left" },
}
local SIDES = { north = "up", south = "down", west = "left", east = "right" }
local ORDER = { "down", "left", "right", "up" }

local function source(name) return require(SOURCE .. name) end

local function placeOf(id)
  for _, place in ipairs(source("Johto").places) do
    if place.id == id then return place end
  end
  error("no place " .. id)
end

local function blocksOf(place)
  if place.room then return source("RoomBlocks").new(place) end
  return source("MapBlocks").new(source("MapGrid").new(place), source("MapThings"))
end

local function isFree(place, blocks, x, y)
  local grid = blocks.grid
  if x < 0 or y < 0 or x >= grid.width or y >= grid.height then return false end
  for _, person in ipairs(place.people) do
    if person[2] == x and person[3] == y then return false end
  end
  local cell = blocks:cell(x, y)
  return (cell.coll == WALK or cell.coll == TALL) and cell.behavior ~= 0x60
end

local function person(place, name)
  for _, row in ipairs(place.people) do
    if row.name == name or row.trainer == name then return row end
  end
  error(("nobody is %s in %s"):format(name, place.id))
end

-- The cell beside somebody, before them if it can be, and the way to them.
function Spots.beside(id, name)
  local place = placeOf(id)
  local blocks, who = blocksOf(place), person(place, name)
  for _, side in ipairs({ who[4], unpack(ORDER) }) do
    local step = WAYS[side]
    local x, y = who[2] + step[1], who[3] + step[2]
    if isFree(place, blocks, x, y) then return x, y, step.back end
  end
  error(("nobody reaches %s in %s"):format(name, id))
end

-- Along the edge that two maps share: a cell that is open in both.
local function acrossEdge(place, row)
  local other = placeOf(row.map)
  local here, there = blocksOf(place), blocksOf(other)
  local w, h = here.grid.width, here.grid.height
  local upright = row.dir == "west" or row.dir == "east"
  for at = 0, (upright and h or w) - 1 do
    local x = upright and (row.dir == "west" and 0 or w - 1) or at
    local y = upright and at or (row.dir == "north" and 0 or h - 1)
    local ox = upright and (row.dir == "west" and there.grid.width - 1 or 0) or at - row.offset
    local oy = upright and at - row.offset or (row.dir == "north" and there.grid.height - 1 or 0)
    if isFree(place, here, x, y) and isFree(other, there, ox, oy) then return x, y, SIDES[row.dir] end
  end
end

local PRESS = { door = "up", opening = "up", down = "down", left = "left", right = "right" }

-- Where to stand, and which way to walk, to go from one map into another.
function Spots.wayOut(from, to)
  local place = placeOf(from)
  for _, row in ipairs(place.connections or {}) do
    if row.map == to then
      local x, y, way = acrossEdge(place, row)
      if x then return x, y, way end
    end
  end
  for _, door in ipairs(place.doors or {}) do
    if door.to == to and not door.aside then
      local way = PRESS[door[3]]
      local step = WAYS[WAYS[way].back]
      return door[1] + step[1], door[2] + step[2], way
    end
  end
  error(("no way from %s to %s"):format(from, to))
end

return Spots
