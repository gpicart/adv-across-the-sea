-- The doors of Johto's houses: each opens where it is drawn, on the cell that
-- one walks into or on two of them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnImport = Kit.module("Johto"), Kit.module("OwnImport")
local DoorLeaves, Picture = Kit.module("DoorLeaves"), Kit.module("Picture")

local CELL = 16
local import = OwnImport.new(Johto, Kit.module("MapThings"), nil, nil)
local doors = import.doors
-- The blocks of FireRed's doors that Johto's towns use: a sliding one, a
-- double one and that of a department store.
local host = { doors = {}, by_mid = {} }
for _, block in ipairs({ 98, 347, 660 }) do
  host.doors["kanto." .. block] = { file = "kanto." .. block, frame_width = CELL, frame_height = CELL }
  host.by_mid[block] = { tile = "kanto." .. block, sound = "sliding" }
end
doors:lend(host)

local ours, theirs = 0, 0
local function checkDoor(place, door, list)
  local what, blocks = ("%s %d,%d"):format(place.id, door[1], door[2]), import.blocks[place.id]
  local entry = list.by_mid[blocks.numbers[door[2] * blocks.grid.width + door[1] + 1]]
  if not entry then return t.check(false, what .. " opens") end
  local row = list.doors[entry.tile]
  if not row.left then
    theirs = theirs + 1
    return
  end
  ours = ours + 1
  local middle = row.left + row.frame_width / 2
  local isWhole = math.abs(middle - CELL / 2) <= 1 -- but for a pixel, as in the homes
  t.check(isWhole or middle == 0 or middle == CELL, what .. " is in the middle of its cell, at " .. middle)
  local foot = row.down + row.frame_height
  t.check(foot > CELL / 2 and foot <= CELL + 2, what .. " ends on its cell, at " .. foot)
  local house = blocks.list[blocks.numbers[door[2] * blocks.grid.width + door[1] + 1]].cell.things
  house = house[#house]
  -- What is higher than its cells is drawn after the door, over it.
  local free = (house.kind.cells[2] - 1 - (house.y - door[2])) * CELL
  t.check(-row.down <= free, what .. " is not covered by its own house")
  t.equal(#doors:read("x/doors/" .. entry.tile .. ".rgba"), row.width * row.height * 4, what .. " has its pictures")
end

for _, place in ipairs(Johto.places) do
  local blocks = import.blocks[place.id]
  if blocks and blocks.numbers and not place.room then
    local list = doors:list(place.id)
    for _, door in ipairs(place.doors or {}) do
      if door[3] == "door" then checkDoor(place, door, list) end
    end
  end
end
-- And no house has a door that nobody can open: under each that is drawn there
-- is one of the place, on its row or on the two above.
local kinds = Kit.module("MapThings")
-- Those drawn with the host's tiles are bridges, hills and the like: no doors.
local function takesTiles(draw) return debug.getinfo(draw, "u").nparams > 0 end
local function leads(cells, thing, door)
  for x = math.floor(door.x / CELL), math.floor((door.x + door.w - 1) / CELL) do
    for up = 0, 2 do
      if cells[thing[2] + x .. "," .. thing[3] - up] then return true end
    end
  end
  return false
end
local function checkDrawn(place)
  local cells = {}
  for _, door in ipairs(place.doors or {}) do cells[door[1] .. "," .. door[2]] = true end
  for _, thing in ipairs(place.things or {}) do
    local name, x, y = thing[1], thing[2], thing[3]
    local draw = kinds[name] and kinds[name].draw
    local picture = draw and not takesTiles(draw) and draw() or {}
    for _, door in ipairs(picture.doors or {}) do
      t.check(leads(cells, thing, door), ("%s: the door of %s %d,%d opens"):format(place.id, name, x, y))
    end
  end
end
for _, place in ipairs(Johto.places) do
  if not place.room then checkDrawn(place) end
end

-- One of a room, a piece of furniture: behind its panes is the quay, not the dark.
local function checkRoom(id, x, y)
  local blocks = import.blocks[id]
  local list = doors:list(id)
  local entry = list.by_mid[blocks.numbers[y * blocks.grid.width + x + 1]]
  if not entry then return t.check(false, id .. "'s door opens") end
  local row = list.doors[entry.tile]
  t.equal(row.left + row.frame_width / 2, CELL / 2, id .. "'s door is in the middle of its cell")
  t.check(row.down + row.frame_height <= CELL, id .. "'s door ends on the wall")
  t.equal(entry.sound, "sliding", id .. "'s door slides")
  local picture, door = doors:at(id, x, y)
  local isSeen = true
  local open = DoorLeaves.frame(picture, door, DoorLeaves.FRAMES - 1)
  for at = 0, door.w * door.h - 1 do isSeen = isSeen and open[at] == door.behind[at] end
  t.check(isSeen, id .. "'s door, once open, shows what is outside")
end
checkRoom("JO_OLIVINE_PORT", 7, 1)
t.check(ours > 40 and theirs > 20, ("doors of ours (%d) and of Kanto's blocks (%d)"):format(ours, theirs))

-- What hangs before a door stays there while it opens.
local WOOD, CLOTH = { 200, 120, 40 }, { 0, 0, 248 }
local function painted(kind)
  return Picture.draw(12, 12, function(c)
    c:box(WOOD, 0, 0, 12, 12)
    c:door(kind, 1, 1, 10, 10)
    c:box(CLOTH, 1, 1, 10, 3)
  end)
end
local function count(kind, frame, rgb)
  local picture, found = painted(kind), 0
  local colors = DoorLeaves.frame(picture, picture.doors[1], frame)
  for at = 0, 99 do
    if colors[at] == Picture.color(rgb) then found = found + 1 end
  end
  return found
end
for _, kind in ipairs({ "swing", "pair", "slide", "glass" }) do
  t.equal(count(kind, 2, CLOTH), 30, kind .. ": the cloth stays")
  t.check(count(kind, 0, WOOD) > count(kind, 1, WOOD) and count(kind, 1, WOOD) > 0, kind .. ": it opens bit by bit")
  t.equal(count(kind, 2, WOOD), 0, kind .. ": nothing is left of it once open")
end
t.equal(count("open", 2, WOOD), 70, "a way in that is always open stays as it is")
t.finish()
