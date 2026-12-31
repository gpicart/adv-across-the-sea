-- The poster of the LEAGUEs and the JUKEBOX of the player's homes: what is
-- known of each win, where the poster hangs, and which song a room has.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local HomeClerks, HomeThings = Kit.module("HomeClerks"), Kit.module("HomeThings")
local HoennBases, Homes = Kit.module("HoennBases"), Kit.module("Homes")
local HomeJukebox, JukeboxPage = Kit.module("HomeJukebox"), Kit.module("JukeboxPage")
local ClerkPlacing, ThingArt = Kit.module("ClerkPlacing"), Kit.module("ThingArt")
local WinLog, WinsPage = Kit.module("WinLog"), Kit.module("WinsPage")
local HOUSE, TREE = Homes.places[1].id, "EM_SECRET_BASE_TREE1"
local none = function() end

local function newSave()
  local kept = {}
  return { kept = kept, get = function(_, name) return kept[name] end,
    set = function(_, name, value) kept[name] = value end }
end

-- A win is written as the Hall of Fame opens.
local save, region = newSave(), "kanto"
local shown = 0
local hall = { start = function() shown = shown + 1 return "shown" end }
local log = WinLog.new({ HallOfFame = hall }, function() return region end, save)
log:install()
local function playing(wins, teams)
  local session = { gameStats = { [10] = wins }, hallOfFameTeams = {}, playTimeHours = 61, playTimeMinutes = 4 }
  for at = 1, teams do session.hallOfFameTeams[at] = { { species = at } } end
  return session
end
t.check(not log.hasWon(playing(0, 0)) and #log:list(playing(0, 0)) == 0, "no win yet")
t.equal(hall.start({ session = playing(0, 0) }), "shown", "the Hall goes on")
hall.start({ session = playing(1, 1), dontSave = true })
t.equal(#save.kept.wins, 1, "one that is only looked at is no win")
region = "hoenn"
hall.start({ session = playing(1, 1) })
local list = log:list(playing(2, 2))
t.equal(#list .. " " .. list[1].number .. list[1].region .. " " .. list[2].number .. list[2].region, "2 2hoenn 1kanto",
  "the last one first, each in its region")
t.equal(list[1].time .. " " .. tostring(list[1].day ~= nil) .. " " .. list[1].team[1].species, "61:04 true 2",
  "with its time, its day and its team")

-- The game keeps fifty teams, and so do we.
for number = 2, 59 do hall.start({ session = playing(number, math.min(number, 50)) }) end
list = log:list(playing(60, 50))
t.equal(#save.kept.wins .. " " .. list[1].number .. " " .. list[50].number .. list[50].region, "50 60 11hoenn",
  "the last fifty")

-- Those from before this was written.
save.kept.wins, save.kept.leagues = nil, { kanto = "24:10" }
list = log:list(playing(2, 2))
t.equal(list[2].region .. list[2].time .. " " .. list[1].region .. tostring(list[1].time), "kanto24:10 kantonil",
  "one region alone was won: it was there")
save.kept.leagues.hoenn = "50:00"
t.equal(log:list(playing(2, 2))[1].region, nil, "two: nobody knows which")

-- The poster's page.
local photo
local page = setmetatable({ engine = { HallOfFamePc = { show = function(opts) photo = opts end } }, log = log,
  arrows = { tick = none, asked = none } }, WinsPage)
local host = { sound = none }
page:open(setmetatable(playing(2, 2), { __index = { dex = "dex" } }), host)
page.cursor = 2
page:hear({ wasPressed = function(_, button) return button == "a" end }, 1)
t.equal(#photo.session.hallOfFameTeams .. " " .. photo.session.gameStats[10] .. photo.session.dex, "1 1dex",
  "the game's picture of that team alone")
photo.onDone()
t.check(host.isStill, "the button that closes it does no more")
page:open(playing(0, 0), host)
photo = nil
page:look()
t.check(not photo, "nothing to see with no win")

-- In every home, with numbers of their own.
for _, home in ipairs({ HOUSE, HomeClerks.BASES }) do
  local names = {}
  for _, row in ipairs(HomeClerks.listOf(home)) do names[#names + 1] = row.id end
  t.check(table.concat(names, " "):find("poster jukebox$"), home .. " has both")
  t.check(Homes.story.flags[home .. "_POSTER"] and Homes.story.flags[home .. "_JUKEBOX"], home .. " hides them")
end
for _, thing in ipairs({ HomeThings.DOOR, HomeThings.POSTER, HomeThings.JUKEBOX }) do
  t.check(#thing.title <= 12 and #thing.name <= 10, thing.name .. " fits")
end

-- Where the poster hangs, and what cannot be put over it.
local at = { poster = { 4, 0 } }
local clerks = { spot = function(_, id) return unpack(at[id] or {}) end }
local decor = { canPlace = function() return true end, isBeh = function(is, name) return is == name end,
  info = none, record = none, markForRemoval = none, clearNonSprites = none, putAwayIteration = none,
  hasInUse = none, dims = function(id) return id == "wide" and 2 or 1, id == "tall" and 2 or 1 end }
local placing = ClerkPlacing.new({ Decorations = decor, DecorBox = { info = none }, DecorScreen = { update = none },
  SecretBase = { setDecoration = none }, RomText = { plain = function(name) return name end },
  Collision = { isWalkable = function(_, y) return y > 0 end } }, clerks, HomeClerks.listOf(HOUSE),
  function() return 99 end)
placing:install()
local someone = {}
local grid = { behavior = function(_, y) return y == 0 and "SECRET_BASE_NORTH_WALL" or "NORMAL" end,
  metatile = function(x) return x == 7 and 2 or 1 end, original = function() return 1 end,
  objectAt = function(x, y) return someone[x .. "," .. y] end }
local function fits(id, x, y) return decor.canPlace(grid, { x = x, y = y, initialX = 9, initialY = 9 }, id) end
local poster, jukebox = placing:number("poster"), placing:number("jukebox")
t.check(fits(poster, 2, 0) and not fits(poster, 2, 1), "the poster on the wall")
t.check(fits(jukebox, 2, 1) and not fits(jukebox, 2, 0), "the JUKEBOX on the floor")
t.check(not fits(poster, 7, 0), "not over another poster")
someone["3,0"], someone["5,1"] = 8, 8
t.check(not fits(poster, 3, 0) and not fits(poster, 5, 0), "nor over a door, nor behind somebody")
t.check(not fits("small", 4, 0) and not fits("wide", 3, 0) and not fits("tall", 4, 1), "nothing over it")
t.check(fits("small", 5, 0) and fits("wide", 5, 0) and fits("small", 4, 1), "at its sides and below")

-- The songs: all of them are the engine's, each one once.
local heard, whose, radioOff = {}, 0, 0
local places = { [HOUSE] = HOUSE, [HomeClerks.BASES] = TREE } -- where a JUKEBOX is
local engine = { Map = { current = HOUSE }, Rse = { var = function() return whose end },
  Runtime = { getSession = none } }
local songs = emerald.songs.byName
local policy = { currLocationDefaultMusic = function() return songs.MUS_SURF end,
  warpDestinationMusic = function() return songs.MUS_SURF end }
engine.Audio = { currentMapMusic = function() return heard[#heard] end,
  fadeOutAndPlay = function(id) heard[#heard + 1] = id end,
  specialMapSong = function() return policy.currLocationDefaultMusic({ location = { id = engine.Map.current } }) end }
save = newSave()
local bases = HoennBases.new(engine)
local own = { save = save, bases = bases, songs = songs, hasJohto = true,
  clerks = { placeIn = function(_, home, _, map) return places[home] == map end } }
local box = HomeJukebox.new(engine, own)
box.radio = { hush = function() radioOff = radioOff + 1 end }
box:install(policy)
for _, one in ipairs(box.lists) do
  local seen = {}
  for _, song in ipairs(one.songs) do
    t.check(song.id and not seen[song.id], one.region .. " has " .. song.name .. " once")
    seen[song.id] = true
  end
  t.check(#one.songs > 14, one.region .. " has songs to choose from")
end
own.hasJohto = false
t.equal(#HomeJukebox.new(engine, own).lists, 2, "none of Johto while it is closed")

local function coming(map) return policy.warpDestinationMusic({}, { id = map }) end
t.equal(box:place(), 1, "it opens in the region of the home")
t.equal(coming(HOUSE), songs.MUS_SURF, "the room's own, until one is picked")
box:pick("hoenn", "MUS_DEWFORD")
t.equal(heard[#heard] .. " " .. radioOff, songs.MUS_DEWFORD .. " 1", "heard at once, over the RADIO")
t.check(box:isHeard() and coming(HOUSE) == songs.MUS_DEWFORD, "and on coming in")
t.equal(coming("FR_CELADON_CITY"), songs.MUS_SURF, "nowhere else")
t.equal(coming(TREE), songs.MUS_SURF, "each home has its own")
places[HOUSE] = nil
t.equal(coming(HOUSE), songs.MUS_SURF, "not while the JUKEBOX is away")
places[HOUSE] = HOUSE
engine.Map.current = TREE
box:pick("kanto", "MUS_RG_PALLET")
t.equal(coming(TREE), songs.MUS_RG_PALLET, "in the player's base")
t.equal(coming("EM_SECRET_BASE_RED_CAVE1"), songs.MUS_SURF, "not in another cave")
whose = 3
t.equal(coming(TREE), songs.MUS_SURF, "nor in somebody else's")
whose, engine.Map.current = 0, HOUSE
save.kept.jukebox[HOUSE] = { region = "johto", song = "NewBarkTown" }
t.equal(coming(HOUSE), songs.MUS_SURF, "a song that this game does not have")
box:pick("hoenn", "MUS_DEWFORD")

-- Its page.
local screenless = setmetatable({ engine = engine, jukebox = box, arrows = { tick = none, asked = none } }, JukeboxPage)
screenless:open(nil, host)
t.equal(screenless.list .. " " .. box.lists[3].songs[screenless.cursor].name, "3 DEWFORD TOWN", "on the one that plays")
screenless:choose()
t.check(not screenless.on and not save.kept.jukebox[HOUSE] and heard[#heard] == songs.MUS_SURF, "A puts it out")
screenless:turn(1)
t.equal(screenless.list .. " " .. screenless.cursor, "1 1", "round to KANTO")
screenless:choose()
t.equal(heard[#heard], songs.MUS_RG_PALLET, "A plays")
t.equal(screenless:view().song.name, "PALLET TOWN", "and it is told")

-- What they look like.
local poster16, off = ThingArt.poster(), ThingArt.jukebox(0)
t.equal(poster16.width .. "x" .. poster16.height .. " " .. off.width, "16x16 20",
  "the poster a cell, the JUKEBOX a little more")
for frame = 1, ThingArt.FRAMES - 1 do t.equal(ThingArt.jukebox(frame).height, off.height, "frame " .. frame) end

t.finish()
