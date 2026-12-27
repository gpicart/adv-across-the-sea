-- Kanto's RADIO by the buttons: the WARDEN with and without his GOLD TEETH,
-- BILL before he is helped and his three names, with the prize in the PC, and
-- LILY by the BADGES.  Every page fits beside the studio.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/kantoair.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local function own(name) return require("mods.adv_across_the_sea.src." .. name) end

local TOWN, LAYER = "FR_PALLET_TOWN", "adv_radio"
local SPOKEN, STILL, RIGHT_EDGE = 110, 20, 226 -- frames of a page, and of a picture; where the page ends

local kanto, quiz

local function setUp()
  J.begin("JO_GOLDENROD_CITY", 14, 20)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then kanto = row end
  end
  quiz = own("RadioQuiz").new(own("Johto"), {}, own("RadioDays").new(os.time, function() return 12 end))
  Kit.go(TOWN, 8, 12)
end

local function menu() return require("src.ui.game3.start_menu") end
local function open(id)
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == id then menu().cursor = index end
  end
  U.wait(4)
  Kit.tap("a", STILL)
end

local function close()
  for _ = 1, 3 do Kit.tap("b", STILL) end
end

-- The words that are on the screen; none goes past the page.
local function read()
  local font, out = require("src.ui.game3.frlg_font"), {}
  local draw = font.draw
  function font.draw(text, x, y, look)
    out[#out + 1] = text
    if x + font.measure(text, look) > RIGHT_EDGE then check(false, "it is cut: " .. text) end
    return draw(text, x, y, look)
  end
  M.Stack.top().mod.draw()
  font.draw = draw
  return table.concat(out, " ")
end

local function hears(text, shot)
  local words
  for _ = 1, 60 do
    words = read()
    if words:find(text, 1, true) then break end
    Kit.tap("a", 2)
  end
  check(words:find(text, 1, true) ~= nil, "it is heard: " .. text)
  if shot then
    U.wait(SPOKEN)
    Kit.shot("kantoair-" .. shot)
  end
end

local function whole(count)
  for _ = 1, count do
    read()
    Kit.tap("a", 2)
  end
  equal((M.Stack.top() or {}).id, LAYER, "it goes on and on")
end

local function warden()
  Kit.setFlag(kanto.flag("FLAG_GOT_HM04"), false)
  open("radio")
  hears("SAFARI REPORT", "1-warden")
  hears("HELPER: He means", "1-helper")
  whole(60)
  close()
  Kit.setFlag(kanto.flag("FLAG_GOT_HM04"))
  open("radio")
  hears("My helpers saw", "1-teeth")
  whole(120)
  close()
end

local function answer(isRight, shot)
  J.setVar("QUIZ_DAY", 0)
  open("radio")
  hears("SELECT", shot and shot .. "-asks")
  local _, which = quiz:today()
  Kit.tap("select", STILL)
  for _ = 2, isRight and which or which % 3 + 1 do Kit.tap("down", 8) end
  if shot then Kit.shot("kantoair-" .. shot .. "-chosen") end
  Kit.tap("a", 4)
  hears(isRight and "Yes!" or "Too bad", shot)
end

local function bill()
  Kit.setFlag(kanto.flag("FLAG_HELPED_BILL_IN_SEA_COTTAGE"), false)
  open("radio")
  Kit.tap("r", 4)
  hears("Hiya!", "2-trouble")
  close()
  Kit.setFlag(kanto.flag("FLAG_HELPED_BILL_IN_SEA_COTTAGE"))
  open("radio")
  hears("from my", "2-bill")
  close()
  answer(false, "3-wrong")
  hears("That's all for today")
  close()
  equal(J.var("QUIZ_RIGHT"), 0, "a wrong one does not count")
  for number = 1, 3 do
    answer(true, number == 3 and "3-right" or nil)
    if number == 3 then hears("You've won", "3-prize") end
    close()
  end
end

local function prize()
  local item = M.Constants.of(require("src.core.GameVersion").get()).items.byName.ITEM_RARE_CANDY
  local found
  for _, slot in ipairs(require("src.core.game3.storage").ensure(Kit.session()).items) do
    found = found or slot.id == item
  end
  check(found, "a RARE CANDY in the PC")
  open("today")
  check(read():find("WHO'S THAT?", 1, true) ~= nil, "it is on TODAY")
  Kit.shot("kantoair-4-today")
  close()
end

local function lily()
  open("radio")
  Kit.tap("r", 4)
  hears("PLACES AND PEOPLE", "5-lily")
  whole(80)
  close()
  for number = 1, 8 do kanto.setBadge(number) end
  open("radio")
  hears("LILY: ")
  whole(400)
  close()
end

return Kit.run("kantoair", { setUp, warden, bill, prize, lily })
