-- PUT AWAY has its cursor again after a decoration is put away.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local PutAwayCursor = Kit.module("PutAwayCursor")
local t = Kit.new()

local updates = 0
local screen = { update = function(step) updates = updates + step end }
PutAwayCursor.install(screen)
screen.update(1)
t.equal(updates, 1, "no decoration in hand, and the engine's own goes on")

screen.mode = { kind = "putaway", hideCursor = true, avatarDX = 1, avatarDY = 0 }
for _, state in ipairs({ "printing", "yesno", "fading", "wait_press" }) do
  screen.state = state
  screen.update(1)
  t.check(screen.mode.hideCursor and screen.mode.avatarDX == 1, "hidden while it asks: " .. state)
end
screen.state = "putaway"
screen.update(1)
t.check(not screen.mode.hideCursor, "there to look for the next one")
t.check(not screen.mode.avatarDX and not screen.mode.avatarDY, "with the player beside it")
t.equal(updates, 6, "every step reaches the engine")

t.finish()
