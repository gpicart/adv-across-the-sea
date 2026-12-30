-- The houses of the player's by the hour: what their windows show, the lamp,
-- and that their colours are few enough.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BlockFiles, HomeHours, HomeLight = Kit.module("BlockFiles"), Kit.module("HomeHours"), Kit.module("HomeLight")
local Homes, RoomBlocks = Kit.module("Homes"), Kit.module("RoomBlocks")
local MOST = 240

local function painted(place, part)
  local blocks = RoomBlocks.new(place)
  blocks.part = part
  return blocks:painter({})
end

local function sum(color) return color % 32 + math.floor(color / 32) % 32 + math.floor(color / 1024) end

local function colors(room)
  local seen, count = {}, 0
  for _, layer in ipairs({ room.under, room.over }) do
    for _, color in pairs(layer) do
      if not seen[color] then seen[color], count = true, count + 1 end
    end
  end
  return count
end

local function isSame(a, b)
  for at, color in pairs(a.under) do
    if b.under[at] ~= color then return false end
  end
  return true
end

for _, place in ipairs(Homes.places) do
  if place.decor then
    local by = {}
    for _, part in ipairs({ "morning", "day", "evening", "night" }) do
      by[part] = painted(place, part)
      t.check(colors(by[part]) <= MOST * 2 / 3, place.id .. " leaves colours for the decorations: " .. part)
    end
    t.check(isSame(painted(place), by.day), place.id .. ": day without an hour")
    t.check(not by.day.lit and not by.morning.lit, "with the colours of always")
    local night, day, wide = by.night, by.day, by.night.width
    local lamp = night.lit.lamp
    local corner = 150 * wide + (lamp.x < wide / 2 and wide - 4 or 4)
    t.check(sum(night.under[corner]) < sum(day.under[corner]), "dark far from the lamp")
    local shade = (lamp.y + 2) * wide + lamp.x + 3
    t.check(sum(night.under[shade]) > sum(day.under[shade]), "whose shade shines")
    local pane = night.lights[1]
    local glass = (pane.y + 1) * wide + pane.x + 1
    t.check(sum(night.under[glass]) < sum(day.under[glass]) / 2, "and the sky is dark")
    t.check(night.lit:isGlass(pane.x, pane.y) and not night.lit:isGlass(pane.x - 1, pane.y), "in the panes alone")
    local piece = night.lit:on({ [0] = 32767 }, wide - 16, 144)
    t.check(sum(piece[0]) < sum(32767), "what is put in the room is as dark")
  end
end

t.equal(HomeHours.of("another"), HomeHours.of("day"), "a part of the day that is not known")
t.equal(HomeLight.new("day", {}, nil), nil, "by day nothing changes")
t.equal(HomeLight.new("evening", {}, { x = 0, y = 0, w = 1, h = 1 }).lamp, nil, "the lamp is for the night")

-- With no room for more colours, the most like one.
local files = BlockFiles.new("room")
for color = 1, MOST do files:index(color * 33) end
t.check(not pcall(files.index, files, 5), "a map says so")
files.settles = true
t.equal(files:index(33 * 7 + 1), files:index(33 * 7), "a room settles for one like it")
t.equal(files.used, MOST, "and has no more")

t.finish()
