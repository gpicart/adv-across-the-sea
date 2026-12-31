-- Johto with the other Advance mods beside this one: LEVEL CAP by its
-- leaders, who its bosses are, its lights at night, and DEXNAV on its grass.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh \
--     adv_across_the_sea/tests/drivers/johto_mods.lua <adv_exp> <adv_difficulty> <adv_day> <adv_dexnav>
--
-- PART picks a step: cap bosses lights nav hours (this one with <adv_wild> too).
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, M, U = J.Kit, J.Kit.M, J.Kit.U
local check, equal = Kit.check, Kit.equal

local BADGES = { "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }
local ACES = { [0] = 14, 19, 23, 28, 33, 37, 40, 45, 58 }
local TOWNS = { { "JO_NEW_BARK_TOWN", 20, 14 }, { "JO_VIOLET_CITY", 31, 43 }, { "JO_AZALEA_TOWN", 20, 14 },
  { "JO_GOLDENROD_CITY", 28, 34 }, { "JO_ECRUTEAK_CITY", 28, 36 }, { "JO_OLIVINE_CITY", 23, 22 },
  { "JO_CIANWOOD_CITY", 20, 40 }, { "JO_MAHOGANY_TOWN", 12, 14 }, { "JO_BLACKTHORN_CITY", 20, 30 } }
local NIGHT, SETTLED, LIGHTER, LIT, ROLLS = 22, 270, 0.3, 60, 20000

local function other(id) return assert(Kit.game.mods.exports[id], id .. " is not there") end
local function begin() J.begin("JO_VIOLET_CITY", 31, 43) end

local function cap()
  begin()
  local exp = other("adv_exp")
  exp.setOption("levelCap", "on")
  equal(exp.levelCap(), ACES[0], "no badges: FALKNER's best")
  for i, badge in ipairs(BADGES) do
    Kit.setFlag(J.flagId(badge .. "_BADGE"))
    equal(exp.levelCap(), ACES[i], "the cap after the " .. badge .. "BADGE")
  end
  Kit.setFlag(J.flagId("CHAMPION"))
  check(exp.levelCap() > ACES[8], "and past JOHTO's League it goes on: " .. tostring(exp.levelCap()))
end

local function bosses()
  begin()
  local list, Trainers = other("adv_difficulty").bosses(), M.Trainers or require("src.core.game3.scripting.trainers")
  local johto = require("mods.adv_across_the_sea.src.Johto")
  local wanted = { falkner = true, clair = true, will = true, lance = true, silver2 = true, petrel = true,
    eusine = true,
    silver1 = false, joey = false, li = false }
  for i, fight in ipairs(johto.story.fights) do
    if wanted[fight.id] ~= nil then
      local id = johto.trainers + i
      equal(list:isBoss(id, Trainers.get(id).class), wanted[fight.id], fight.id .. " as a boss")
    end
  end
  other("adv_difficulty").setOption("difficulty", "ultra")
  local foe = Trainers.foeFromId(johto.trainers + 1)
  equal(#foe.party, 1, "SILVER's first battle on ULTRA is the same one")
end

local function picture(name)
  Kit.shot(name)
  local folder = os.getenv("SHOT_DIR") or "/tmp/adv-mods-shots"
  local file = assert(io.open(("%s/%s.png"):format(folder, name), "rb"))
  local image = love.image.newImageData(love.filesystem.newFileData(file:read("*a"), "shot.png"))
  file:close()
  return image
end

-- How many of the screen's pixels are clearly lighter in one than in another.
local function lighter(on, off)
  local scale, count = on:getHeight() / 160, 0
  for y = scale / 2, on:getHeight() - 1, scale do
    for x = scale / 2, on:getWidth() - 1, scale do
      local r, g, b = on:getPixel(x, y)
      local r2, g2, b2 = off:getPixel(x, y)
      if r + g + b > r2 + g2 + b2 + LIGHTER then count = count + 1 end
    end
  end
  return count
end

local function lights()
  local day = other("adv_day")
  day.setOption("myLight", "off")
  day.setTime(NIGHT)
  for _, town in ipairs(TOWNS) do
    J.begin(town[1], town[2], town[3])
    U.wait(SETTLED)
    local name = town[1]:sub(4):lower()
    day.setOption("lights", "off")
    U.wait(1)
    local off = picture(name .. "-off")
    day.setOption("lights", "on")
    U.wait(1)
    local count = lighter(picture(name), off)
    check(count >= LIT, ("%s lights up: %d"):format(town[1], count))
  end
end

-- DEXNAV, from the POKéPAD.
local function openNav(name)
  other("adv_dexnav").setOption("dexnav", "on")
  local menu = require("src.ui.game3.start_menu")
  local function isThere() return menu.ENTRIES[menu.cursor].id == "dexnav" end
  Kit.finish()
  Kit.tap("start", 30)
  for _ = 1, 2 do -- the POKéPAD's two lines
    if Kit.press("right", isThere, 12) then break end
    Kit.tap("down")
  end
  check(isThere(), "it is on the POKéPAD")
  Kit.tap("a", 120)
  equal((M.Stack.top() or {}).id, "adv_dexnav", "DEXNAV opens")
  Kit.shot(name)
  return M.Stack.top().mod
end

local function nav()
  J.begin("JO_ROUTE_29", 30, 10)
  openNav("nav")
  check(Kit.press("b", function() return (M.Stack.top() or {}).id ~= "adv_dexnav" end, 30), "and closes")
  Kit.tap("b", 30) -- the POKéPAD
  Kit.finish()
end

-- How far a way's shares are, at most, from thousands of the engine's own
-- encounters; 100 when somebody who is not in it comes out.
local function farFromTheWild(way)
  local Encounters, count, total, worst = require("src.core.game3.encounters"), {}, 0, 0
  M.Runtime.getSession().repelSteps = 0
  for _ = 1, ROLLS do
    local met = Encounters.rollSweetScent(M.Map.current, "land")
    if met then count[met.species], total = (count[met.species] or 0) + 1, total + 1 end
  end
  for _, row in ipairs(way.rows) do
    worst = math.max(worst, math.abs(row.share - 100 * (count[row.species] or 0) / math.max(total, 1)))
    count[row.species] = nil
  end
  return next(count) and 100 or worst
end

-- SELECT in the DEXNAV goes through the three lists of ILEX FOREST, and each
-- is who comes out at that hour.
local function hours()
  local day, oddish = other("adv_day"), require("src.core.game3.pokemon").speciesFromName("ODDISH")
  local HOURS = { morning = 9, day = 12, night = 22 }
  day.setTime(HOURS.morning)
  J.begin("JO_ILEX_FOREST", 20, 20)
  local screen = openNav("ilex-morning")
  for i, part in ipairs({ "morning", "day", "night" }) do
    if i > 1 then
      Kit.tap("select", 10)
      Kit.shot("ilex-" .. part)
    end
    local way, side = screen.view.ways[1], "nowhere"
    for _, row in ipairs(way.rows) do if row.species == oddish then side = row.side end end
    equal(screen.view.hour, part, "the DEXNAV shows the " .. part)
    equal(side, part == "night" and "night" or "nowhere", "ODDISH in it")
    day.setTime(HOURS[part])
    other("adv_across_the_sea").wildHours(M.Map.current) -- the hour's table, without leaving the map
    local far = farFromTheWild(way)
    check(far < 2, ("and it is who comes out (%.1f)"):format(far))
  end
  day.setTime(HOURS.morning)
  Kit.tap("a", 10)
  Kit.shot("ilex-card")
end

local PARTS = { cap = cap, bosses = bosses, lights = lights, nav = nav, hours = hours }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("johto_mods", only and { only } or { cap, bosses, lights, nav, hours })
