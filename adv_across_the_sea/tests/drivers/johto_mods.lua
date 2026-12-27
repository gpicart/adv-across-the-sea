-- Johto with the other Advance mods beside this one: LEVEL CAP by its
-- leaders, who its bosses are, its lights at night, and DEXNAV on its grass.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh \
--     adv_across_the_sea/tests/drivers/johto_mods.lua <adv_exp> <adv_difficulty> <adv_day> <adv_dexnav>
--
-- PART picks a step: cap bosses lights nav.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, M, U = J.Kit, J.Kit.M, J.Kit.U
local check, equal = Kit.check, Kit.equal

local BADGES = { "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }
local ACES = { [0] = 9, 16, 20, 25, 30, 35, 35, 40, 50 }
local TOWNS = { { "JO_NEW_BARK_TOWN", 20, 14 }, { "JO_VIOLET_CITY", 31, 43 }, { "JO_AZALEA_TOWN", 20, 14 },
  { "JO_GOLDENROD_CITY", 28, 34 }, { "JO_ECRUTEAK_CITY", 28, 34 }, { "JO_OLIVINE_CITY", 24, 22 },
  { "JO_CIANWOOD_CITY", 20, 40 }, { "JO_MAHOGANY_TOWN", 12, 14 }, { "JO_BLACKTHORN_CITY", 20, 30 } }
local NIGHT, SETTLED, LIGHTER, LIT = 22, 270, 0.3, 60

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

local function nav()
  J.begin("JO_ROUTE_29", 30, 10)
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
  Kit.shot("nav")
end

local PARTS = { cap = cap, bosses = bosses, lights = lights, nav = nav }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("johto_mods", only and { only } or { cap, bosses, lights, nav })
