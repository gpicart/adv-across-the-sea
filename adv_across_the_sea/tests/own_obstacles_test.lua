-- Johto's trees, rocks and boulders: Kanto's scripts with Johto's badges
-- (src/OwnObstacles.lua).
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local OwnObstacles, Johto = Kit.module("OwnObstacles"), Kit.module("Johto")
local t = Kit.new()
local TREE, BOULDER = "OBJ_EVENT_GFX_CUT_TREE", "OBJ_EVENT_GFX_PUSHABLE_BOULDER"
local KANTOS_BADGE, IN_USE = 10273, 10245

local kantos = { { op = "lockall" }, { op = "checkflag", [1] = KANTOS_BADGE, flag = KANTOS_BADGE },
  { op = "checkflag", [1] = IN_USE, flag = IN_USE }, { op = "end" } }
local bundle = { scripts = { theirs = kantos }, events = {
  FR_ROUTE_2 = { objects = { { graphicsId = 1, scriptKey = "somebody" }, { graphicsId = 95, scriptKey = "theirs" } } },
  FR_SEAFOAM_ISLANDS_1F = { objects = {} } } }
local out = { scripts = {} }
local obstacles = OwnObstacles.new(Johto, bundle, function(who) return who == TREE and 95 or 97 end, out)

local key = obstacles:scriptOf(TREE)
local rows, badge = out.scripts[key], Johto.flags + Johto.story.flags.HIVE_BADGE
t.equal(#rows, #kantos, "the whole script")
t.check(rows[2][1] == badge and rows[2].flag == badge, "asks for Johto's badge")
t.equal(rows[3].flag, IN_USE, "and leaves the other flags")
t.equal(kantos[2].flag, KANTOS_BADGE, "Kanto's own stays")
t.equal(obstacles:scriptOf(TREE), key, "one script for all the trees")
t.equal(obstacles:scriptOf("OBJ_EVENT_GFX_LASS"), nil, "nobody else has one")
t.check(not pcall(obstacles.scriptOf, obstacles, BOULDER), "a map without one is told")

t.finish()
