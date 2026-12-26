-- The title screen: what arrives when, a button that cuts it short, and the
-- engine's own title still running under it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local TitleTimes, TitleScreen = Kit.module("TitleTimes"), Kit.module("TitleScreen")

local first = TitleTimes.at(0)
t.check(first.ship < -120 and first.big < -40 and first.small < -20, "nothing has arrived at first")
t.check(not first.press and first.shine == nil, "neither PRESS START nor the light")
local before = first
for frame = 1, 420 do
  local now = TitleTimes.at(frame)
  t.check(now.ship >= before.ship and now.big >= before.big and now.small >= before.small, "nothing goes back")
  t.check(now.shine == nil or (now.big == 0 and now.shine < TitleTimes.SHINE_FRAMES), "the light waits for the name")
  before = now
end
t.check(before.ship == 0 and before.big == 0 and before.small == 0, "all in place before START is listened to")
local cut = TitleTimes.at(30, 30)
t.check(cut.ship == 0 and cut.big == 0 and cut.small == 0 and cut.press, "a button brings everything at once")
local shown = 0
for frame = 500, 555 do shown = shown + (TitleTimes.at(frame, 500).press and 1 or 0) end
t.check(shown > 20 and shown < 56, "PRESS START blinks")
for frame = 0, 2000, 7 do
  local now = TitleTimes.at(frame)
  for _, name in ipairs({ "sea", "smoke", "foam" }) do
    t.check(now[name] >= 0 and now[name] < TitleTimes.FRAMES and now[name] % 1 == 0, name .. " has that picture")
  end
end

local palette = { y = 0, blendColor = 0x7FFF, active = false, fadeActive = function(self) return self.active end }
local updates, painted, veils, made = 0, {}, {}, 0
local Title = { new = function(machine)
  return { m = machine, phase = "init", update = function(self) updates = updates + 1; self.frames = updates end,
    draw = function() error("Emerald's own picture") end }
end }
TitleScreen.install(Title, function()
  made = made + 1
  return { draw = function(_, now) painted[#painted + 1] = now end,
    veil = function(amount, r) veils[#veils + 1] = { amount, r } end }
end)
local title = Title.new({ ppu = { palette = palette } })
title:draw()
t.check(veils[1][1] == 1 and veils[1][2] == 1, "white before the first fade")
title:update()
t.equal(updates, 1, "the engine's title runs")
title.phase = "phase3"
title:draw()
t.check(painted[2].press and veils[2][1] == 0, "PRESS START when the engine listens")
palette.active, palette.y, palette.blendColor = true, 8, 0
title:draw()
t.check(veils[3][1] == 0.5 and veils[3][2] == 0, "its fades are seen, in their colour")
Title.new({ ppu = { palette = palette } })
t.equal(made, 1, "the pictures are read once")
t.finish()
