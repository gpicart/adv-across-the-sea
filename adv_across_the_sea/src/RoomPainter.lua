-- Paints a room of ours (src/RoomBlocks.lua) in two layers, as the engine
-- draws them: under and over the people.  Walls, floor and furniture are
-- Kanto's (src/Furniture.lua).
local folder = (...):gsub("[^.]+$", "")
local Furniture = require(folder .. "Furniture")
local HomeLight = require(folder .. "HomeLight")
local Picture = require(folder .. "Picture")
local PlanWalls = require(folder .. "PlanWalls")
local ThinWalls = require(folder .. "ThinWalls")

local RoomPainter = {}
RoomPainter.__index = RoomPainter

local CELL, SIZE = 16, 256
local BLACK = 0
local STILL = { under = {}, over = {} } -- where nothing sways
local WALL = 3 -- rows of cells, the last one walked

-- What becomes of the walls and the floor of a room that has a `tint`: how
-- much is left of each of their three tones, and what is added, of 31; `keep`: what is black stays so.
local TINTS = {
  tin = { 1, 0.85, 0.74, add = { 2, 1, 0 }, keep = true },
  night = { 0.42, 0.36, 0.62, add = { 1, 1, 4 } },
}

function RoomPainter.new(blocks, tiles)
  local room = blocks.place.room
  local self = setmetatable({ room = room, tiles = tiles, width = blocks.grid.width * CELL,
    height = blocks.grid.height * CELL, part = blocks.part, under = {}, over = {} }, RoomPainter)
  if room.open then
    self.around = room.open -- its one piece draws all of the room
  elseif room.plan then
    self:planned(assert(Furniture.plans[room.walls], room.walls))
  else
    self:walls(assert(Furniture.walls[room.walls], room.walls))
  end
  self:furnish(blocks.place.things, true)
  if room.tint then self:tint(assert(TINTS[room.tint], room.tint)) end
  self:furnish(blocks.place.things, false)
  if self.part then self:light(blocks.place.things) end
  if blocks.place.gates then self:shut(blocks.place.gates) end
  return self
end

-- That of the hour, in the player's houses; the lamp is that of the desk.
function RoomPainter:light(things)
  local lamp
  for _, row in ipairs(things) do
    local box = Furniture.pieces[row[1]].lamp
    if box then lamp = { x = row[2] * CELL + box.x, y = row[3] * CELL + box.y, w = box.w, h = box.h } end
  end
  self.lit = HomeLight.new(self.part, self.lights, lamp)
  if self.lit then self.lit:fall(self.under, self.over, self.width) end
end

local function copy(layer)
  local out = {}
  for at, color in pairs(layer) do out[at] = color end
  return out
end

-- The room once more, with everything that can close its ways.
function RoomPainter:shut(gates)
  local open = { self.under, self.over }
  self.under, self.over = copy(self.under), copy(self.over)
  for _, row in ipairs(gates) do self:piece(Furniture.pieces[row[2]], row[3], row[4]) end
  self.shutUnder, self.shutOver = self.under, self.over
  self.under, self.over = open[1], open[2]
end

-- `worn`: those that are of the room's own tint, or the rest.
function RoomPainter:furnish(things, worn)
  for _, row in ipairs(things) do
    local piece = Furniture.pieces[row[1]]
    if (piece.worn or false) == worn then self:piece(piece, row[2], row[3]) end
  end
end

-- Puts the pixels of a layer with their corner at (left, top); `wide` is that
-- of the layer, if it is not a block's.
function RoomPainter:put(into, layer, left, top, wide)
  wide = wide or CELL
  for at, color in pairs(layer) do
    local x, y = left + at % wide, top + math.floor(at / wide)
    if x >= 0 and x < self.width and y >= 0 and y < self.height then into[y * self.width + x] = color end
  end
end

function RoomPainter:walls(style)
  if style.draw then
    local picture = style.draw(self.room, self.part)
    self.lights = picture.lights
    return self:put(self.under, picture.pixels, 0, 0, self.width)
  end
  local sheet = self.tiles:sheet(style.pair or Furniture.PAIR)
  for y = 0, self.room.height - 1 do
    for x = 0, self.room.width - 1 do
      local block = style.rows[y + 1] or x == 0 and style.shade or style.floor
      self:put(self.under, sheet:layer(block, "bottom"), x * CELL, y * CELL)
      self:put(self.under, sheet:layer(block, "middle"), x * CELL, y * CELL)
      if y < WALL then self:put(self.over, sheet:layer(block, "top"), x * CELL, y * CELL) end
    end
  end
end

function RoomPainter:planned(style)
  local plan = self.room.plan
  if style.draw then
    self:put(self.under, style.draw(self.room).pixels, 0, 0, self.width)
    if style.over then self:put(self.over, style.over(self.room).pixels, 0, 0, self.width) end
    return
  end
  local sheet, walls = self.tiles:sheet(style.pair), PlanWalls.new(plan, style)
  for y = 0, #plan - 1 do
    for x = 0, #plan[1] - 1 do
      local block = walls:block(x, y)
      if block then
        self:put(self.under, sheet:layer(block, "bottom"), x * CELL, y * CELL)
        self:put(self.under, sheet:layer(block, "middle"), x * CELL, y * CELL)
        self:put(self.over, sheet:layer(block, "top"), x * CELL, y * CELL)
      end
    end
  end
  self:put(self.under, ThinWalls.tops(plan).pixels, 0, 0, self.width)
  local function isInner(x, y) return PlanWalls.inner(plan, x, y) ~= nil end
  self:put(self.over, ThinWalls.behind(plan, isInner).pixels, 0, 0, self.width)
end

local function tinted(color, tint)
  if tint.keep and color == BLACK then return color end
  local tones = { color % 32, math.floor(color / 32) % 32, math.floor(color / 1024) % 32 }
  local out, step = 0, 1
  for i, tone in ipairs(tones) do
    out = out + math.min(31, math.floor(tone * tint[i] + tint.add[i])) * step
    step = step * 32
  end
  return out
end

function RoomPainter:tint(tint)
  for _, layer in ipairs({ self.under, self.over }) do
    for at, color in pairs(layer) do layer[at] = tinted(color, tint) end
  end
end

local function within(layer, cut, left, top)
  local out = {}
  for at, color in pairs(layer) do
    local x, y = left + at % CELL - cut[1], top + math.floor(at / CELL) - cut[2]
    if x >= 0 and y >= 0 and x < cut[3] and y < cut[4] then out[at] = color end
  end
  return out
end

-- Without the floor it was drawn on: from its edges inwards, up to where its
-- own colours begin.
local function bare(layer, floor, high)
  local todo = {}
  for x = 0, CELL - 1 do todo[#todo + 1] = { x, 0 } end
  for y = 0, high - 1 do
    todo[#todo + 1], todo[#todo + 2] = { 0, y }, { CELL - 1, y }
  end
  local seen = {}
  while #todo > 0 do
    local x, y = unpack(table.remove(todo))
    local at = y * CELL + x
    if x >= 0 and y >= 0 and x < CELL and y < high and not seen[at] and (not layer[at] or floor[layer[at]]) then
      seen[at], layer[at] = true, nil
      for _, step in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        todo[#todo + 1] = { x + step[1], y + step[2] }
      end
    end
  end
  return layer
end

-- A piece one cell wide that has some floor in it: its foot is under the
-- people and the rest over them.
function RoomPainter:barePiece(piece, sheet, left, top)
  local whole, floor = {}, { [piece.rim or false] = true }
  for _, block in ipairs(piece.bare) do
    for _, color in pairs(sheet:layer(block, "bottom")) do floor[color] = true end
    for _, color in pairs(sheet:layer(block, "middle")) do floor[color] = true end
  end
  for line, row in ipairs(piece.rows) do
    for _, name in ipairs({ "middle", "top" }) do
      for at, color in pairs(sheet:layer(row[1], name)) do whole[(line - 1) * SIZE + at] = color end
    end
  end
  whole = bare(whole, floor, #piece.rows * CELL)
  local foot, rest = {}, {}
  for at, color in pairs(whole) do
    if at >= (#piece.rows - 1) * SIZE then foot[at] = color else rest[at] = color end
  end
  self:put(self.under, foot, left, top)
  self:put(self.over, rest, left, top)
end

-- A colour a tone darker.
local function shaded(color)
  local out = 0
  for _, tone in ipairs({ 1, 32, 1024 }) do
    out = out + math.floor(math.floor(color / tone) % 32 * 0.86) * tone
  end
  return out
end

-- The lines of floor below a piece, a tone darker.
function RoomPainter:darken(left, top, wide, high)
  for y = top, top + high - 1 do
    for x = left, left + wide - 1 do
      local at = y * self.width + x
      self.under[at] = shaded(self.under[at] or 0)
    end
  end
end

-- One that sways, of which nothing stays still: it is kept apart, by picture,
-- layer and pixel of the room, with the cells it is ever seen in.  Its foot is
-- under the people, and so is all of a `flat` one.
function RoomPainter:sway(piece, left, top)
  local foot = (piece.high - 1) * CELL
  self.poses, self.swept = self.poses or {}, self.swept or { under = {}, over = {} }
  for frame = 0, piece.frames - 1 do
    local picture, pose = piece.draw(frame), self.poses[frame] or { under = {}, over = {} }
    self.poses[frame] = pose
    for at, color in pairs(picture.pixels) do
      local x, y = left + at % picture.width, top + math.floor(at / picture.width)
      local layer = not piece.flat and y - top < foot and "over" or "under"
      if y >= 0 then
        pose[layer][y * self.width + x] = color
        self.swept[layer][math.floor(y / CELL) * self.width / CELL + math.floor(x / CELL)] = true
      end
    end
  end
end

-- How many pictures the room has of what sways in it, and whether that is
-- seen in a layer of a block, "under" or "over".
function RoomPainter:frames() return self.poses and #self.poses + 1 or 0 end

function RoomPainter:sways(block, layer)
  local cell = not block.shut and block.cell -- what shuts a way stands still, and hides what sways
  return cell and self.swept and self.swept[layer][cell.y * self.width / CELL + cell.x] or false
end

-- Whether nobody walks where a pixel of a piece is.
local function isSolid(piece, x, y)
  local letters = piece.solid and piece.solid[math.floor(y / CELL) + 1] or ""
  local letter = letters:sub(math.floor(x / CELL) + 1, math.floor(x / CELL) + 1)
  return letter == "#" or letter == "c" or letter == "p"
end

-- A piece of ours.
function RoomPainter:drawn(piece, left, top)
  if piece.frames then return self:sway(piece, left, top) end
  local picture = piece.draw()
  local foot, shadow = (piece.high - 1) * CELL, Picture.color(Picture.SHADOW)
  for at, color in pairs(picture.pixels) do
    local x, y = at % picture.width, math.floor(at / picture.width)
    local isUnder = y >= foot or piece.flat or isSolid(piece, x, y)
    local into, to = isUnder and self.under or self.over, (top + y) * self.width + left + x
    if color ~= shadow then
      into[to] = color
    elseif self.under[to] and left + x < self.width then
      self.under[to] = shaded(self.under[to])
    end
  end
end

-- Some of its colours changed for others.
local function dyed(layer, dyes)
  local out = {}
  for at, color in pairs(layer) do out[at] = dyes[color] or color end
  return out
end

function RoomPainter:piece(piece, x, y)
  if piece.draw then return self:drawn(piece, x * CELL, y * CELL) end
  local sheet = self.tiles:sheet(piece.pair or Furniture.PAIR)
  local left, top, cut = x * CELL, y * CELL - (piece.lift or 0), piece.cut
  if piece.bare then return self:barePiece(piece, sheet, left, top) end
  if piece.shade then self:darken(left, top + cut[2] + cut[4], cut[3], piece.shade) end
  for line, row in ipairs(piece.rows) do
    for column, block in ipairs(row) do
      local across, down = (column - 1) * CELL, (line - 1) * CELL
      local function layer(name)
        local out = sheet:layer(block, name)
        if piece.dyes then out = dyed(out, piece.dyes) end
        return cut and within(out, cut, across, down) or out
      end
      if cut or piece.whole then self:put(self.under, layer("bottom"), left + across, top + down) end
      self:put(self.under, layer("middle"), left + across, top + down)
      self:put(self.over, layer("top"), left + across, top + down)
    end
  end
end

-- The two layers of a block, as src/BlockPainter.lua gives them; `frame`: in
-- which picture of what sways, from 0.
function RoomPainter:paint(block, frame)
  local under, over = {}, {}
  local pose = not block.shut and self.poses and self.poses[frame or 0] or STILL
  local below, above = block.shut and self.shutUnder or self.under, block.shut and self.shutOver or self.over
  if not block.cell then
    for at = 0, SIZE - 1 do under[at] = self.around or BLACK end
    return under, over
  end
  for at = 0, SIZE - 1 do
    local from = (block.cell.y * CELL + math.floor(at / CELL)) * self.width + block.cell.x * CELL + at % CELL
    under[at], over[at] = pose.under[from] or below[from] or BLACK, pose.over[from] or above[from]
  end
  return under, over
end

return RoomPainter
