-- Whose mother is in the PHONE and in the first house of each region: MOM
-- where the story began, and somebody else's where the boat took the player.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/mothers.lua
--
-- The first copy begins in Kanto as RED, and the second in Hoenn as MAY.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local SHARD = tonumber((os.getenv("SHARD") or "0/2"):match("^%d+")) + 1
local ME = ({ { id = "red", gender = 0, from = "kanto" }, { id = "may", gender = 1, from = "hoenn" } })[SHARD]
local LITTLEROOT = ({
  { "EM_LITTLEROOT_TOWN_BRENDANS_HOUSE_1F", 2, 7 }, { "EM_LITTLEROOT_TOWN_MAYS_HOUSE_1F", 8, 7 },
})[SHARD]
local NAMES = ({
  { kanto = "MOM", hoenn = "BRENDAN's MOM", johto = "ETHAN's MOM" },
  { kanto = "RED's MOM", hoenn = "MOM", johto = "ETHAN's MOM" },
})[SHARD]
local LAB, BIRCH = 0x24055, 0x4084 -- how far each opening is

local WELCOME = { kanto = 0x2FF00, hoenn = 0x2FF10, johto = 0x2FF30 } -- `own` in src/Shores.lua

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end
local function named(what) return ("%s-%s"):format(ME.id, what) end
local function flag(name) Kit.setFlag(M.Constants.of("emerald"):flag(name)) end

local function begin()
  local session = Kit.session()
  session.gender = ME.gender
  session.modData = session.modData or {}
  session.modData.adv_across_the_sea = session.modData.adv_across_the_sea or {}
  session.modData.adv_across_the_sea.character = ME.id
  for _, name in ipairs({ "FLAG_SYS_POKEMON_GET", "FLAG_SYS_POKEDEX_GET", "FLAG_SYS_POKENAV_GET",
    "FLAG_ADDED_MATCH_CALL_TO_POKENAV", "FLAG_HAS_MATCH_CALL", "FLAG_ENABLE_MOM_MATCH_CALL" }) do flag(name) end
  if ME.from == "kanto" then M.Space.store.vars[LAB] = 6 else M.Space.store.vars[BIRCH] = 5 end
end

local function land(region)
  return function()
    if region == ME.from then return end
    Kit.game.mods.exports.adv_across_the_sea.tests.land(region)
    M.Space.store.vars[WELCOME[region]] = 0 -- without the professor's scene
    U.wait(60)
    Kit.waitFor(function() return not M.Warp._busy end)
    U.wait(60)
  end
end

-- The words of the game's own mother, in the box of a call or of a talk.
local function isRight(region, words, where)
  local isHers = NAMES[region] == "MOM"
  check(isHers or not words:find("MOM", 1, true) or words:find("'s MOM", 1, true), where .. " says who she is")
end

local function phone(region, map, x, y)
  return function()
    Kit.go(map, x, y)
    Kit.finish()
    Kit.tap("start", 30)
    local menu = require("src.ui.game3.start_menu")
    for index, entry in ipairs(menu.ENTRIES) do
      if entry.id == "phone" then menu.cursor = index end
    end
    Kit.tap("a", 20)
    if region == "hoenn" then Kit.tap("down", 10) end -- after MR. STONE
    Kit.shot(named("phone-" .. region))
    Kit.tap("a", 4)
    if not check(call(), region .. "'s mother is called") then return end
    equal(call().name, NAMES[region], "her name")
    Kit.waitFor(function() return call().phase == "talk" end, 600)
    U.wait(160)
    Kit.shot(named("call-" .. region))
    Kit.press("a", function() return not call() end, 200)
    Kit.press("b", function() return not M.Stack.top() end, 20)
    Kit.finish()
  end
end

local function home(region, map, x, y)
  return function()
    Kit.go(map, x, y, "up")
    Kit.finish()
    M.Player.facing = "up"
    Kit.said = {}
    Kit.tap("a", 60)
    U.wait(60)
    Kit.shot(named("home-" .. region))
    Kit.finish("a")
    local words = table.concat(Kit.said, " ")
    print(region, (words:gsub("%s+", " ")))
    check(Kit.wasSaid(NAMES[region] .. ":"), "at home, " .. NAMES[region])
    isRight(region, words, region)
  end
end

local function sign(region, map, x, y, words)
  return function()
    Kit.go(map, x, y, "up")
    Kit.finish()
    M.Player.facing = "up"
    Kit.said = {}
    Kit.tap("a", 60)
    check(Kit.wasSaid(words), region .. "'s sign: " .. words .. " / " .. table.concat(Kit.said, " "))
    Kit.finish()
  end
end

return Kit.run("mothers " .. ME.id, { begin,
  land("kanto"), phone("kanto", "FR_PALLET_TOWN", 8, 12), home("kanto", "FR_PLAYERS_HOUSE_1F", 8, 5),
  land("hoenn"), phone("hoenn", "EM_LITTLEROOT_TOWN", 10, 10),
  home("hoenn", unpack(LITTLEROOT)),
  Kit.inJohto(land("johto")), Kit.inJohto(phone("johto", "JO_NEW_BARK_TOWN", 13, 12)),
  Kit.inJohto(home("johto", "JO_PLAYERS_HOUSE_1F", 7, 5)),
  Kit.inJohto(sign("johto", "JO_NEW_BARK_TOWN", 28, 12, "ETHAN'S house")),
})
