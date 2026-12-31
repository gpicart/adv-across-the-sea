-- The LEAGUE of a region that is read from no game: losing in it begins it
-- again from the first room, and who wins it goes into the Hall of Fame, the
-- same one as Emerald's, with a flag of the region's own.
local RegionLeague = require((...):gsub("[^.]+$", "") .. "RegionLeague")

local bit = require("bit")

local OwnLeague = {}
OwnLeague.__index = OwnLeague

OwnLeague.NAMES = { "enterHall" }

local ROOMS = { "WILL", "KOGA", "BRUNO", "KAREN", "LANCE" }
local WITNESSES = { "OAK_OFF_LEAGUE", "MARY_OFF_LEAGUE" }
local WON, ROOM, RED = "CHAMPION", "LEAGUE_ROOM", "RED_GONE"
local HOME_AT_CONTINUE = 0x01 -- pokeemerald/include/save_location.h:5
local RIBBON = 0x83B -- what Natives.enterHallOfFameState calls that flag

-- `home`: { map, x, y }, where who won wakes up; `here()`: whether the player
-- is in the region.
function OwnLeague.new(region, engine, home, here)
  return setmetatable({ region = region, engine = engine, home = home, here = here }, OwnLeague)
end

function OwnLeague:flag(name) return self.region.flags + assert(self.region.story.flags[name], name) end

function OwnLeague:isWon()
  local engine = self.engine
  return engine.Space.store ~= nil and engine.Flags.getFlag(engine.Space.store, nil, self:flag(WON)) == true
end

-- Everybody waits in their room once more.
function OwnLeague:clear()
  local flags, store = self.engine.Flags, self.engine.Space.store
  if not store then return end
  for _, name in ipairs(ROOMS) do
    flags.setFlag(store, nil, self:flag(name .. "_BEATEN"), false)
    flags.setFlag(store, nil, self:flag(name .. "_WAITS"), true)
  end
  for _, name in ipairs(WITNESSES) do flags.setFlag(store, nil, self:flag(name), true) end
  flags.setVar(store, nil, self.region.vars + self.region.story.vars[ROOM], 0)
end

-- What the engine writes down for a CHAMPION, with the way back home.  RED is
-- at the top of MT. SILVER again (src/PlaceSilverCave.lua).
function OwnLeague:record(session)
  local engine = self.engine
  local ribbon = engine.Constants.of(engine.GameVersion.get()).flags.byName.FLAG_SYS_RIBBON_GET
  self:clear()
  engine.Flags.setFlag(engine.Space.store, nil, self:flag(WON), true)
  engine.Flags.setFlag(engine.Space.store, nil, self:flag(RED), false)
  engine.Natives.enterHallOfFameState(session, function(id)
    if id == RIBBON then engine.Flags.setFlag(engine.Space.store, nil, ribbon, true) end
  end)
  session.continueGameWarp = { map = self.home.map, x = self.home.x, y = self.home.y }
end

-- Emerald goes to its title after the Hall of Fame, and the next CONTINUE is
-- what takes the player home.  Here the game goes on, in NEW BARK TOWN: the
-- mark must not stay, or the first CONTINUE would go back there from wherever
-- the player is by then.  Who turns it off at the Hall has it in the save.
function OwnLeague.goesOn(session)
  local flags = tonumber(session.specialSaveWarpFlags) or 0
  session.specialSaveWarpFlags = bit.band(flags, bit.bnot(HOME_AT_CONTINUE))
end

-- The Hall of Fame ends in the dark: the room is not seen again before the
-- next map.
function OwnLeague:stayDark()
  local fade = self.engine.Fade
  fade.begin(fade.MODE.TO_BLACK, 1)
  fade.tick(1) -- a whole second, more than it lasts
end

-- The script goes on when the Hall of Fame closes: whoever calls this awaits
-- it, or the next map would come, with its song, under the record.
function OwnLeague:enter(ctx)
  local engine, over = self.engine, false
  local session = engine.Runtime.getSession()
  self:record(session)
  engine.Natives.awaitState(ctx, function() return over end)
  engine.HallOfFame.start({ session = session, warp = false, onDone = function()
    OwnLeague.goesOn(session)
    self:stayDark()
    over = true
  end })
  return false
end

function OwnLeague:handlers()
  return { enterHall = function(ctx) return self:enter(ctx) end }
end

function OwnLeague:install(events)
  local engine = self.engine
  RegionLeague.wrapHall(engine.Flags, self:flag(WON), function() return engine.HallOfFame.isOpen() and self.here() end)
  RegionLeague.wrapPc(engine.PlayerPc, engine.RomText, function() return self:isWon() end)
  events:on("world.blacked_out", function() self:clear() end)
end

return OwnLeague
