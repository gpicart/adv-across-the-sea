-- The big Poké Ball before a trainer's battle in a cave (src/BigBall.lua), in
-- Hoenn, in Kanto and in Johto: whole and in the middle of the screen, once its waves
-- are still.  Its pictures are to be looked at: while it comes and when whole.
--
--   DRIVER_SPEED=1 tools/driver.sh adv_across_the_sea/tests/drivers/bigball.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M = Kit.M

local CAVES = { { "hoenn", "EM_GRANITE_CAVE_1F", 30, 12 }, { "kanto", "FR_MT_MOON_1F", 18, 30 },
  { "johto", "JO_SLOWPOKE_WELL_B1F", 12, 10 } }
local TRAINER = 265 -- ROXANNE: any whose POKéMON are stronger than the player's

local function transition() return require("src.core.game3.battle_transition") end

local function effect() return transition()._fx and transition()._fx.t or {} end

-- As wide and high as the engine's rows take a picture to be.
local function checkSize(region)
  local width, height = require("src.ui.game3.battle_transition_chrome").bigPokeball():getDimensions()
  Kit.check(width == 256 and height == 256, ("%s: the picture is %dx%d"):format(region, width, height))
end

local function look(cave)
  return function()
    local region = cave[1]
    Kit.go(cave[2], cave[3], cave[4])
    local foe = require("src.core.game3.scripting.trainers").foeFromId(TRAINER)
    M.Bridge.start(M.Runtime._mod, Kit.game, foe, { trainerId = TRAINER })
    Kit.waitFor(function() return transition().isActive() end)
    Kit.equal(transition()._transitionId, transition().ids().ID.BIG_POKEBALL, region .. ": the ball's turn")
    Kit.waitFor(function() return (effect().evb or 16) <= 8 end)
    Kit.shot("bigball-" .. region .. "-1")
    Kit.waitFor(function() return (effect().amp or 1) <= 0 end)
    Kit.shot("bigball-" .. region .. "-2")
    checkSize(region)
    Kit.waitFor(M.Battle.isActive)
    M.Bridge.finishPending("win")
    Kit.waitFor(function() return not M.Battle.isActive() end)
    Kit.finish()
  end
end

local function giveTeam() M.Party.giveMon(Kit.session(), 25, 5) end

return Kit.run("bigball", { giveTeam, look(CAVES[1]), look(CAVES[2]), Kit.inJohto(look(CAVES[3])) })
