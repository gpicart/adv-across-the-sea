-- The song that goes on from room to room while a place is busy (`busySong`,
-- src/OwnStory.lua): TEAM ROCKET's on each floor of the RADIO TOWER.  On the
-- way out of a room the engine fades its song unless the next one has the
-- same, and it only looks at the place's own.
local BusySongs = {}
BusySongs.__index = BusySongs

-- `places`: the region's; `number(busy)`: that of its song; `isSet(name)`:
-- one of the region's flags.
function BusySongs.new(places, number, isSet)
  local self = setmetatable({ busy = {}, number = number, isSet = isSet }, BusySongs)
  for _, place in ipairs(places) do self.busy[place.id] = place.busySong end
  return self
end

-- `own`: a region with its story and its progress (src/PhoneProgress.lua).
function BusySongs.ofRegion(engine, own)
  return BusySongs.new(own.region.places, function(busy) return own.story:busyNumber(busy) end, function(name)
    return engine.Flags.getFlag(engine.Space.getStore(), nil, own.progress.flag(name)) == true
  end)
end

-- What is heard now in a place instead of its own, or nil.
function BusySongs:of(mapId)
  local busy = self.busy[mapId]
  if not busy or self.isSet(busy.unless) then return nil end
  for _, flag in ipairs(busy.since or {}) do
    if not self.isSet(flag) then return nil end
  end
  return self.number(busy)
end

-- After src/RadioWaves.lua: a busy place is heard over the player's RADIO.
function BusySongs:install(policy)
  local own = policy.warpDestinationMusic
  function policy.warpDestinationMusic(ctx, there)
    return there and self:of(there.id) or own(ctx, there)
  end
end

return BusySongs
