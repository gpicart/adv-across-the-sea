-- exe/src/own/OldSaves.lua against a pretend disk: gen1recomp's folder
-- beside ours, read with the engine's file functions, written with LOVE's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()

local HOME = "/home/love"
local theirs, ours, identity = {}, {}, "tales-across-the-sea"

local function children(disk, folder)
  local names, seen = {}, {}
  for path in pairs(disk) do
    local name = path:sub(1, #folder + 1) == folder .. "/" and path:sub(#folder + 2):match("^[^/]+")
    if name and not seen[name] then seen[name] = true names[#names + 1] = name end
  end
  table.sort(names)
  return names
end

package.loaded["src.core.SaveData"] = {
  listNative = function(folder) return children(theirs, folder) end,
  isDirNative = function(path) return theirs[path] == nil and #children(theirs, path) > 0 end,
  openNative = function(path)
    if not theirs[path] then return nil end
    return { read = function() return theirs[path] end, close = function() end }
  end,
}
love = { filesystem = {
  getIdentity = function() return identity end,
  getSaveDirectory = function() return HOME .. "/" .. identity end,
  getInfo = function(path) return ours[path] and { type = "file" } or nil end,
  getDirectoryItems = function(folder) return children(ours, folder) end,
  createDirectory = function() return true end,
  write = function(path, data) ours[path] = data return true end,
} }
local OldSaves = dofile("exe/src/own/OldSaves.lua")

local function their(path, data) theirs[HOME .. "/pokemon-love2d/" .. path] = data end
local function fresh(name)
  theirs, ours, identity = {}, {}, name or "tales-across-the-sea"
end

fresh()
t.equal(OldSaves.offer(), nil, "nothing of theirs, nothing to offer")

their("saves/emerald/slot1.lua", "one")
their("saves/emerald/slot1.lua.bak", "one before")
their("saves/emerald/notes.txt", "not a save")
their("mod_storage/emerald/abc/adv_across_the_sea/auto.bin", "copy")
their("saves/red/slot1.lua", "another game")
local before = {}
for path, data in pairs(theirs) do before[path] = data end
local place = OldSaves.offer()
t.equal(place and place.key, "emerald", "plain Emerald's saves are offered")
t.equal(OldSaves.bring(place), 3, "two slot files and what the mod kept")
t.equal(ours["saves/emerald/slot1.lua"], "one", "the slot")
t.equal(ours["saves/emerald/slot1.lua.bak"], "one before", "its spare")
t.equal(ours["mod_storage/emerald/abc/adv_across_the_sea/auto.bin"], "copy", "the mod's storage")
t.equal(ours["saves/emerald/notes.txt"], nil, "only saves")
t.equal(ours["saves/red/slot1.lua"], nil, "only Emerald")
for path, data in pairs(before) do t.equal(theirs[path], data, "theirs is as it was: " .. path) end
t.equal(OldSaves.offer(), nil, "with saves of ours it does not ask")

fresh()
their("saves/emerald/slot1.lua", "plain")
their("saves/cart_across_the_sea/slot2.lua", "cartridge")
their("saves/cart_across_the_sea_complete/slot3.lua", "complete")
t.equal(OldSaves.offer().key, "cart_across_the_sea_complete", "the cartridge with the same mods comes first")
OldSaves.bring(OldSaves.offer())
t.equal(ours["saves/emerald/slot3.lua"], "complete", "and is played as plain Emerald here")
t.equal(ours["saves/emerald/slot1.lua"], nil, "one place, not a mix")
theirs[HOME .. "/pokemon-love2d/saves/cart_across_the_sea_complete/slot3.lua"] = nil
theirs[HOME .. "/pokemon-love2d/saves/emerald/slot1.lua"] = nil
ours = {}
t.equal(OldSaves.offer().key, "cart_across_the_sea", "the other cartridge comes last")

fresh()
their("save_emerald.lua", "the one file of old")
t.equal(OldSaves.offer().key, "emerald", "the save from before slots is found")
OldSaves.bring(OldSaves.offer())
t.equal(ours["save_emerald.lua"], "the one file of old", "and copied as it is")

fresh()
their("saves/emerald/slot1.lua", "one")
OldSaves.answered()
t.equal(OldSaves.offer(), nil, "asked once")

fresh("pokemon-love2d")
their("saves/emerald/slot1.lua", "one")
t.equal(OldSaves.offer(), nil, "never from its own folder")

t.finish()
