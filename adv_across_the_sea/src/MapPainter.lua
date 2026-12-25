-- Paints a map of ours whole: the ground, and on it whatever stands there,
-- from the back to the front.  It keeps two layers, as the engine draws them:
-- `under` and `over` the people, colours by y * width + x.  `stood` says where
-- the ground is hidden by something.
local folder = (...):gsub("[^.]+$", "")
local GroundPainter = require(folder .. "GroundPainter")
local Picture = require(folder .. "Picture")

local MapPainter = {}
MapPainter.__index = MapPainter

local CELL = 16
local PLANTS = { o = "orangeFlowers", h = "whiteFlowers" }

-- `pictures(name)` gives the picture of one of `things` (src/MapThings.lua).
function MapPainter.new(grid, things, pictures)
  return setmetatable({
    grid = grid, things = things, pictures = pictures, ground = GroundPainter.new(grid),
    width = grid.width * CELL, height = grid.height * CELL, under = {}, over = {}, stood = {},
  }, MapPainter)
end

-- Is there a whole tree with its upper left corner here?  Marks its cells.
local function takeTree(grid, x, y, taken)
  local cells = { { x, y }, { x + 1, y }, { x, y + 1 }, { x + 1, y + 1 } }
  for _, cell in ipairs(cells) do
    if cell[1] >= grid.width or cell[2] >= grid.height or grid:letter(cell[1], cell[2]) ~= "t"
      or taken[cell[2] * grid.width + cell[1]] then return false end
  end
  for _, cell in ipairs(cells) do taken[cell[2] * grid.width + cell[1]] = true end
  return true
end

-- Everything that stands on a map: a list of { name, x, y }, x and y as in a
-- place's `things`.
function MapPainter.scenery(grid)
  local out, taken = {}, {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local letter = grid:letter(x, y)
      if letter == "t" and not taken[y * grid.width + x] then
        assert(takeTree(grid, x, y, taken), ("%s: half a tree at %d,%d"):format(grid.place.id, x, y))
        out[#out + 1] = { "tree", x, y + 1 }
      elseif PLANTS[letter] then out[#out + 1] = { PLANTS[letter], x, y } end
    end
  end
  for _, thing in ipairs(grid.place.things or {}) do out[#out + 1] = thing end
  for order, thing in ipairs(out) do thing.order = order end
  table.sort(out, function(a, b)
    if a[3] ~= b[3] then return a[3] < b[3] end
    return a.order < b.order
  end)
  return out
end

-- A picture standing on the lowest of its cells.  What is over them goes over
-- the people; what is in front hides what was over them there.
function MapPainter:stand(picture, thing, x, y)
  local left = x * CELL - (thing.side or math.floor((picture.width - thing.cells[1] * CELL) / 2))
  local top = (y + 1) * CELL + (thing.drop or 0) - picture.height
  local head = (y + 1 - thing.cells[2]) * CELL
  for at, color in pairs(picture.pixels) do
    local column, line = left + at % picture.width, top + math.floor(at / picture.width)
    if column >= 0 and line >= 0 and column < self.width and line < self.height then
      local spot = line * self.width + column
      if Picture.isShade(color) then self.under[spot], self.stood[spot] = Picture.shaded(self.under[spot]), true
      elseif line < head then self.over[spot] = color
      else self.under[spot], self.over[spot], self.stood[spot] = color, nil, true end
    end
  end
end

function MapPainter:paintGround()
  local under, width = self.under, self.width
  for at = 0, width * self.height - 1 do under[at] = 0 end
  for cy = 0, self.grid.height - 1 do
    for cx = 0, self.grid.width - 1 do
      local paint = self.ground:cell(cx, cy)
      for y = cy * CELL, cy * CELL + CELL - 1 do
        for x = cx * CELL, cx * CELL + CELL - 1 do under[y * width + x] = Picture.color(paint(x, y, 0)) end
      end
    end
  end
end

function MapPainter:paint()
  self:paintGround()
  for _, thing in ipairs(MapPainter.scenery(self.grid)) do
    self:stand(self.pictures(thing[1]), self.things[thing[1]], thing[2], thing[3])
  end
  return self
end

return MapPainter
