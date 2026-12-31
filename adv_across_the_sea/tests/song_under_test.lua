-- The song that goes on under the jingle of an item.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local SongUnder = Kit.module("SongUnder")

local ITEM, BADGE = 370, 371
local isHere, pauses = true, 0
local audio = { _duck = 1, applyGain = function() end, resolveSong = function(id) return id end }
function audio.pauseBgm() pauses = pauses + 1 end
function audio.playFanfare()
  if not audio._fanfareActive then audio.pauseBgm() end
  audio._fanfareActive, audio._fanfareFrames = true, 160
end
function audio.update() end
SongUnder.new(audio, { [ITEM] = true }, function() return isHere end):install()
local function frames(count) for _ = 1, count do audio.update(1 / 60) end end
local function finish()
  audio._fanfareActive = false
  frames(60)
end

audio.playFanfare(ITEM)
t.equal(pauses, 0, "the song goes on")
frames(30)
t.equal(audio._duck, 0.5, "softer")
audio.playFanfare(ITEM)
t.equal(pauses, 0, "under one after the other")
audio._fanfareFrames = 40
frames(5)
t.check(audio._duck > 0.5 and audio._duck < 1, "it comes back little by little")
finish()
t.equal(audio._duck, 1, "to what it was")

audio.playFanfare(BADGE)
t.equal(pauses, 1, "any other jingle stops it")
frames(30)
t.equal(audio._duck, 1, "and leaves its volume alone")
audio.playFanfare(ITEM)
frames(30)
t.equal(audio._duck, 1, "that of an item too, when it was stopped already")
finish()

audio.playFanfare(ITEM)
audio.playFanfare(BADGE)
t.equal(pauses, 2, "it stops when another cuts in")
finish()

audio.playFanfare(ITEM)
audio._duck, audio._duckRestore = 0.33, true
frames(30)
t.equal(audio._duck, 0.33, "a cry has its own volume")
audio._duckRestore = false
finish()
t.equal(audio._duck, 1, "and all ends as it was")

isHere = false
audio.playFanfare(ITEM)
t.equal(pauses, 3, "in the other regions it stops, as in their games")

t.finish()
