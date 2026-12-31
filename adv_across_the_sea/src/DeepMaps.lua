-- The rooms without a ground (src/HoleFloor.lua), on the screen: what is deep
-- down there is drawn before the map, and the map lets it be seen.
local folder = (...):gsub("[^.]+$", "")
local DeepFall = require(folder .. "DeepFall")
local DeepView = require(folder .. "DeepView")

local DeepMaps = {}

local opened = setmetatable({}, { __mode = "k" })

-- Makes see-through the pixels of the map's blocks that have nothing.
local function open(tiles)
  if not tiles or not tiles.imageData or opened[tiles] then return end
  opened[tiles] = true
  tiles.imageData:mapPixel(function(_, _, r, g, b, a)
    if r == 0 and g == 0 and b > 0 and b < 0.05 then return 0, 0, 0, 0 end
    return r, g, b, a
  end)
  tiles.image:replacePixels(tiles.imageData)
end

-- Runs `drawMap`, with the black the engine puts behind a map changed for
-- what `behind` draws.
local function overDeep(behind, drawMap)
  local fill = love.graphics.rectangle
  love.graphics.rectangle = function()
    love.graphics.rectangle = fill
    behind()
  end
  local isDone, problem = pcall(drawMap)
  love.graphics.rectangle = fill
  if not isDone then error(problem, 0) end
end

-- Runs `draw(view)` and leaves LOVE as it was.
local function alone(draw, view)
  love.graphics.push("all")
  draw(view)
  love.graphics.pop()
end

local function look(engine, scene, game, w, h)
  local player, field = engine.Player, engine.FieldView
  return DeepView.new({ game = game, floor = scene.floor, fall = scene.fall, player = player, w = w, h = h,
    x = math.floor(player.px + 8 - w / 2) + (field.cameraPanX or 0) + w / 2,
    y = math.floor(player.py + 8 - h / 2) + (field.cameraPanY or 0) + h / 2 })
end

-- `engine`: FieldView, Map, OwSprites, Player, Task and Tiles; `tag` goes
-- before a map in the name of its blocks.  `rooms`: MAP, FLOOR, draw(view),
-- and over(view) for what is drawn on the map.
function DeepMaps.install(engine, tag, rooms)
  local field, scenes = engine.FieldView.draw, {}
  for _, room in ipairs(rooms) do
    scenes[room.MAP] = { room = room, floor = room.FLOOR, fall = DeepFall.new(engine, room.MAP, room.FLOOR) }
  end
  function engine.FieldView.draw(game, w, h, opts)
    local isGround = not (opts and (opts.prepareOnly or opts.actorsOnly))
    local scene = isGround and w and scenes[engine.Map.current]
    if not scene then return field(game, w, h, opts) end
    open(engine.Tiles.get(tag .. engine.Map.current))
    scene.fall:look()
    local view = look(engine, scene, game, w, h)
    overDeep(function() alone(scene.room.draw, view) end, function() field(game, w, h, opts) end)
    if scene.room.over then alone(scene.room.over, view) end
  end
end

return DeepMaps
