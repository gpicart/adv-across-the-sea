-- The SLOWPOKE WELL: by its water one gets down to the lake under it and to all
-- that is there; walking, only to where TEAM ROCKET was.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")

local first, deep = Kit.module("PlaceSlowpokeWell"), Kit.module("PlaceWellDeep")
local IN = { 21, 19 } -- from Azalea Town
Reach.everything(t, { [first.id] = first, [deep.id] = deep }, first, IN[1], IN[2])

local dry = Reach.reached({ grid = first.grid:gsub("O", "#") }, IN[1], IN[2])
t.check(not dry["11,15"], "nobody walks to the way down")
for _, who in ipairs(first.people) do
  t.check(Reach.near(dry, who[2], who[3]), "one walks to " .. (who.name or who[1]))
end

t.finish()
