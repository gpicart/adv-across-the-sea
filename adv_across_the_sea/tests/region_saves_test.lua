-- What the file of a save made in Kanto says, with this mod and without it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionSaves = Kit.module("RegionSaves")

local ID = "adv_across_the_sea"
local function owns(map) return map ~= nil and map:sub(1, 3) == "FR_" end
local file
local saveData = {
  save = function(save) file = save; return true end,
  load = function() return file, "tmp" end,
}
RegionSaves.install(ID, saveData, owns, {
  get = function(id) return { map = "EM_BED_" .. id, x = 4, y = 2 } end,
})

local function newSave()
  return {
    gender = 1, map = "FR_PALLET", x = 6, y = 8, facing = "up", surfing = true, healMap = "FR_PEWTER", healX = 7,
    healY = 4, escapeWarp = { map = "FR_ROUTE_4" }, dynamicWarp = { map = "EM_A" }, flags = { [0x2820] = true },
    modData = { other = { a = 1 }, [ID] = { mine = 2 } }, meta = { mods = { { id = ID } } },
  }
end

local save = newSave()
t.equal(saveData.save(save), true, "it is written")
t.check(file.map == "EM_BED_2" and file.x == 4 and file.y == 2 and file.surfing == nil,
  "at home in Hoenn")
t.check(file.healMap == "EM_BED_2" and file.escapeWarp == nil and file.dynamicWarp.map == "EM_A",
  "and nowhere in Kanto")
t.check(file.flags[0x2820] and file.modData.other.a == 1 and file.modData[ID].mine == 2, "with all the rest")
t.check(save.map == "FR_PALLET" and save.surfing and save.modData[ID].places == nil, "the game itself goes on in Kanto")

local loaded, why = saveData.load()
t.check(loaded.map == "FR_PALLET" and loaded.x == 6 and loaded.facing == "up" and loaded.surfing, "read back in Kanto")
t.check(loaded.healMap == "FR_PEWTER" and loaded.escapeWarp.map == "FR_ROUTE_4", "with its nurse and its way out")
t.check(loaded.modData[ID].places == nil and why == "tmp", "and nothing left over")

-- Saved again by Emerald alone.
saveData.save(newSave())
file.map, file.meta = "EM_LITTLEROOT", { mods = {} }
loaded = saveData.load()
t.check(loaded.map == "EM_LITTLEROOT" and loaded.healMap == "EM_BED_2", "whoever moved without the mod stays there")
t.check(loaded.modData[ID].places == nil, "and Kanto's place is forgotten")

save = { map = "EM_A", healMap = "EM_A", modData = {} }
saveData.save(save)
t.check(file == save, "a save in Hoenn is written as it is")
file = nil
t.equal(saveData.load(), nil, "no save")
t.finish()
