-- Running everywhere (src/RunAnywhere.lua): with the engine's own rules, on
-- a map that does not allow it and on the ground that does not.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RunAnywhere = Kit.module("RunAnywhere")

local player = { runningDisallowed = function() return true end }
function player.canDash(hasShoes) return hasShoes and not player.runningDisallowed(3, 4) end
t.equal(player.canDash(true), false, "the engine stops the player")
RunAnywhere.install(player)
t.equal(player.canDash(true), true, "with the shoes, nothing does")
t.equal(player.canDash(false), false, "without them, one walks")

t.finish()
