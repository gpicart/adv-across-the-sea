-- Runs a piece of the engine as if another game were being played, so that
-- its own code reads that game's import.  Everything is put back after it,
-- also when it fails.
local AsGame = {}

-- `engine`: GameVersion, Versions and Dataset.
local function switch(engine, game)
  engine.GameVersion.set(game)
  engine.Versions.select(game)
  engine.Dataset.mountExtractRoots()
end

function AsGame.run(engine, game, work)
  local playing = engine.GameVersion.get()
  switch(engine, game)
  local ok, result = pcall(work)
  switch(engine, playing)
  if not ok then error(result, 0) end
  return result
end

return AsGame
