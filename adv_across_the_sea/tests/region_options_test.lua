-- The pages REGIONS and COMFORT of OPTIONS on the engine's own table of pages.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionOptions = Kit.module("RegionOptions")

local kept, isShown, wrapped = {}, true, nil
local save = {
  get = function(_, key, default) return kept[key] == nil and default or kept[key] end,
  set = function(_, key, value) kept[key] = value end,
}
local pages = { GROUPS = { { id = "group.speed" }, { id = "group.battle" } },
  ORDER = { "group.speed", "group.battle", "group.other" } }
local options = RegionOptions.new(save, { levels = function() return isShown end })
options:install(pages, { wrap = function(_, name, wrapper) wrapped = { name = name, call = wrapper } end })
local function rows() return wrapped.call(function(_, list) return list end, nil, { { id = "old" } }) end

t.equal(table.concat(pages.ORDER, " "),
  "group.speed group.adv_across_the_sea_comfort group.battle group.adv_across_the_sea group.other",
  "where the pages go")
t.equal(wrapped.name, "ui.options.rows", "the engine's hook")
local pad, screens, boxes, row, lock, free = unpack(rows(), 2, 7)
t.equal(table.concat(pages.GROUPS[3].members, " "),
  table.concat({ pad.id, screens.id, boxes.id, row.id, lock.id }, " "), "the page has the rows")
t.equal(pages.GROUPS[4].members[1], free.id, "and COMFORT its own")
t.equal(lock.label .. " " .. lock.value(), "REGION LOCK OFF", "nobody is locked unless the player asks")
t.equal(#pages.GROUPS[3].members + #pages.GROUPS[4].members, #rows() - 1, "each row is on one")
t.equal(free.label .. " " .. free.value(), "FREE HM ON", "nobody has to know an HM unless the player says so")
kept["option.freeHm"] = "off"
t.equal(free.value(), "OFF", "a save where the player chose OFF keeps it")
kept["option.freeHm"] = nil
t.equal(pad.label .. " " .. pad.value(), "MENU POKéPAD", "START is the POKéPAD unless the player says so")
t.equal(screens.label .. " " .. screens.value(), "SCREENS POKéPAD", "and so are the bag and the rest")
t.equal(boxes.label .. " " .. boxes.value(), "TEXT BOXES PAPER", "boxes are paper")
t.equal(row.label .. " " .. row.value(), "LEVELS BY BADGES", "by badges unless the player says so")
row.step(nil, 1)
t.equal(options:get("levels") .. " " .. row.value(), "original ORIGINAL", "the other value")
row.step(nil, -1)
t.equal(options:get("levels"), "badges", "and back")
kept["option.levels"] = "nonsense"
t.equal(options:get("levels"), "badges", "a value nobody knows is the first")
local count = #rows()
isShown = false
t.equal(#rows(), count - 1, "no LEVELS when another mod says them, and still MENU")

t.finish()
