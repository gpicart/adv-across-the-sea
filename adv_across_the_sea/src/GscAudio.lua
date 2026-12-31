-- The songs of the player's own Crystal (or Gold, or Silver), as it was
-- imported: where each one begins and its bytes.  Nothing of them is kept in
-- this mod; without an import there are none.
local GscAudio = {}
GscAudio.__index = GscAudio

GscAudio.GAMES = { "crystal", "gold", "silver" }

local TABLE, BANK_START, BANK_SIZE = "data/generated/audio.lua", 0x4000, 0x4000

-- `import`: a src/RegionImport.lua of one of GAMES.  Nil when it holds no
-- songs that can be read.
function GscAudio.new(import)
  local source = import:read(TABLE)
  local chunk = source and load(source, "@" .. TABLE, "t", {})
  local data = chunk and chunk()
  if not (data and data.generation == 2 and data.programFile) then return nil end
  local programs = import:read(data.programFile)
  if not programs then return nil end
  local banks = {}
  for index, bank in ipairs(data.bankOrder) do
    banks[bank] = programs:sub((index - 1) * BANK_SIZE + 1, index * BANK_SIZE)
  end
  return setmetatable({ game = import.game, banks = banks, songs = data.songs, sounds = data.sfx }, GscAudio)
end

-- A song by the name it has in the import, with "Music_" or "Sfx_" before it.
function GscAudio:find(name)
  return self.songs[name] or self.sounds[name]
end

function GscAudio:byte(bank, address)
  local bytes = self.banks[bank]
  return bytes and bytes:byte(address - BANK_START + 1) or error(("no sound at %02X:%04X"):format(bank, address), 0)
end

function GscAudio:word(bank, address)
  return self:byte(bank, address) + self:byte(bank, address + 1) * 256
end

-- Where each channel of a song begins: { number, bank, address }, the number
-- 1 and 2 for the squares, 3 for the wave and 4 for the noise.
function GscAudio:channels(song)
  local out = {}
  local count = math.floor(self:byte(song.bank, song.address) / 64) + 1
  for i = 0, count - 1 do
    local row = song.address + i * 3
    out[#out + 1] = { number = self:byte(song.bank, row) % 4 + 1, bank = song.bank,
      address = self:word(song.bank, row + 1) }
  end
  return out
end

return GscAudio
