-- The player's Emerald saves in gen1recomp's own folder, which is beside
-- ours: found, and copied into ours when the player says so.  Their folder
-- is only read, with the engine's own file functions for any path.  Asked once: own/Boarding.lua does the asking.
local OldSaves = {}

local SaveData = require("src.core.SaveData")

local THEIRS = "pokemon-love2d"       -- gen1recomp's save folder
local ASKED = "old-saves-asked"       -- written once the player has answered
local OURS = "emerald"                -- every save is played as plain Emerald here

-- Where saves may be, the likeliest first: this package's own cartridge, the
-- normal Emerald, the other cartridge.  `key` is the engine's name for them.
local function places(identity)
  local complete = identity:find("complete", 1, true) ~= nil
  local mine = { key = "cart_across_the_sea", label = "A TALE ACROSS THE SEA" }
  local other = { key = "cart_across_the_sea_complete", label = "THE COMPLETE CARTRIDGE" }
  if complete then mine, other = other, mine end
  return { mine, { key = "emerald", label = "EMERALD" }, other }
end

local function flatName(key)
  return key == OURS and "save_emerald.lua" or ("save_" .. key .. ".lua")
end

local function exists(path)
  local file = SaveData.openNative(path, "rb")
  if file then file:close() end
  return file ~= nil
end

-- { from, to } for each save file of a place under `root`, their folder: its
-- slots, and the one file the engine used before it had slots.
local function files(root, key)
  local list = {}
  for _, name in ipairs(SaveData.listNative(root .. "/saves/" .. key) or {}) do
    if name:match("^slot%d+%.lua") then
      list[#list + 1] = { from = root .. "/saves/" .. key .. "/" .. name, to = "saves/" .. OURS .. "/" .. name }
    end
  end
  for _, ending in ipairs({ "", ".bak" }) do
    local from = root .. "/" .. flatName(key) .. ending
    if exists(from) then list[#list + 1] = { from = from, to = flatName(OURS) .. ending } end
  end
  return list
end

-- What each mod keeps beside a save, whole: it is filed by playthrough.
local function tree(from, to, list)
  for _, name in ipairs(SaveData.listNative(from) or {}) do
    local path = from .. "/" .. name
    if SaveData.isDirNative(path) then
      tree(path, to .. "/" .. name, list)
    else
      list[#list + 1] = { from = path, to = to .. "/" .. name }
    end
  end
  return list
end

-- gen1recomp's folder, beside ours; nil when ours is that one.
local function theirFolder()
  if love.filesystem.getIdentity() == THEIRS then return nil end
  local ours = love.filesystem.getSaveDirectory():gsub("[/\\]+$", "")
  local parent = ours:match("^(.*)[/\\][^/\\]+$")
  return parent and (parent .. "/" .. THEIRS)
end

local function haveSaves()
  return love.filesystem.getInfo(flatName(OURS), "file") ~= nil
    or #love.filesystem.getDirectoryItems("saves/" .. OURS) > 0
end

-- { key, label } of the saves to offer, or nil: none are there, ours has
-- one already, or the player answered before.
function OldSaves.offer()
  local root = theirFolder()
  if not root or love.filesystem.getInfo(ASKED) or haveSaves() then return nil end
  for _, place in ipairs(places(love.filesystem.getIdentity())) do
    if #files(root, place.key) > 0 then return place end
  end
end

function OldSaves.answered()
  love.filesystem.write(ASKED, "asked\n")
end

local function copy(file)
  local source = SaveData.openNative(file.from, "rb")
  if not source then return false end
  local data = source:read("*a")
  source:close()
  local folder = file.to:match("^(.*)/[^/]+$")
  if folder then love.filesystem.createDirectory(folder) end
  return data ~= nil and love.filesystem.write(file.to, data)
end

-- Copies a place's saves into ours.  How many files, or nil and why not.
function OldSaves.bring(place)
  local root = theirFolder()
  local list = files(root, place.key)
  tree(root .. "/mod_storage/" .. OURS, "mod_storage/" .. OURS, list)
  for _, file in ipairs(list) do
    if not copy(file) then return nil, "could not copy " .. file.to end
  end
  return #list
end

return OldSaves
