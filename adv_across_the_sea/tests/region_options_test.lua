-- The page REGIONS of OPTIONS on the engine's own table of pages.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionOptions = Kit.module("RegionOptions")

local kept, isShown, wrapped = {}, true, nil
local save = {
  get = function(_, key, default) return kept[key] == nil and default or kept[key] end,
  set = function(_, key, value) kept[key] = value end,
}
local pages = { GROUPS = { { id = "group.battle" }, { id = "group.other" } },
  ORDER = { "first", "group.battle", "group.other" } }
local options = RegionOptions.new(save, function() return isShown end)
options:install(pages, { wrap = function(_, name, wrapper) wrapped = { name = name, call = wrapper } end })
local function rows() return wrapped.call(function(_, list) return list end, nil, { { id = "old" } }) end

t.equal(table.concat(pages.ORDER, " "), "first group.battle group.adv_across_the_sea group.other", "after the battle's")
t.equal(wrapped.name, "ui.options.rows", "the engine's hook")
local row = rows()[2]
t.equal(pages.GROUPS[3].members[1], row.id, "the page has the row")
t.equal(row.label .. " " .. row.value(), "LEVELS BY BADGES", "by badges unless the player says so")
row.step(nil, 1)
t.equal(options:get("levels") .. " " .. row.value(), "original ORIGINAL", "the other value")
row.step(nil, -1)
t.equal(options:get("levels"), "badges", "and back")
kept["option.levels"] = "nonsense"
t.equal(options:get("levels"), "badges", "a value nobody knows is the first")
isShown = false
t.equal(#rows(), 1, "no rows when another mod says the levels")

t.finish()
