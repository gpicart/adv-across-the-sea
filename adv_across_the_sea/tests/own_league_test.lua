-- Johto's LEAGUE: what winning and losing leave in the save, and its rooms.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local OwnLeague, LeagueRooms, Johto = Kit.module("OwnLeague"), Kit.module("LeagueRooms"), Kit.module("Johto")
local PhoneProgress = Kit.module("PhoneProgress")

local CLEAR, RIBBON = 0x864, 0x87B
local HOME = { map = "JO_NEW_BARK_TOWN", x = 30, y = 12 }
local ids = { FLAG_SYS_GAME_CLEAR = CLEAR }
local store, session, opened, waiting = { flags = {}, vars = {} }, { party = {} }, nil, nil
local isDark = false
local inJohto, rows = true, { { id = "items" }, { id = "off" } }
local engine
engine = {
  Space = { store = store, getStore = function() return store end },
  Flags = {
    forVersion = function() return { IDS = ids } end,
    getFlag = function(_, _, id) return store.flags[id] == true end,
    setFlag = function(_, _, id, on) store.flags[id] = on or nil end,
    setVar = function(_, _, id, value) store.vars[id] = value end,
  },
  Constants = { of = function() return { flags = { byName = { FLAG_SYS_RIBBON_GET = RIBBON } } } end },
  GameVersion = { get = function() end }, Runtime = { getSession = function() return session end },
  Fade = { MODE = { TO_BLACK = 1 }, begin = function() end, tick = function() isDark = true end },
  Natives = {
    enterHallOfFameState = function(of, set)
      of.continueGameWarp, of.specialSaveWarpFlags = { map = "PALLET" }, 0x81
      set(0x83B)
    end,
    awaitState = function(_, done) waiting = done end,
  },
  HallOfFame = { start = function(opts) opened = opts end, isOpen = function() return opened ~= nil end },
  PlayerPc = { rootEntries = function() return rows end }, RomText = { plain = function() return "HALL OF FAME" end },
}
local heard = {}
local league = OwnLeague.new(Johto, engine, HOME, function() return inJohto end)
league:install({ on = function(_, event, run) heard[event] = run end })

local function flag(name) return store.flags[Johto.flags + Johto.story.flags[name]] == true end
local function set(name, on) store.flags[Johto.flags + Johto.story.flags[name]] = on or nil end
local room = Johto.vars + Johto.story.vars.LEAGUE_ROOM
local progress = PhoneProgress.ofJohto(engine, Johto, function() return true end)

-- The badges, in the order of the story.
set("HIVE_BADGE", true)
t.check(progress.hasBadge(2) and not progress.hasBadge(1) and progress.badges() == 1, "the second badge alone")
set("HIVE_BADGE", false)

-- Losing.
set("WILL_BEATEN", true)
store.vars[room] = 2
heard["world.blacked_out"]()
t.check(not flag("WILL_BEATEN") and flag("WILL_WAITS") and flag("KOGA_WAITS"), "they all wait again")
t.equal(store.vars[room], 0, "and it begins from the first room")
t.check(#engine.PlayerPc.rootEntries() == 2 and not progress.isChampion(), "nobody is CHAMPION yet")

-- Winning.
t.equal(engine.Flags.forVersion().IDS.FLAG_SYS_GAME_CLEAR, CLEAR, "Hoenn's flag for Hoenn")
league:handlers().enterHall()
t.check(flag("CHAMPION") and progress.isChampion() and progress.league(), "CHAMPION of Johto")
t.check(opened.session == session and opened.warp == false, "the Hall of Fame opens and leads nowhere")
t.equal(engine.Flags.forVersion().IDS.FLAG_SYS_GAME_CLEAR, Johto.flags + Johto.story.flags.CHAMPION,
  "it notes down Johto's flag")
t.check(store.flags[RIBBON] and not store.flags[0x83B], "the ribbon by Emerald's number")
t.equal(session.continueGameWarp.map, HOME.map, "a saved game goes on at home")
t.equal(session.specialSaveWarpFlags, 0x81, "for whoever turns it off at the Hall")
t.check(not waiting(), "the script waits")
opened.onDone()
t.check(waiting() and isDark, "until it closes, in the dark")
t.equal(session.specialSaveWarpFlags, 0x80, "who plays on goes on from where they save")
t.equal(engine.PlayerPc.rootEntries()[2].id, "hall", "and the PC remembers it")
inJohto = false
t.equal(engine.Flags.forVersion().IDS.FLAG_SYS_GAME_CLEAR, CLEAR, "elsewhere it is Emerald's")

-- The end of the scene: the script waits for the Hall of Fame before it leads
-- home, and the song of the end goes from PROF. OAK to it.
local function find(steps, name, value)
  for i, step in ipairs(steps) do
    if step[1] == name and step[2] == value then return i end
  end
end
local places = {}
for _, place in ipairs(Kit.module("PlaceLeagueRooms")) do places[place.id] = place end
local hallSteps = places.JO_LEAGUE_HALL.scenes[1].steps
local awaits = find(hallSteps, "await", "enterHall")
t.check(awaits and find(hallSteps, "go", HOME.map) == awaits + 1, "the Hall of Fame is awaited, and then home")
for i = 2, 3 do
  local fight = places.JO_LANCES_ROOM.scenes[i].steps
  local won = fight[#fight].won
  local song, leaves = find(won, "song", places.JO_LEAGUE_HALL.song), find(won, "leave", "player")
  t.check(song and song == find(won, "appear", "oak") - 1, "PROF. OAK comes in with the song of the end")
  t.check(leaves and leaves > find(won, "leave", "lance") and leaves < find(won, "go", "JO_LEAGUE_HALL"),
    "the player goes out by the door after LANCE")
end

-- The rooms: from the way in to who waits there, and to the way out.
local function reaches(rows_, from, to)
  local seen, todo = {}, { from }
  while #todo > 0 do
    local at = table.remove(todo)
    local letter, key = (rows_[at[2] + 1] or ""):sub(at[1] + 1, at[1] + 1), at[1] .. "," .. at[2]
    if at[1] == to[1] and at[2] == to[2] then return true end
    if letter:find("[.scd]") and not seen[key] then
      seen[key] = true
      for _, way in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        todo[#todo + 1] = { at[1] + way[1], at[2] + way[2] }
      end
    end
  end
  return false
end
for name, plan in pairs(LeagueRooms.ROOMS) do
  local last, out = #plan.rows - 1, name == "lance" and 1 or 2
  t.check(reaches(plan.rows, { 5, last }, { 4, out }), name .. "'s room can be crossed")
  for i, row in ipairs(plan.rows) do t.equal(#row, 10, name .. "'s row " .. i .. " is ten cells wide") end
end
t.finish()
