-- The game's boxes on paper: talking, YES and NO, long menus, money, a sign,
-- the shop, the PC and Emerald's own scenes; and the game's own in a battle
-- and on CLASSIC.  Fails where a box is not the one it should be.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/boxes.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local PLACES = { { "FR_PALLET_TOWN", 8, 12 }, { "EM_LITTLEROOT_TOWN", 10, 12 } }
local LONG = { "POKéMON", "BATTLE POINTS", "BERRIES", "MOVES", "EXIT" }

local function ui(name) return require("src.ui.game3." .. name) end

local function module(ending)
  for path, found in pairs(package.loaded) do
    if tostring(path):find(ending .. "$") then return found end
  end
end

local boxes, tips = 0, 0 -- of paper, in the last picture
local function watch()
  local Painter = assert(module("%.BoxPainter"), "no BoxPainter")
  local draw, drawTip = Painter.draw, Painter.drawTip
  function Painter.draw(...)
    boxes = boxes + 1
    return draw(...)
  end
  function Painter.drawTip(...)
    tips = tips + 1
    return drawTip(...)
  end
end

local function shot(what, least)
  boxes, tips = 0, 0
  Kit.shot("boxes-" .. what)
  if least == 0 then return equal(boxes, 0, what .. ": boxes of paper") end
  return check(boxes >= (least or 1), ("%s: %d of paper"):format(what, boxes))
end

local function setup()
  local session = Kit.session()
  M.Party.giveMon(session, 25, 60)
  Kit.setFlag(0x860)
  Kit.setFlag(0x861)
  session.money = 123456
  for _, item in ipairs({ 13, 22, 4 }) do M.Bag.add(session.bag, item, 12) end
  watch()
end

local function talk(where)
  M.Message.show("OAK: Hey! Wait! Don't go out!\nIt's unsafe! Wild POKéMON live in tall grass!\fNext.")
  U.wait(8)
  shot("talk-typing")
  Kit.waitFor(M.Message.isWaiting, 600)
  shot("talk-" .. where)
  check(tips > 0, "the arrow waits")
  Kit.finish()
end

local function answers()
  M.Message.showStay("Would you like to save the game?")
  U.wait(150)
  M.Boxes.yesNo(function() end)
  U.wait(10)
  shot("yes", 2)
  Kit.tap("down", 4)
  shot("no", 2)
  M.Boxes.reset()
  M.Boxes.multi(LONG, 0, function() end, { left = 1, top = 1 })
  U.wait(10)
  shot("many", 2)
  M.Boxes.reset()
  M.Message.closeStay()
  Kit.finish()
end

local function money()
  ui("money_box").show(0, 0, 123456)
  ui("coins_box").show(18, 1, 9999)
  U.wait(4)
  shot("money", 2)
  ui("money_box").hide()
  ui("coins_box").hide()
end

local function places()
  for _, place in ipairs(PLACES) do
    Kit.go(unpack(place))
    Kit.finish()
    talk(place[1]:sub(1, 2))
    answers()
    money()
  end
end

local function sign()
  Kit.go("EM_LITTLEROOT_TOWN", 15, 14, "up")
  Kit.finish()
  M.Message.setFrame("sign")
  M.Message.show("LITTLEROOT TOWN\n“A town that can't be shaded any hue.”")
  U.wait(150)
  shot("sign")
  Kit.finish()
  M.Message.setFrame(nil)
end

local function row(key)
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, found in ipairs(ui("option_rows").build(ctx)) do
    if found.id == "adv_across_the_sea." .. key then return found, ctx end
  end
end

-- The game's own, on CLASSIC: the POKéPAD's has a driver of its own, padshop.
local function shop()
  local menu, own, ctx = ui("shop_menu"), row("screens")
  own.step(ctx, 1)
  menu.show({ session = Kit.session(), items = { 4, 13, 22 } })
  U.wait(60)
  shot("shop", 2)
  Kit.tap("a", 90)
  shot("shop-list")
  Kit.tap("a", 90)
  shot("shop-many", 2)
  Kit.tap("a", 60)
  shot("shop-sure", 2)
  Kit.press("b", function() return not menu.open end, 12)
  U.wait(40)
  own.step(ctx, 1)
end

-- And so is the PC's, in padpc.
local function pc()
  local menu, own, ctx = ui("pc_menu"), row("screens")
  own.step(ctx, 1)
  menu.show({ session = Kit.session() })
  U.wait(60)
  shot("pc", 2)
  Kit.tap("down", 6)
  Kit.tap("a", 150)
  shot("pc-player", 2)
  Kit.tap("a", 60)
  shot("pc-items", 2)
  Kit.press("b", function() return not menu.open end, 12)
  U.wait(40)
  own.step(ctx, 1)
end

-- What Emerald's own scenes draw by themselves.
local function scenes()
  local scene = ui("rse.scene_kit")
  local menu, printed = scene.yesNo(20, 8), nil
  local layer = { draw = function()
    scene.birchDialogueFrame(2, 15, 27, 4)
    ui("frlg_font").draw("Do you choose this POKéMON?", 16, 121, { colors = scene.messageColors() })
    menu:draw()
    printed = scene.messageColors().bg[4]
  end }
  M.Stack.push("boxes", layer, { hideBelow = false })
  shot("scene", 2)
  equal(printed, 0, "the letters have no cell of their own")
  M.Stack.pop("boxes")
end

local function battle()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = 16, level = 5 }, {})
  check(Kit.press("a", function() return M.Battle._phase == "command" and M.BattleUi._mode == "menu" end, 400),
    "a battle")
  U.wait(30)
  shot("battle", 0)
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.finish()
end

local function classic()
  local own, ctx = row("boxes")
  if not check(own, "OPTIONS has TEXT BOXES") then return end
  own.step(ctx, 1)
  equal(own.value(ctx), "CLASSIC", "TEXT BOXES goes to")
  M.Message.showStay("Would you like to save the game?")
  M.Boxes.yesNo(function() end)
  U.wait(150)
  shot("classic", 0)
  equal(tips, 0, "arrows of ours")
  own.step(ctx, 1)
  shot("paper-again", 2)
  M.Boxes.reset()
  M.Message.closeStay()
end

return Kit.run("boxes", { setup, places, sign, shop, pc, scenes, battle, classic })
