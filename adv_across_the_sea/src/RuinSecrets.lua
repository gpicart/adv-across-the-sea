-- What the RUINS OF ALPH ask of the game: their four puzzles, which UNOWN
-- come out for the ones that are done, what opens two of their walls, and how
-- many letters the player has.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")
local RuinPuzzleScreen = require(folder .. "RuinPuzzleScreen")

local RuinSecrets = {}
RuinSecrets.__index = RuinSecrets

--   ruinPuzzle   plays the one of a number: 1 when it was done
--   flashKnown   1 when somebody of the team knows FLASH
--   hoOhLeads    1 when HO-OH goes first
--   unownKinds   0 no letter, 1 some, 2 the twenty-eight; their number is told
RuinSecrets.NAMES = { "ruinPuzzle", "flashKnown", "hoOhLeads", "unownKinds" }

local RESULT = 0x800D
local HALL = "JO_RUINS_INNER_CHAMBER"
local UNOWN, HO_OH, FLASH, LETTERS = 201, 250, 148, 28
-- The four, in the order of their numbers: whose picture it is, and the
-- letters it frees, counted from 0.  The last two come with all four.
local CHAMBERS = {
  { flag = "RUINS_SOLVED_KABUTO", species = 140, from = 0, to = 10 },
  { flag = "RUINS_SOLVED_OMANYTE", species = 138, from = 11, to = 17 },
  { flag = "RUINS_SOLVED_AERODACTYL", species = 142, from = 18, to = 22 },
  { flag = "RUINS_SOLVED_HO_OH", species = HO_OH, from = 23, to = 25 },
}

-- `scenes`: src/StarterScenes.lua, for its screens in the dark.  `isCalling`
-- is put later: whether the RADIO plays what the UNOWN answer.
function RuinSecrets.new(region, engine, scenes)
  return setmetatable({ region = region, engine = engine, scenes = scenes, left = {},
    isCalling = function() return false end }, RuinSecrets)
end

-- The letters that are free, as `solved(flag)` says.
function RuinSecrets.letters(solved)
  local out, done = {}, 0
  for _, chamber in ipairs(CHAMBERS) do
    if solved(chamber.flag) then
      done = done + 1
      for letter = chamber.from, chamber.to do out[#out + 1] = letter end
    end
  end
  if done == #CHAMBERS then out[#out + 1], out[#out + 2] = LETTERS - 2, LETTERS - 1 end
  return out
end

-- Those of `letters` that are not in `kinds`; all, when none is missing.
function RuinSecrets.missing(letters, kinds)
  local out = {}
  for _, letter in ipairs(letters) do
    if not kinds[letter] then out[#out + 1] = letter end
  end
  return #out > 0 and out or letters
end

-- A number of somebody whose shape is that letter: two bits of each of its
-- four bytes say it.
function RuinSecrets.personality(letter, random)
  local value, out = letter + LETTERS * random(0, math.floor((255 - letter) / LETTERS)), 0
  for byte = 0, 3 do
    out = out + (random(0, 63) * 4 + math.floor(value / 4 ^ byte) % 4) * 256 ^ byte
  end
  return out
end

function RuinSecrets:isSolved(flag)
  local id = self.region.flags + assert(self.region.story.flags[flag], flag)
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, id) == true
end

-- Nobody comes out in the hall until a picture is whole.
function RuinSecrets:install(hooks)
  hooks:wrap("encounter.species", function(next, found, where)
    if not found or where.mapId ~= HALL then return next(found, where) end
    local letters = RuinSecrets.letters(function(flag) return self:isSolved(flag) end)
    if #letters == 0 then return nil end
    if self.isCalling() then letters = RuinSecrets.missing(letters, (self:kinds())) end
    found.personality = RuinSecrets.personality(letters[math.random(#letters)], math.random)
    return next(found, where)
  end)
end

local function eachMon(session, seen)
  for _, mon in ipairs(session.party or {}) do seen(mon) end
  for _, box in pairs(session.storage and session.storage.boxes or {}) do
    for _, mon in pairs(type(box) == "table" and box.mons or {}) do
      if type(mon) == "table" then seen(mon) end
    end
  end
end

-- The letters the player has, and how many they are.
function RuinSecrets:kinds()
  local kinds, count = {}, 0
  eachMon(self.engine.Runtime.getSession(), function(mon)
    if tonumber(mon.species) ~= UNOWN or mon.isEgg then return end
    local letter = self.engine.Pokemon.unownLetter(mon.personality)
    if not kinds[letter] then kinds[letter], count = true, count + 1 end
  end)
  return kinds, count
end

function RuinSecrets:knows(wanted)
  for _, mon in ipairs(self.engine.Runtime.getSession().party) do
    for _, move in ipairs(mon.moves or {}) do
      if tonumber(type(move) == "table" and (move.id or move.move) or move) == wanted then return true end
    end
  end
  return false
end

-- One that is left half done is found as it was, until the game is closed.
function RuinSecrets:play(number, done)
  self.left[number] = self.left[number] or RuinPuzzleScreen.puzzle(math.random)
  RuinPuzzleScreen.open(self.engine, CHAMBERS[number].species, self.left[number], function(solved)
    if solved then self.left[number] = nil end
    done(solved)
  end)
end

function RuinSecrets:handlers()
  local engine = self.engine
  local function answer(ctx, value) engine.Flags.setVar(engine.Space.store, ctx, RESULT, value) end
  return {
    ruinPuzzle = self.scenes:inTheDark(function(ctx, done)
      self:play(engine.Flags.getVar(engine.Space.store, ctx, OwnScripts.ARGUMENT), function(solved)
        answer(ctx, solved and 1 or 0)
        done()
      end)
    end),
    flashKnown = function(ctx) answer(ctx, self:knows(FLASH) and 1 or 0) return false end,
    hoOhLeads = function(ctx)
      local first = engine.Runtime.getSession().party[1]
      answer(ctx, first and tonumber(first.species) == HO_OH and 1 or 0)
      return false
    end,
    unownKinds = function(ctx, adapters)
      local _, count = self:kinds()
      if adapters and adapters.setStringVar then adapters.setStringVar(1, tostring(count)) end
      ctx.stringVars[1] = tostring(count)
      answer(ctx, count == 0 and 0 or count < LETTERS and 1 or 2)
      return false
    end,
  }
end

return RuinSecrets
