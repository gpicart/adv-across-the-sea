-- The trip on the MAGNET TRAIN, from the dark to the dark: it comes in,
-- crosses the sea and goes away, with the player at a window
-- (src/TrainPicture.lua); then the other station.  A or B make it shorter.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")
local TrainPicture = require(folder .. "TrainPicture")
local TrainStation = require(folder .. "TrainStation")

local TrainRide = {}
TrainRide.__index = TrainRide

TrainRide.NAMES = { "rideTrain" }

local LAYER = "across_the_sea_train"
local COMES, GOES, LONG = 90, 390, 450 -- frames: it is in its place, it goes ahead, and the ride is over
local AWAY = 260 -- how far out of the screen it is
local SHORTEST = 30 -- frames before a button is listened to
local DUSK, DAWN = 19, 6

-- `ways`: the station each way leads to; `hour()`: what time it is.
function TrainRide.new(engine, ways, hour)
  return setmetatable({ engine = engine, ways = ways, hour = hour }, TrainRide)
end

-- How far the train is from its place at a frame, forwards.
function TrainRide.ahead(frame)
  if frame < COMES then return -AWAY * (1 - frame / COMES) ^ 2 end
  if frame > GOES then return AWAY * ((frame - GOES) / (LONG - GOES)) ^ 2 end
  return 0
end

local function rider(engine)
  local number = engine.OwSprites.playerGraphicsId(engine.Runtime._game, nil)
  return function(x, y) engine.OwSprites.draw(number, x, y, 0, 0, "down", 0, false) end
end

-- `done()` when it is dark again.
function TrainRide:open(east, done)
  local engine, frame, leaving = self.engine, 0, false
  local hour = self.hour()
  local picture = TrainPicture.new(rider(engine), hour >= DUSK or hour < DAWN)
  local stepper, host = engine.Kit.stepper(), {}
  local function leave()
    leaving = true
    engine.Fade.begin(engine.Fade.MODE.TO_BLACK, 1)
  end
  local function step(keys)
    frame = frame + 1
    local asked = frame > SHORTEST and (keys.new.a or keys.new.b or keys.new.start)
    if not leaving and (asked or frame >= LONG) then leave() end
    return leaving and not engine.Fade.isActive()
  end
  function host.handleInput(input) stepper:collect(input) end
  function host.update(dt)
    if not stepper:run(dt, step) then return end
    engine.Stack.pop(LAYER)
    done()
  end
  function host.draw()
    local at = math.min(1, frame / LONG)
    picture:draw(east and at or 1 - at, TrainRide.ahead(frame), east, frame)
  end
  engine.Fade.begin(engine.Fade.MODE.FROM_BLACK)
  engine.Kit.playSe("SE_ELEVATOR")
  engine.Stack.push(LAYER, host, { hideBelow = true, fullscreen = true })
end

-- To the platform of a station: its map ends the script that called.
function TrainRide:arrive(map)
  local engine, at = self.engine, TrainStation.PLATFORM
  engine.Kit.playSe("SE_DING_DONG")
  engine.Warp.scripted(engine.Runtime._mod, engine.Runtime._game, "seagallop", map, at.x, at.y, at.facing,
    function() engine.Player.facing = at.facing end)
end

function TrainRide:handlers()
  local engine = self.engine
  return { rideTrain = function(ctx)
    local way = self.ways[engine.Flags.getVar(engine.Space.store, ctx, OwnScripts.ARGUMENT)]
    engine.Natives.awaitState(ctx, function() return false end)
    self:open(way.east, function() self:arrive(way.map) end)
    return false
  end }
end

return TrainRide
