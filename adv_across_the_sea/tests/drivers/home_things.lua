-- The poster of the LEAGUEs and the JUKEBOX, by the buttons, in Celadon's
-- house, in Route 40's and in a SECRET BASE of Hoenn: bought at HIRE, put on
-- the wall and on the floor, read and played; what may not go over the poster;
-- the song of the room on leaving, coming back and going on with a saved
-- game, and with the RADIO on.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_things.lua
--
-- SHOT_DIR gets pictures of HIRE, of both in their rooms and of their pages.
-- With REGION_GAMES="firered crystal" (and CRYSTAL_ROM) Johto's songs are its
-- own.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HirePage = require("mods.adv_across_the_sea.src.HirePage")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local HomePages = require("mods.adv_across_the_sea.src.HomePages")
local Decor, Base = require("src.core.game3.rse.decoration"), require("src.core.game3.rse.secret_base")
local Rse = require("src.core.game3.rse.init")
local Screen, PcMenu = require("src.ui.game3.rse.decoration"), require("src.ui.game3.pc_menu")
local Choice, Photo = require("src.ui.game3.choice"), require("src.ui.game3.hall_of_fame_pc")
local Audio = require("src.core.game3.audio")
local SPECIES = require("src.core.game3.constants").of("emerald").species.byName
local BASE, OUTSIDE, MONEY = "EM_SECRET_BASE_TREE1", { "EM_ROUTE119", 7, 20 }, 50000
local hire, pages

local open, openPage = HirePage.open, HomePages.open
function HirePage.open(self, ...)
  hire = self
  return open(self, ...)
end
function HomePages.open(self, ...)
  pages = self
  return openPage(self, ...)
end

local function settle()
  Kit.waitFor(function() return not M.Warp._busy end, 600)
  U.wait(40)
end

local TEAMS = {
  { "TREECKO", "LINOONE", "PELIPPER" }, { "SCEPTILE", "SWELLOW", "MANECTRIC", "GARDEVOIR", "WAILORD", "FLYGON" },
  { "VENUSAUR", "PIDGEOT", "ALAKAZAM", "MACHAMP", "LAPRAS", "SNORLAX" },
  { "CHARIZARD", "GYARADOS", "PIKACHU", "NIDOKING", "GENGAR", "DRAGONITE" },
  { "MEGANIUM", "AMPHAROS", "CROBAT", "HERACROSS", "SUICUNE", "TYRANITAR" },
}
local WINS = { false, { region = "hoenn", time = "38:12", day = 4, month = 10, year = 2026 },
  { region = "kanto", time = "61:40", day = 22, month = 11, year = 2026 },
  { region = "kanto", time = "70:05", day = 9, month = 12, year = 2026 },
  { region = "johto", time = "112:27", day = 28, month = 12, year = 2026 } }

-- Five wins: of the first one the game's team is all there is.
local function champion(save)
  local session, teams = Kit.session(), {}
  for at, names in ipairs(TEAMS) do
    teams[at] = {}
    for place, name in ipairs(names) do
      teams[at][place] = { species = SPECIES["SPECIES_" .. name], level = 42 + at * 6 + place, nickname = name,
        trainerId = 12345, otSecretId = 1, personality = 77 * place }
    end
  end
  session.hallOfFameTeams, session.gameStats = teams, session.gameStats or {}
  session.gameStats[10] = #teams
  local wins = {}
  for number, win in ipairs(WINS) do
    if win then
      win.number = number
      wins[#wins + 1] = win
    end
  end
  save:set("wins", wins)
end

local function moveTo(x, y)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  for _ = 1, 80 do
    local at = Screen.mode
    local dir = at.x < x and "right" or at.x > x and "left" or at.y < y and "down" or at.y > y and "up"
    if not dir then return end
    U.hold(Kit.game, dir, 1)
    U.wait(9)
  end
end

local function put(x, y, shot)
  moveTo(x, y)
  U.wait(10)
  if shot then Kit.shot(shot) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "yesno" or Screen.state == "wait_press" end, 400)
  local fits = Screen.state == "yesno"
  if shot then Kit.shot(shot .. "-asked") end
  Kit.tap("a", 30)
  if fits then Kit.waitFor(function() return not Screen.isOpen() end, 300) end
  U.wait(40)
  return fits
end

local function to(name)
  for _ = 1, 40 do
    if (hire.list[hire.cursor] or {}).name == name then return end
    Kit.tap("down", 10)
  end
  error("HIRE has no " .. name)
end

local function buy(name, x, y, shot)
  to(name)
  if shot then Kit.shot(shot .. "-hire") end
  Kit.tap("a", 25)
  if shot then Kit.shot(shot .. "-ask") end
  Kit.tap("a", 25)
  Kit.tap("a", 25)
  Kit.check(put(x, y, shot and shot .. "-hand"), name .. " is put")
end

local function stand(x, y, way)
  if M.Map.current == BASE then Rse.setVar("VAR_SECRET_BASE_INITIALIZED", 0, Kit.session()) end
  Kit.go(M.Map.current, x, y, way)
  Kit.finish()
end

local function read(x, y, way)
  stand(x, y, way)
  pages = nil
  Kit.tap("a", 40)
  Kit.check(pages and pages.page, "it opens")
end

local function closePage()
  Kit.press("b", function() return not pages.page end, 20)
  Kit.finish()
end

-- `pc`: the cell before the PC.
local function openHouse(home, pc)
  Kit.go(home, pc[1], pc[2], "up")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  while PcMenu._rootEntries()[PcMenu.cursor].id ~= "hire" do Kit.tap("down", 12) end
  Kit.tap("a", 30)
end

local function leaveHouse()
  Kit.press("b", function() return not PcMenu.open end, 60)
  Kit.finish()
  U.wait(30)
end

local function own(house, present)
  M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars[present], 1)
  Kit.setFlag(Homes.flags + Homes.story.flags[house.SOLD])
end

local function heard() return Audio.currentMapMusic() end
local function chosen() return pages.pages.homeSongs.jukebox:of(M.Map.current) end

-- The page of the poster, and the game's own picture of a team.
local function seesPoster(name)
  Kit.shot(name .. "-wins")
  Kit.tap("down", 10)
  Kit.tap("down", 10)
  Kit.shot(name .. "-wins-3")
  Kit.tap("a", 40)
  Kit.check(Photo.isOpen(), "the photo of the team")
  Kit.shot(name .. "-photo")
  Kit.tap("b", 40)
  Kit.check(not Photo.isOpen() and pages.page, "and back to the poster")
  closePage()
end

-- `row`: how many songs down.
local function picks(name, row, turns)
  for _ = 1, turns or 0 do Kit.tap("right", 10) end
  for _ = 1, row do Kit.tap("down", 10) end
  Kit.tap("a", 90)
  Kit.equal(heard(), chosen(), "the song is heard")
  Kit.shot(name .. "-songs")
end

local function house()
  own(CeladonHouse, "CELADON_HOME_PRESENT")
  Kit.session().money = MONEY
  openHouse(CeladonHouse.INSIDE, { 8, 3 })
  to("WIN POSTER")
  Kit.tap("a", 25)
  Kit.check(hire.said and hire.said.text:find("Win a LEAGUE"), "not before a win")
  Kit.tap("a", 25)
  champion(hire.clerks.save)
  buy("WIN POSTER", 4, 1, "house-poster")
  buy("JUKEBOX", 3, 3, "house-jukebox")
  leaveHouse()
  Kit.equal(Kit.session().money, MONEY - 13000, "both are paid")
  stand(4, 5, "up")
  local before = heard()
  Kit.shot("house-room")
  read(4, 2, "up")
  seesPoster("house")
  read(3, 4, "up")
  picks("house", 4)
  local song = chosen()
  Kit.check(song and song ~= before, "another than the room's")
  local radio = pages.pages.homeSongs.jukebox.radio
  for number = 1, 9 do -- the first station with music
    radio.dial.places.kanto = number
    if (radio:onAir("kanto") or {}).songs then break end
  end
  radio.own.music:tune(radio:onAir("kanto"), "kanto")
  U.wait(90)
  Kit.check(radio.own.music:isOn() and heard() == radio.own.music:song(), "the RADIO is heard over it")
  Kit.tap("a", 60)
  Kit.tap("a", 90)
  Kit.check(not radio.own.music:isOn() and heard() == song, "and put out by picking a song")
  closePage()
  stand(5, 5, "up")
  Kit.shot("house-playing")
  Kit.go(CeladonHouse.MAP, CeladonHouse.DOOR.x, CeladonHouse.DOOR.y + 1, "down")
  settle()
  Kit.check(heard() ~= song, "not in the city")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == CeladonHouse.INSIDE end, 300)
  settle()
  U.wait(60)
  Kit.equal(heard(), song, "and there again on coming in")
  Kit.saveAndContinue()
  Kit.finish()
  U.wait(60)
  Kit.equal(heard(), song, "and with a saved game")
  read(3, 4, "up")
  Kit.tap("a", 90)
  Kit.check(not chosen(), "put out")
  Kit.equal(heard(), before, "the room has its own back")
  Kit.shot("house-off")
  closePage()
end

local function beach()
  local Route40House = require("mods.adv_across_the_sea.src.Route40House")
  own(Route40House, "ROUTE_40_HOME_PRESENT")
  Kit.session().money = MONEY
  openHouse(Route40House.INSIDE, { 0, 3 })
  champion(hire.clerks.save)
  buy("WIN POSTER", 4, 1)
  buy("JUKEBOX", 3, 3)
  leaveHouse()
  read(3, 4, "up")
  picks("beach", 2)
  closePage()
  stand(5, 5, "up")
  Kit.shot("beach-room")
end

local function enterBase()
  Kit.go(unpack(OUTSIDE))
  settle()
  Base._curId = 161
  Base.startScript("SecretBase_EventScript_InitSecretBase")
  Kit.waitFor(function() return M.Map.current == BASE end, 600)
  Kit.press("a", function() return Choice.isOpen() end, 60)
  Kit.tap("a", 200)
  settle()
  Kit.finish()
end

local function openBase()
  local x, y = Base.findMetatile(Base.fieldGrid(), Base.metatile("METATILE_SecretBase_PC"))
  stand(x, y + 1, "up")
  Kit.tap("a", 40)
  Kit.press("a", Choice.isOpen, 40)
  U.wait(20)
  Kit.tap("down", 10)
  Kit.tap("down", 10)
  Kit.tap("a", 40)
end

local function leaveBase()
  Kit.press("b", function() return not hire.isOpen end, 60)
  Kit.finish()
end

local function base()
  enterBase()
  Kit.session().money = MONEY
  openBase()
  champion(hire.clerks.save)
  buy("YARD DOOR", 6, 0)
  to("WIN POSTER")
  for _ = 1, 3 do Kit.tap("a", 25) end
  Kit.check(not put(6, 0), "not over the door")
  Kit.check(put(4, 0), "beside it")
  buy("JUKEBOX", 3, 2)
  leaveBase()
  local grid = Base.fieldGrid()
  local function fits(x) return Decor.canPlace(grid, { x = x, y = 0, initialX = 3, initialY = 6 }, 51) end
  Kit.shot("base-room")
  Kit.check(not fits(4), "no decoration over the poster")
  read(4, 1, "up")
  closePage()
  read(3, 3, "up")
  picks("base", 6)
  closePage()
  stand(5, 4, "up")
  U.wait(240) -- the sign with whose base it is goes away
  Kit.shot("base-playing")
end

local parts, all = {}, { house, base }
if Kit.hasJohto() then all[#all + 1] = beach end
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
for i, part in ipairs(all) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_things", parts)
