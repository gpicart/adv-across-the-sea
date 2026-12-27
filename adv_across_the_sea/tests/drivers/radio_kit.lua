-- What the drivers of the RADIO share: opening a line of START, reading the
-- screen, where nothing goes past the page, and finding a station.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check = Kit.M, Kit.U, Kit.check

local RadioKit = { J = J, Kit = Kit, LAYER = "adv_radio", STILL = 20 }

local SPOKEN, RIGHT_EDGE = 110, 226 -- frames of a page; where the page ends
local STATIONS = 8 -- more than there are

local function menu() return require("src.ui.game3.start_menu") end

function RadioKit.open(id)
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == id then menu().cursor = index end
  end
  U.wait(4)
  Kit.tap("a", RadioKit.STILL)
end

function RadioKit.close()
  for _ = 1, 3 do Kit.tap("b", RadioKit.STILL) end
end

-- The words that are on the screen.
function RadioKit.read()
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

-- `prefix`: of its picture's name, `shot`, which may be nil.
function RadioKit.hears(text, prefix, shot)
  local words
  for _ = 1, 60 do
    words = RadioKit.read()
    if words:find(text, 1, true) then break end
    Kit.tap("a", 2)
  end
  check(words:find(text, 1, true) ~= nil, "it is heard: " .. text)
  if shot then
    U.wait(SPOKEN)
    Kit.shot(prefix .. "-" .. shot)
  end
end

-- `count` pages one after another.
function RadioKit.whole(count)
  for _ = 1, count do
    RadioKit.read()
    Kit.tap("a", 2)
  end
  Kit.equal((M.Stack.top() or {}).id, RadioKit.LAYER, "it goes on and on")
end

-- The song under the program that is on; `name`, Emerald's.
function RadioKit.sounds(name)
  U.wait(70)
  Kit.equal(require("src.core.game3.audio").currentMapMusic(), M.Constants.of("emerald").songs.byName[name],
    "under it sounds " .. name)
end

-- To the station with that program.
function RadioKit.tune(name)
  for _ = 1, STATIONS do
    if RadioKit.read():find(name, 1, true) then return check(true, "on the dial: " .. name) end
    Kit.tap("r", 4)
  end
  check(false, "on the dial: " .. name)
end

-- The hour is Advance Day & Night's when it is there: a stand-in tells ours.
function RadioKit.setClock(hour)
  local mods = Kit.game.mods
  mods.mods.adv_day = setmetatable({ manifest = { id = "adv_day", version = "1.0.0" } },
    { __index = mods.mods.adv_across_the_sea })
  mods.exports.adv_day = { hour = hour, minute = function() return 5 end }
end

return RadioKit
