-- The big Poké Ball of the battles (src/BigBall.lua) against a stand-in for
-- LÖVE's drawing: the size it gets, and when it is made.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BigBall = Kit.module("BigBall")

local made, depth = 0, 0
local function picture(width, height)
  return { getDimensions = function() return width, height end, setFilter = function() end }
end
local graphics = {
  newCanvas = function(width, height)
    return { newImageData = function() return { width, height } end, release = function() end }
  end,
  newImage = function(data)
    made = made + 1
    return picture(data[1], data[2])
  end,
  push = function() depth = depth + 1 end,
  pop = function() depth = depth - 1 end,
}
for _, name in ipairs({ "reset", "setCanvas", "clear", "setBlendMode", "draw" }) do graphics[name] = function() end end

local current
local chrome = { bigPokeball = function() return current end }
BigBall.install(chrome, graphics)

t.equal(chrome.bigPokeball(), nil, "no picture, none")
current = picture(240, 160)
local whole = chrome.bigPokeball()
local width, height = whole:getDimensions()
t.equal(width, 256, "as wide as the engine's rows ask")
t.equal(height, 256, "and as high")
t.equal(depth, 0, "the drawing it interrupts goes on as it was")
t.equal(chrome.bigPokeball(), whole, "the same one the next frame")
t.equal(made, 1, "made once")
current = picture(240, 160)
t.check(chrome.bigPokeball() ~= whole, "another when the engine reads its pictures again")
current = picture(256, 256)
t.equal(chrome.bigPokeball(), current, "one that fits is left alone")

t.finish()
