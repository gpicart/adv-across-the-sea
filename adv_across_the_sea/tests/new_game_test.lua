-- NEW GAME: the cards, going back, and the opening of the one that is chosen.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionChoice, NewGame = Kit.module("RegionChoice"), Kit.module("NewGame")
local RegionOpening = Kit.module("RegionOpening")

local fading = 0
local engine = {
  PalFade = { ALL = 1, BLACK = 0, new = function()
    return { beginFade = function() fading = 2 end, updateFade = function() fading = math.max(0, fading - 1) end,
      fadeActive = function() return fading > 0 end }
  end },
  Kit = { playSe = function() end, stepper = function()
    return { collect = function(self, input) self.new = input end,
      run = function(self, _, frame) return frame({ new = self.new }) end }
  end },
}
-- Presses each button once the screen listens, and what it answers.
local function press(screen, ...)
  local answer
  for _, button in ipairs({ ... }) do
    for _ = 1, 3 do answer = answer or screen:update({}, 0) end
    answer = answer or screen:update({ [button] = true }, 0)
  end
  for _ = 1, 3 do answer = answer or screen:update({}, 0) end
  return answer
end
local cards = { { name = "KANTO" }, { name = "HOENN" } }
local function choose() return RegionChoice.new(cards, engine) end

t.equal(press(choose(), "a"), 1, "the first card")
t.equal(press(choose(), "right", "a"), 2, "the second")
t.equal(press(choose(), "right", "right", "left", "left", "a"), 1, "no further than the ends")
t.equal(press(choose(), "right", "b"), 0, "back")
t.equal(press(choose(), "right"), nil, "nothing chosen yet")
local screen = choose()
t.equal(screen:update({ a = true }, 0), nil, "deaf while it appears")
t.check(screen:left(1) == 2 and screen:left(2) == 16, "two cards in the middle of the screen")

local told = {}
local function story(name)
  return { card = { name = name }, begin = function(state, context)
    told[#told + 1] = name .. state .. context
    return { update = function() return "done " .. name end, draw = function() end,
      destroy = function() told[#told + 1] = "end" end }
  end }
end
local function start() return NewGame.new({ story("KANTO"), story("HOENN") }, choose, "s", "c") end
t.equal(press(start(), "b"), "menu", "B goes back to the main menu")
local game = start()
t.equal(press(game, "right", "a"), "done HOENN", "the opening's own answer")
game:destroy()
t.equal(table.concat(told, " "), "HOENNsc end", "told once, as the title screen began it, and closed")
start():destroy()
t.equal(#told, 2, "closing it before choosing is fine")

local naming = { templateFromManifest = function(_, name) return name end }
RegionOpening.wrapNaming(naming)
t.equal(naming.templateFromManifest({}, "RIVAL"), "PLAYER", "the rival's name is written like the player's")
t.equal(naming.templateFromManifest({}, "BOX"), "BOX", "the others as always")
t.finish()
