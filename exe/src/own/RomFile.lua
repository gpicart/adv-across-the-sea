-- A ROM file the player gives: read it, take it out of a .zip, and tell which
-- game it is by its SHA-1.  Nothing here writes; own/Extraction.lua does.
local RomFile = {}

local MIB = 1024 * 1024
-- Game Boy, Game Boy Color and Game Boy Advance carts the engine knows.
local SIZES = { [MIB] = true, [2 * MIB] = true, [16 * MIB] = true }

function RomFile.sha1(data)
  local digest = love.data.hash("sha1", data)
  if type(digest) == "userdata" and digest.getString then digest = digest:getString() end
  return love.data.encode("string", "hex", digest)
end

-- The bytes of a file anywhere on the disk, or nil and why not.
function RomFile.read(path)
  local file, why = require("src.core.SaveData").openNative(path, "rb")
  if not file then return nil, why or "The file could not be opened." end
  local data = file:read("*a")
  file:close()
  return data
end

local function isRomName(name)
  return type(name) == "string" and name:lower():match("%.gb[ac]?$") ~= nil
end

-- A .zip or .7z holding one ROM gives that ROM; anything else is returned as
-- it came.  nil and the reason when the archive has no ROM in it.
local function unpacked(data, name)
  local RomArchive = require("src.import.RomArchive")
  if not RomArchive.kind(data) then return data end
  if #data > RomArchive.MAX_ARCHIVE_BYTES then return nil, "That archive is too big to hold one ROM." end
  local GameVersion = require("src.core.GameVersion")
  return RomArchive.unwrap(data, name, {
    isRomName = isRomName,
    acceptedSize = function(size) return SIZES[size] == true end,
    prefer = function(candidate) return GameVersion.forSha1(RomFile.sha1(candidate)) ~= nil end,
  })
end

-- { data, sha1, version } for a ROM the engine can import, or nil and what
-- to tell the player.
function RomFile.identify(data, name)
  if type(data) ~= "string" then return nil, "The file could not be read." end
  local bytes, why = unpacked(data, name)
  if not bytes then return nil, why end
  if not SIZES[#bytes] then
    return nil, ("This file is %.2f MiB: not a Game Boy ROM."):format(#bytes / MIB)
  end
  local hash = RomFile.sha1(bytes)
  local version = require("src.core.GameVersion").forSha1(hash)
  if not version then return nil, "This ROM is not one of the versions the game reads." end
  return { data = bytes, sha1 = hash, version = version }
end

return RomFile
