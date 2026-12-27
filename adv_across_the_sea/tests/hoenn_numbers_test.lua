-- The numbers of the trainers of Hoenn beaten before Match Call: who is
-- added, what is said, and that it is once in each save.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local HoennNumbers = Kit.module("HoennNumbers")

local LEADER, REGISTERED = 65, 1000
local flags, kept, events, shown, isOn, isFree, isPad

local function reset(beaten)
  flags, kept, events, shown = {}, {}, {}, {}
  isOn, isFree, isPad = true, true, true
  for _, number in ipairs(beaten) do flags[number + 1] = true end
end

local engine = {
  Runtime = { getSession = function() return {} end },
  Rematch = {
    SPECIAL_TRAINER_START = 64,
    trainerIds = function(number) return { number + 1 } end,
    registeredFlagId = function(_, number) return REGISTERED + number end,
    hasTrainerBeenFought = function(_, id) return flags[id] == true end,
    flag = function(_, id) if type(id) == "string" then return isOn end return flags[id] == true end,
    setFlag = function(_, id, on) flags[id] = on end,
  },
  StepEvents = { busy = function() return #events > 0 end,
    queueEvent = function(event) events[#events + 1] = event end },
  Field = { lock = function() end, unlock = function() end },
  Audio = { playFanfare = function() end },
  Message = { show = function(words, options) shown[#shown + 1] = words options.done() end },
}
local save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
local game = { quickSaveAllowed = function() return isFree end }

-- Some time of the game, with what it queues.
local function play()
  local numbers = HoennNumbers.new(engine, save, function() return isPad end)
  for _ = 1, 60 do
    numbers:tick(game)
    local event = table.remove(events)
    if event then event.run(function() end) end
  end
end

reset({ 0, 34, 63, LEADER })
isOn = false
play()
t.equal(#shown, 0, "nothing before Match Call")
t.check(not flags[REGISTERED], "and nobody is added")
isOn, isFree = true, false
play()
t.equal(#shown, 0, "nor in the middle of a scene")
isFree = true
play()
t.equal(table.concat(shown, "|"), "The numbers of 3 trainers you beat\nin HOENN are now in the PHONE!", "one message")
t.check(flags[REGISTERED] and flags[REGISTERED + 34] and flags[REGISTERED + 63], "all of those beaten")
t.check(not flags[REGISTERED + 1], "not those who were not")
t.check(not flags[REGISTERED + LEADER], "nor a LEADER, whose number is the story's")
flags[2] = true
play()
t.equal(#shown, 1, "once in each save")
t.check(not flags[REGISTERED + 1], "and then the game's own rule goes on")

reset({ 5, 6 })
flags[REGISTERED + 5], isPad = true, false
play()
t.equal(shown[1], "The number of a trainer you beat\nin HOENN is now in the POKéNAV!", "only the one who was missing")

reset({})
play()
t.equal(#shown, 0, "with nobody beaten there is nothing to say")

t.finish()
