-- FAIRY's badge on the POKéPAD.  Its number is COOL's on the game's sheet of
-- badges, and Advance Fairy's own fix for that only reaches ours when it
-- loads after this mod: with Advance Pokedex it loads before.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/fairy.lua \
--     ../adv-dex/adv_pokedex ../adv-moves/adv_fairy ../adv-moves/adv_movesets ../adv-moves/adv_split
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local BUTTERFREE, CLEFAIRY, JIGGLYPUFF, DRATINI = 12, 35, 39, 147
local FAIRY, COOL = 18, 18
local KISS_TM = 755

local function menu() return require("src.ui.game3.summary_menu") end
local function pokemon() return require("src.core.game3.pokemon") end

local kiss, types, frames

local function findKiss()
  for id = 1, 700 do
    if pokemon().battleMove(id) and pokemon().moveName(id) == "DRAININGKISS" then return id end
  end
end

-- What is drawn by its type, and what comes from the game's sheet.
local function watch()
  local badges = require("mods.adv_across_the_sea.src.PadTypes")
  local draw, drawBadge = badges.draw, badges.drawBadge
  function badges.draw(engine, frame, ...)
    frames[frame] = true
    return draw(engine, frame, ...)
  end
  function badges.drawBadge(engine, frame, number, ...)
    types[number] = true
    return drawBadge(engine, frame, number, ...)
  end
end

local function isContestSeen()
  for frame in pairs(frames) do if frame >= COOL then return true end end
  return false
end

local function shows(what)
  types, frames = {}, {}
  U.wait(30)
  check(types[FAIRY] and not isContestSeen(), what .. " says FAIRY")
end

local function setup()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  local session = Kit.session()
  for _, row in ipairs({ { BUTTERFREE, 22 }, { CLEFAIRY, 12 }, { JIGGLYPUFF, 12 } }) do
    M.Party.giveMon(session, row[1], row[2])
  end
  types, frames, kiss = {}, {}, findKiss()
  equal(pokemon().battleMove(kiss).type, FAIRY, "DRAINING KISS is of the FAIRY type")
  watch()
end

local function open(slot, options)
  options = options or {}
  options.session = Kit.session()
  menu().openMenu(options.session.party, slot, options)
  U.wait(90)
end

local function learning()
  open(1, { mode = "select_move", moveToLearn = kiss, onSelectMove = function() end })
  while menu()._moveCursor < 5 do Kit.tap("down", 10) end
  shows("the new move")
  Kit.shot("fairy-1-learn")
  Kit.tap("b", 30)
end

local function moves()
  local mon = Kit.session().party[1]
  mon.moves[1] = { id = kiss, pp = 10, maxPp = 10 }
  open(1, { page = menu().PAGE_MOVES })
  shows("a move among the four")
  Kit.shot("fairy-2-moves")
  Kit.tap("right", 40)
  types, frames = {}, {}
  U.wait(30)
  check(isContestSeen() and not next(types), "for a CONTEST they have its categories")
  Kit.shot("fairy-3-contest")
  Kit.tap("b", 30)
end

local function info()
  open(2)
  shows("CLEFAIRY's INFO")
  Kit.shot("fairy-4-clefairy")
  Kit.tap("down", 90)
  shows("JIGGLYPUFF's INFO")
  check(types[0], "and NORMAL")
  Kit.shot("fairy-5-jigglypuff")
  Kit.tap("b", 30)
end

local function bag()
  local menuOfBag = require("src.ui.game3.bag_menu")
  M.Bag.add(Kit.session().bag, KISS_TM, 1)
  menuOfBag.show(Kit.session().bag, { session = Kit.session() })
  U.wait(60)
  for _ = 1, 5 do
    if (menuOfBag.list()[menuOfBag.cursor] or {}).id == KISS_TM then break end
    Kit.tap("right", 40)
  end
  shows("its TM in the BAG")
  Kit.shot("fairy-6-bag")
  Kit.press("b", function() return not menuOfBag.open end, 10)
end

-- Not only its badge: a DRAGON takes it as FAIRY's.
local function battle()
  equal(require("src.core.game3.battle.types").effectiveness(FAIRY, 16), 2, "FAIRY against DRAGON")
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = DRATINI, level = 40 }, {})
  local function isAsked() return M.Battle.isActive() and M.Battle._phase == "command" end
  Kit.press("a", isAsked, 400)
  U.wait(30)
  local foe = M.Battle.getState().foeParty[1]
  local before = foe.hp
  Kit.said = {}
  Kit.tap("a", 40)
  Kit.tap("a", 30)
  Kit.press("a", isAsked, 60)
  check(foe.hp < before, ("DRATINI goes from %d HP to %d"):format(before, foe.hp))
end

return Kit.run("fairy", { setup, learning, moves, info, bag, battle })
