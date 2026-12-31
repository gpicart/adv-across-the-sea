-- The RADIO's music without the game: the list of a station, its order, when
-- a song ends, on and off, another region, and where the engine asks for it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioMusic, RadioWaves = Kit.module("RadioMusic"), Kit.module("RadioWaves")
local RadioStations, RadioSongs = Kit.module("RadioStations"), Kit.module("RadioSongs")

local here, heard, played, restored, left = "kanto", nil, 0, 0, 0
local songs = { { id = 1, name = "ONE" }, { id = 2, name = "TWO" }, { id = 3, name = "THREE" } }
local chill = { songs = function() return songs end }
local march = { rate = 2, note = "More!", songs = function() return { songs[1] } end }
local lullaby = { rate = 0.5, songs = function() return { songs[2] } end }
local talk, onAir = { round = function() return {} end }, chill
local music
music = RadioMusic.new({ here = function() return here end, random = function(n) return n end,
  length = function(id) return id * 10 end, heard = function() return heard end,
  play = function() played, heard = played + 1, music:song() end,
  restore = function() restored, heard = restored + 1, 99 end,
  onAir = function() return onAir end, left = function() left = left + 1 end })

music:tune(talk, "kanto")
t.equal(music:song(), nil, "a station of talk has no song")
t.equal(restored, 0, "and the map's is left alone")

music:tune(chill, "kanto")
t.equal(music:song(), 1, "a station of music begins")
music:tick(9)
t.equal(music:now().share, 0.9, "how much of it has been heard")
music:tune(chill, "kanto")
t.equal(played, 1, "the same station does not begin again")
heard = 50
music:tick(60)
t.equal(music:song(), 1, "a battle's song stops the count")
heard = 1
music:tick(2)
t.equal(music:song(), 2, "when it ends comes the next")
music:next()
t.equal(music:song(), 3, "or before, when asked")
music:next()
t.check(music:song() ~= 3, "after the last they begin again, never with the same one")

music:switch()
t.equal(music:song(), nil, "off")
t.equal(restored, 1, "the map has its song back")
t.equal(music:now().isOn, false, "the screen knows")
music:tick(100)
music:switch()
t.check(music:song() ~= nil, "and on again")

onAir = march
music:tick(0.1)
t.equal(music:rate(), 2, "at another hour, another program: the march")
music:tick(100)
t.equal(music:song(), 1, "a song that is alone goes on")
t.equal(music:now().isOnly, true, "and says so")
onAir = lullaby
music:switch()
music:tick(0.1)
t.equal(music:rate(), 1, "what is off has no effect")
t.equal(music:song(), nil, "and stays off when the program changes")
music:switch()
t.equal(music:rate(), 0.5, "the lullaby")
here = "hoenn"
t.equal(music:song(), nil, "another region does not hear it")
music:tick(0.1)
t.equal(left, 1, "which is told")
t.equal(music.program, nil, "and it is off")

-- The song under what is said.
here = "kanto"
music:tune(talk, "kanto")
music:accompany(9)
t.equal(heard, 9, "a program of talk has its song")
t.equal(music:rate() .. tostring(music:isCalling("unown")), "1false", "which has no effect")
music:tune(chill, "kanto")
music:accompany(nil)
t.check(heard ~= 9 and heard == music:song(), "a station of music has its own")
music:tune(talk, "kanto")
music:accompany(9)
music:accompany(nil)
t.equal(music:song(), nil, "and when it closes the map has its own back")

local Backgrounds, spoken = Kit.module("RadioBackgrounds"), {}
for _, name in ipairs({ "RadioJohto", "RadioKanto", "RadioHoenn" }) do
  local file = assert(io.open("adv_across_the_sea/src/" .. name .. ".lua"))
  for program in file:read("*a"):gmatch('return { name = "([^"]+)"') do spoken[program] = true end
  file:close()
end
for program in pairs(spoken) do t.check(Backgrounds.OWN[program], "a song under " .. program) end
local gsc = Kit.module("GscSongs").byName
for program, song in pairs(Backgrounds.CRYSTAL) do
  t.check(Backgrounds.OWN[program] and gsc[song], "Crystal's under " .. program)
end
local lent = { [Backgrounds.OWN["TEAM ROCKET"]] = 5 }
t.equal(Backgrounds.of("TEAM ROCKET", lent, { RocketTheme = 6 }), 6, "Crystal's, if it is there")
t.equal(Backgrounds.of("TEAM ROCKET", lent, {}), 5, "or else the game's")
t.equal(Backgrounds.of("TEAM ROCKET", lent), 5, "also without Crystal")

-- What the engine asks.
local NONE, STORM, SURF, BIKE, TOWN, SCENE = 0xFFFF, 443, 365, 403, 70, 71
local names = { MUS_NONE = NONE, MUS_ABNORMAL_WEATHER = STORM, MUS_SURF = SURF, MUS_CYCLING = BIKE }
local default = TOWN
local policy = { currLocationDefaultMusic = function() return default end,
  warpDestinationMusic = function() return default end,
  specialMapMusic = function(ctx) return ctx.savedMusic or ctx.surfing and SURF or default end,
  transitionMapMusic = function() return { song = default, fadeOut = 8 } end }
local changed
local audio = { resolveSong = function(id) return id end, changeMusicTo = function(id) changed = id end,
  playMapSong = function(id) changed = id end, update = function() end }
RadioWaves.install({ AudioPolicy = policy, Audio = audio }, music, names)
local ctx = { flag = function() return false end, currentMusic = TOWN }
t.equal(policy.specialMapMusic(ctx), TOWN, "without the RADIO a map has its song")
audio.changeMusicTo(SURF)
t.equal(changed, SURF, "and the water its own")

here, onAir, changed = "hoenn", chill, nil
music:tune(chill, "hoenn")
local song = music:song()
t.equal(policy.currLocationDefaultMusic(ctx), song, "with it, a map has the RADIO's")
t.equal(policy.warpDestinationMusic(ctx), song, "and the one behind a door")
t.equal(policy.specialMapMusic({ surfing = true }), song, "over the water")
t.equal(policy.specialMapMusic({ savedMusic = BIKE }), song, "on the BICYCLE")
t.equal(policy.specialMapMusic({ savedMusic = SCENE }), SCENE, "a scene keeps its own")
t.equal(policy.transitionMapMusic(ctx).song, song, "from a road to the next")
ctx.currentMusic = song
t.equal(policy.transitionMapMusic(ctx), nil, "where it does not begin again")
audio.changeMusicTo(SURF)
audio.playMapSong(BIKE)
t.equal(changed, nil, "getting on or in changes nothing")
audio.changeMusicTo(SCENE)
t.equal(changed, SCENE, "a scene does")
default = NONE
t.equal(policy.specialMapMusic(ctx), NONE, "where there must be silence there is")
t.equal(policy.transitionMapMusic(ctx).song, NONE, "also from the next map")

local rules = { encounterRate = function(rate) return rate * 16 end }
RadioWaves.installRate(rules, music)
t.equal(rules.encounterRate(10), 160, "CHILL MUSIC does not call the wild ones")
music:tune(march, "hoenn")
t.equal(rules.encounterRate(10), 320, "the march does")

-- The lists.
local _, emerald = Kit.constants()
for region in pairs(RadioSongs) do
  local known = region == "johto" and gsc or emerald.songs.byName
  local numbers = setmetatable({}, { __index = function(_, name) return known[name] and name end })
  for _, kind in ipairs({ "chill", "battle" }) do
    local seen, program = {}, RadioStations[kind](region, region:upper(), numbers)
    for _, one in ipairs(program.songs()) do
      t.check(not seen[one.id] and not seen[one.name], region .. " has it once: " .. one.name)
      seen[one.id], seen[one.name] = true, true
    end
  end
  local more, fewer = RadioStations.marchAndLullaby(region, numbers, { name = "X" })
  t.check(more.rate > 1 and fewer.rate < 1, region .. "'s march and lullaby")
end

t.finish()
