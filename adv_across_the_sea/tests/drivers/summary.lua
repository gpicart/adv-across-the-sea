-- The summary of a POKéMON in the POKéPAD: every page, for a team with an
-- EGG, a traded one, a shiny one, sick ones and one with a name of its own.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/summary.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local function menu() return require("src.ui.game3.summary_menu") end
local function pokemon() return require("src.core.game3.pokemon") end

local ADAMANT, MODEST = 3, 15
local STAGE = { "FR_PALLET_TOWN", 8, 12 }

-- Its nature is its personality's rest by 25.
local function born(mon, nature)
  mon.personality = mon.personality - mon.personality % 25 + nature
  pokemon().applyStats(mon)
  mon.hp = mon.maxHp
end

local function team()
  local session = Kit.session()
  Kit.go(unpack(STAGE))
  for _, row in ipairs({ { 157, 42 }, { 6, 100 }, { 130, 41 }, { 303, 20 }, { 175, 5 }, { 35, 12 } }) do
    M.Party.giveMon(session, row[1], row[2])
  end
  local party = session.party
  party[1].ivs = { hp = 31, atk = 12, def = 27, spa = 31, spd = 20, spe = 31 }
  party[1].evs = { hp = 6, atk = 0, def = 4, spa = 252, spd = 0, spe = 248 }
  party[1].item = 200
  born(party[1], MODEST)
  party[2].isShiny, party[2].markings, party[2].nickname = true, 15, "SMAUG"
  born(party[2], ADAMANT)
  party[3].status, party[3].hp, party[3].item = "PSN", 40, 220
  party[4].pokerus, party[4].otName, party[4].otId = 0x10, "STEVEN", 777
  party[4].metLocation = nil
  party[5].isEgg, party[5].eggCycles = true, 8
  party[6].ribbons = { champion = 1, effort = 1 }
  party[6].hp, party[6].item = 0, 191
end

-- The page is ours when Emerald's drawing has not been asked for its own
-- background.
local function isOurs()
  local kit, asked = require("src.ui.game3.rse.scene_kit"), false
  local real = kit.image
  kit.image = function(path, ...)
    if tostring(path):find("info%.png") or tostring(path):find("skills%.png") then asked = true end
    return real(path, ...)
  end
  U.wait(30)
  kit.image = real
  return not asked
end

local function open(slot, options)
  options = options or {}
  options.session = Kit.session()
  menu().openMenu(options.party or Kit.session().party, slot, options)
  U.wait(90)
end

local function pages()
  open(1)
  for number, name in ipairs({ "typhlosion", "charizard", "gyarados", "shedinja", "egg", "clefairy" }) do
    equal(menu()._cursor, number, "the summary is on number")
    check(isOurs(), name .. "'s INFO is on the POKéPAD")
    Kit.shot(("summary-%d-%s-1"):format(number, name))
    if name ~= "egg" then
      Kit.tap("right", 40)
      equal(menu()._page, menu().PAGE_SKILLS, "right goes to STATS")
      check(isOurs(), name .. "'s STATS are on the POKéPAD")
      Kit.shot(("summary-%d-%s-2"):format(number, name))
      Kit.tap("left", 40)
    end
    Kit.tap("down", 90)
  end
  equal(menu()._cursor, 1, "down goes round")
  Kit.tap("right", 40)
  Kit.tap("right", 40)
  equal(menu()._page, menu().PAGE_MOVES, "two to the right is MOVES")
  Kit.shot("summary-7-moves")
  Kit.tap("b", 20)
  check(not menu().isOpen(), "B closes it")
end

-- Every place and every ability in a line of words.
local function words()
  local font, data = require("src.ui.game3.frlg_font"), require("src.core.game3.summary_data")
  local look, widest = { small = true }, 0
  for id = 1, 77 do
    local text = data.abilityDescription(id, pokemon().abilityName(id))
    widest = math.max(widest, font.measure(text, look))
  end
  print("[summary]", "widest ability", widest)
  local mapsec, wide = require("src.ui.game3.rse.mapsec"), 0
  for sec = 0, mapsec.count() - 1 do
    local width = font.measure("Met at Lv42, " .. mapsec.name(sec) .. ".", look)
    if width > 128 then wide = wide + 1 end
  end
  print("[summary]", "places that do not fit whole", wide, "of", mapsec.count())
end

-- From START's team, as a player gets there.
local function fromTheTeam()
  local start, party = require("src.ui.game3.start_menu"), require("src.ui.game3.party_menu")
  Kit.finish()
  Kit.setFlag(0x860)
  Kit.tap("start", 30)
  for index, entry in ipairs(start.ENTRIES) do if entry.id == "pokemon" then start.cursor = index end end
  Kit.tap("a", 60)
  Kit.tap("a", 20)
  Kit.tap("a", 90)
  check(menu().isOpen() and isOurs(), "SUMMARY of the team opens it")
  Kit.tap("down", 60)
  Kit.tap("b", 60)
  check(not menu().isOpen() and party.isOpen(), "B goes back to the team")
  Kit.shot("summary-7-back-to-the-team")
  Kit.press("b", function() return not Kit.busy() and not start.isOpen() end, 6)
end

local function classic()
  local rows = {}
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  rows["adv_across_the_sea.menu"].step(ctx, 1)
  open(1)
  check(not isOurs(), "with MENU on CLASSIC it is Emerald's")
  Kit.shot("summary-9-classic")
  Kit.tap("b", 20)
  rows["adv_across_the_sea.menu"].step(ctx, 1)
  rows["adv_across_the_sea.screens"].step(ctx, 1)
  open(1)
  check(not isOurs(), "and with BAG & SUMMARY on CLASSIC")
  Kit.tap("b", 20)
  rows["adv_across_the_sea.screens"].step(ctx, 1)
end

return Kit.run("summary", { team, pages, words, fromTheTeam, classic })
