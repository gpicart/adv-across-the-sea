-- New Bark Town's friend: Lyra, and Ethan only for who plays as her.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local NewBarkFriend = Kit.module("NewBarkFriend")

local played, result
local friend = NewBarkFriend.new({
  Space = {}, Flags = { setVar = function(_, _, _, value) result = value end },
}, { get = function() return played end })
local asked = friend:handlers()[NewBarkFriend.NAMES[1]]

for _, row in ipairs({ { nil, "lyra", 0 }, { "red", "lyra", 0 }, { "leaf", "lyra", 0 }, { "ethan", "lyra", 0 },
  { "lyra", "ethan", 1 } }) do
  played = row[1]
  t.equal(friend:name(), row[2], "whose friend is " .. row[2])
  t.check(asked({}) == false and result == row[3], "and what the scripts are told")
end
t.finish()
