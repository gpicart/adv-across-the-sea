-- How a held note lives in the songs of the game itself: it is as full at its
-- end as when it began, and after a while it trembles.  Only one in five dies
-- away: the longest ones, and those that a silence follows.  Without it a
-- recording that goes round sounds like a machine.
local SongBreath = {}

local HELD = 20 -- ticks, 24 to a quarter: what is shorter is left alone
local LONG = 66 -- from here on it can come back
local HALF = 48 -- and from here on it dies away when a silence follows
local STEP = 4 -- ticks between a volume and the next
local TREMBLE = 5
local AFTER = 0.45 -- of its length: when it begins to tremble
local LAST, JOINED = 0.3, 0.6 -- how much is left at the end, and when another follows
local LOWEST, LOWEST_AT, BACK = 0.45, 0.55, 0.95 -- of one that comes back

-- How loud a note is at `part` of its length, of 1.
local function level(part, isLong, isJoined)
  if isLong and isJoined then
    if part < LOWEST_AT then return 1 - (1 - LOWEST) * part / LOWEST_AT end
    return LOWEST + (BACK - LOWEST) * (part - LOWEST_AT) / (1 - LOWEST_AT)
  end
  if part < AFTER then return 1 end
  return 1 - (1 - (isJoined and JOINED or LAST)) * (part - AFTER) / (1 - AFTER)
end

-- What to do while `note` sounds: a list of { at, volume = } and
-- { at, tremble = }, with the volume of 1.  `next` is when another begins.
function SongBreath.of(note, next)
  local out = {}
  if note.length < HELD then return out end
  local isJoined = next ~= nil and next - (note.at + note.length) <= STEP
  local isLong = note.length >= LONG
  local fades = isLong or not isJoined and note.length >= HALF
  local tremblesAt, trembles = note.length * AFTER, false
  for tick = STEP, note.length - 1, STEP do
    if not next or note.at + tick < next then
      if tick >= tremblesAt and not trembles then
        out[#out + 1], trembles = { at = note.at + tick, tremble = TREMBLE }, true
      end
      local loud = level(tick / note.length, isLong, isJoined)
      if fades and loud < 1 then out[#out + 1] = { at = note.at + tick, volume = loud } end
    end
  end
  return out
end

return SongBreath
