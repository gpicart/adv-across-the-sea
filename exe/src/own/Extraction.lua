-- Fills a game's private cache from its ROM: clears the old one, runs the
-- engine's extraction on a thread of its own (src/import/ExtractThread.lua)
-- and writes the marker last, which is what says the cache is whole.
local Extraction = {}

local CacheContract = require("src.import.CacheContract")
local CacheFs = require("src.import.CacheFs")
local GameVersion = require("src.core.GameVersion")

local TREES = { "data/generated", "assets/generated" }
local PROGRESS, RESULT = "rom_import_progress", "rom_import_result"

-- Runs fn with the cache pointed at one game's folder.
local function inCacheOf(version, fn)
  local saved = CacheFs.prefix
  CacheFs.prefix = GameVersion.info(version).cachePrefix
  local ok, a, b = pcall(fn)
  CacheFs.prefix = saved
  if not ok then return nil, tostring(a) end
  return a, b
end

-- A folder of the save directory and all it holds.
local function removeSaved(path)
  local info = love.filesystem.getInfo(path)
  if not info then return end
  if info.type == "directory" then
    for _, child in ipairs(love.filesystem.getDirectoryItems(path)) do
      removeSaved(path .. "/" .. child)
    end
  end
  if not love.filesystem.remove(path) then error("could not remove the old cache: " .. path) end
end

-- The cache has two homes (the save directory, or beside the program when
-- it is a portable one); both are cleared.
function Extraction.clear(version)
  local prefix = GameVersion.info(version).cachePrefix
  return inCacheOf(version, function()
    for _, tree in ipairs(TREES) do
      removeSaved(prefix .. tree)
      CacheFs.removeTree(tree)
    end
    love.filesystem.remove(prefix .. CacheContract.MARKER_PATH)
    CacheFs.remove(CacheContract.MARKER_PATH)
    return true
  end)
end

-- rom = { data, sha1, version } (own/RomFile.lua).  A job, or nil and why.
function Extraction.start(rom)
  local cleared, why = Extraction.clear(rom.version)
  if not cleared then return nil, why end
  local progress, result = love.thread.getChannel(PROGRESS), love.thread.getChannel(RESULT)
  progress:clear()
  result:clear()
  local thread = love.thread.newThread("src/import/ExtractThread.lua")
  thread:start(rom.version, GameVersion.info(rom.version).cachePrefix, rom.data,
    PROGRESS, RESULT, rom.sha1)
  return { thread = thread, version = rom.version, sha1 = rom.sha1,
    progress = progress, result = result, fraction = 0, stage = "Reading the ROM" }
end

local function drainProgress(job)
  local message = job.progress:pop()
  while message do
    job.stage = message.stage
    job.fraction = message.progress / message.total
    message = job.progress:pop()
  end
end

local function finish(job)
  local ok, why = inCacheOf(job.version, function()
    return CacheContract.publish(job.version, CacheFs, job.sha1)
  end)
  if not ok then return "failed", "could not finish the game's data: " .. tostring(why) end
  job.fraction = 1
  return "done"
end

-- Once a frame: "working", "done", or "failed" and why.  job.stage and
-- job.fraction say how far it is.
function Extraction.poll(job)
  drainProgress(job)
  local result = job.result:pop()
  if not result then
    -- A thread that died says nothing on its channel.
    local died = job.thread:getError()
    if died then return "failed", tostring(died) end
    return "working"
  end
  if not result.ok then return "failed", tostring(result.error) end
  return finish(job)
end

function Extraction.isReady(version)
  return CacheContract.isReady(version, CacheFs)
end

return Extraction
