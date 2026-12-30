-- What the poster and the JUKEBOX of a home open when they are talked to: a
-- page of ours on the engine's stack, over the map.  `page` has a
-- `screen` with its frame, view() and hear(input), and is told when it opens.
local HomePages = { NAMES = { "homeWins", "homeSongs" } }
HomePages.__index = HomePages

local LAYER, FRAME = "across_the_sea_home", 1 / 60

-- `engine`: Kit, Natives, Runtime and Stack; `pages`: by those names.
function HomePages.new(engine, pages)
  local self = setmetatable({ engine = engine, pages = pages }, HomePages)
  self.layer = {
    draw = function() if self.page then self.page.screen:draw(self.page:view()) end end,
    update = function(dt) if self.page then self.page.screen.frame:tick(dt or FRAME) end end,
    handleInput = function(input) if self.page then self:handleInput(input) end end,
  }
  return self
end

function HomePages:open(page, done)
  self.page, self.done, self.isStill = page, done, true
  page:open(self.engine.Runtime.getSession(), self)
  page.screen.frame:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function HomePages:sound(name) self.engine.Kit.playSe(name or "SE_SELECT") end

function HomePages:close()
  local done = self.done
  self.page, self.done = nil, nil
  self.engine.Stack.pop(LAYER)
  done()
end

-- The button that opened it, or that closed what was over it, does nothing
-- until it is let go.
function HomePages:handleInput(input)
  self.isStill = self.isStill and (input:isDown("a") or input:isDown("b"))
  if self.isStill then return end
  if input:wasPressed("b") then
    self:sound()
    return self:close()
  end
  self.page:hear(input, FRAME)
end

function HomePages:handlers()
  local out = {}
  for _, name in ipairs(HomePages.NAMES) do
    out[name] = function(ctx, adapters)
      return self.engine.Natives.yieldHost(ctx, adapters, function(done) self:open(self.pages[name], done) end)
    end
  end
  return out
end

return HomePages
