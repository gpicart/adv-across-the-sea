-- Voxel Diorama, a mod of Tooandorisu's that shows the map in three
-- dimensions, with the regions: it reads the roofs, the rocks and the trees of
-- the open game, which on a map of Kanto or Johto are FireRed's.
local VoxelDiorama = { ID = "voxel_world_gen3" }

-- Where it works: it changes these when the game is ready, so this comes after.
local DRAWING = {
  { "FieldView", "draw" },
  { "Renderer", "beginWorldPass" }, { "Renderer", "endWorldPass" }, { "Renderer", "endFrame" },
}

-- `engine`: FieldView, Renderer and Map; `rules` is src/RegionRules.lua.
function VoxelDiorama.install(engine, rules)
  local function here() return engine.Map.current end
  for _, step in ipairs(DRAWING) do rules:wrap(engine[step[1]], step[2], here) end
end

return VoxelDiorama
