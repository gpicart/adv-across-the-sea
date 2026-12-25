-- A script of Kanto as Emerald runs it, and what goes with the scripts.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local RegionScripts, RegionBundle = Kit.module("RegionScripts"), Kit.module("RegionBundle")

local function row(source) return RegionScripts.row(kanto, numbers, source) end

local flag = { op = "setflag", 0x247, flag = 0x247 }
t.check(row(flag)[1] == 0x2247 and row(flag).flag == 0x2247, "a flag, in both places it is written")
t.equal(flag[1], 0x247, "the import's own step is left as it was")
t.equal(row({ op = "setvar", 0x4055, 1, var = 0x4055 })[1], 0x4055, "a variable is moved when it is written")
t.equal(row({ op = "goto", 1, target = "g3:1" }).target, "kanto:g3:1", "where a script goes on")
local battle = row({ op = "trainerbattle", 414, trainer = 414, type = 0, defeatText = "g3:9", localId = 3 })
t.check(battle.trainer == 8414 and battle.defeatText == "kanto:g3:9" and battle.localId == 3, "a battle")
t.equal(row({ op = "callstd", 4, std = 4 }).std, "kanto:4", "a shared script")
t.equal(row({ op = "callstd_if", 1, 5 })[2], "kanto:5", "a shared script, sometimes")
t.equal(row({ op = "warp", 3, 5, 255, 1, 2 })[1], 303, "a warp")
t.equal(row({ op = "hideobjectat", 255, 2, 0 })[2], 302, "someone hidden on a map")
t.equal(row({ op = "special", 148, id = 148 }).id, 20148, "a special")
t.equal(row({ op = "multichoice", 1, 2, 30, 0 })[3], 1030, "a list")
local word = row({ op = "bufferstdstring", 2, 24 })
t.check(word.op == "bufferstring" and word[2] == "kanto:stdstring:24", "a standard word")
t.equal(row({ op = "bufferstdstring", 2, 0x8004 })[2], 0x8004, "a standard word named by a variable")
t.equal(row({ op = "setworldmapflag", 2207 }).op, "setflag", "a place seen")
local list = RegionScripts.list(kanto, numbers, { { op = "checkitemtype", 0x8000 }, { op = "end" } })
t.check(#list == 3 and list[2].op == "special" and list[3].op == "end", "the pocket is renumbered after asking")

-- The bundle.
local bundle = { scripts = {}, text = { gText_Yes = "own" }, movements = {} }
RegionBundle.addScripts(kanto, numbers, { ["std:4"] = {}, ["g3:1"] = {}, EventScript_PC = {} }, bundle)
t.check(bundle.scripts["std:kanto:4"] and bundle.scripts["kanto:g3:1"] and bundle.scripts["kanto:EventScript_PC"],
  "scripts have names of their own")
RegionBundle.addTexts(kanto, { ["g3:1"] = "a", gText_Yes = "b", gText_Kanto = "c" }, bundle.text, true)
t.check(bundle.text["kanto:g3:1"] == "a" and bundle.text["g3:1"] == nil, "so have texts")
t.check(bundle.text.gText_Yes == "own" and bundle.text.gText_Kanto == "c", "Emerald keeps its own")
local marts = {}
RegionBundle.addMarts(kanto, { [5] = { key = "g3:5", ptr = 5, items = { 13 } } }, marts)
t.check(marts["kanto:g3:5"].items[1] == 13 and marts[5] == nil, "a shop")
local lists, prizes = { [14] = "own" }, { COLUMNS = { [14] = "wide" }, NAME_SMALL = {} }
RegionBundle.addLists(numbers, { [14] = "prizes" }, lists, prizes)
t.check(lists[14] == "own" and lists[1014] == "prizes" and prizes.COLUMNS[1014] == "wide", "a list")
t.finish()
