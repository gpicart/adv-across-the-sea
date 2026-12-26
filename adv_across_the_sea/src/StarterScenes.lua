-- Where the first POKéMON is chosen: Professor Oak's table, Professor
-- Birch's bag, and wherever a story of this mod gives one.  All of them ask
-- for the trio on the same screen (src/TrioChoice.lua).
local folder = (...):gsub("[^.]+$", "")
local Starters = require(folder .. "Starters")
local StarterScripts = require(folder .. "StarterScripts")
local StarterGift = require(folder .. "StarterGift")
local TrioChoice = require(folder .. "TrioChoice")

local StarterScenes = {}
StarterScenes.__index = StarterScenes

-- Specials of our own, far from any game's.
local ASK, BALL, NAME = 29101, 29102, 29103
local FIRST_GIFT = 29110 -- one for each region that gives one
local VAR_RESULT = 0x800D
local ARGUMENT = 0x8004
local SLOT, HELD = 0x4001, 0x4002 -- the ball on Oak's table, and what it holds
-- The man in Petalburg's Pokemon Center explains the types with the player's
-- own.
local TYPES_MAN = "EM_PETALBURG_CITY_POKEMON_CENTER_1F"

local function numberIn(list, wanted)
  for i, value in ipairs(list) do
    if value == wanted then return i end
  end
end

function StarterScenes.new(starters, engine)
  return setmetatable({ starters = starters, engine = engine, gifts = 0 }, StarterScenes)
end

function StarterScenes:screen(regionId, opts, done)
  local trios, rows = self.starters:offered(regionId), {}
  local current = self.starters:trio(regionId)
  for i, trio in ipairs(trios) do
    rows[i] = { name = trio.name, species = {} }
    for slot, kind in ipairs(Starters.TYPES) do rows[i].species[slot] = trio.species[kind] end
    if trio == current then opts.cursor = i end
  end
  return TrioChoice.open(rows, self.engine, opts, function(index, slot)
    done(trios[index], Starters.TYPES[slot])
  end)
end

-- Asks which trio a region gives; `done(trio)` once it is kept.
function StarterScenes:ask(regionId, done)
  return self:screen(regionId, {}, function(trio)
    self.starters:choose(regionId, trio)
    done(trio)
  end)
end

-- What a special does to open a screen from a script, in the dark:
-- `open(ctx, done)`.
function StarterScenes:inTheDark(open)
  local Natives, Fade = self.engine.Natives, self.engine.Fade
  return function(ctx, adapters)
    return Natives.yieldHost(ctx, adapters, function(done)
      Fade.clear()
      open(ctx, function()
        Fade.begin(Fade.MODE.FROM_BLACK)
        done()
      end)
    end)
  end
end

function StarterScenes:addSpecial(id, open) self.engine.Natives.ALLOW["special:" .. id] = self:inTheDark(open) end

function StarterScenes:setVar(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end

-- The special that asks which trio a region gives, and answers its number.
function StarterScenes:asker(regionId)
  return self:inTheDark(function(ctx, done)
    self:ask(regionId, function(trio)
      self:setVar(ctx, VAR_RESULT, numberIn(Starters.TRIOS, trio))
      done()
    end)
  end)
end

-- The first text of a script from now on is the name of a species.
function StarterScenes:tell(ctx, adapters, species)
  local name = self.engine.Pokemon.name(species)
  if adapters and adapters.setStringVar then adapters.setStringVar(1, name) end
  ctx.stringVars[1] = name
end

-- The special that says what is in the ball whose number, as the region's
-- variable counts, it is asked about: to be named, and to be given.
function StarterScenes:ballReader(regionId)
  return function(ctx, adapters)
    local store = self.engine.Space.store
    local species = self.starters:species(regionId, self.engine.Flags.getVar(store, ctx, ARGUMENT))
    self:setVar(ctx, StarterGift.SPECIES, species)
    self:tell(ctx, adapters, species)
    return false
  end
end

-- The script that asks for a trio and one of its three, and gives it: for a
-- region whose opening is not played.  `var` is where the game keeps which
-- one was the first, and `after(kind)` is told which.  Its name, to `call`.
function StarterScenes:addGift(regionId, var, numbers, bundle, after)
  local engine, key = self.engine, "starters:" .. regionId .. ":"
  local names, choose = numbers.to.specials.byName, FIRST_GIFT + self.gifts
  self.gifts = self.gifts + 1
  self:addSpecial(choose, function(ctx, done)
    self:screen(regionId, { one = true }, function(trio, kind)
      self.starters:choose(regionId, trio)
      engine.Flags.setVar(engine.Space.store, ctx, var, self.starters:numberOf(regionId, kind))
      engine.Flags.setVar(engine.Space.store, ctx, StarterGift.SPECIES, trio.species[kind])
      after(kind)
      done()
    end)
  end)
  local scripts = StarterGift.scripts(key,
    { choose = choose, name = names.ChangePokemonNickname, nameInPc = names.ChangeBoxPokemonNickname })
  for name, rows in pairs(scripts) do rawset(bundle.scripts, name, rows) end
  for name, text in pairs(StarterGift.texts(key)) do bundle.text[name] = engine.TextIR.fromAscii(text) end
  return key
end

-- What the changed scripts of a region call.
function StarterScenes:installSpecials(region, numbers)
  local engine, id, starters = self.engine, region.id, self.starters
  local flags, allow = engine.Flags, engine.Natives.ALLOW
  allow["special:" .. ASK] = self:asker(id)
  allow["special:" .. BALL] = function(ctx)
    local store = engine.Space.store
    flags.setVar(store, ctx, HELD, starters:species(id, flags.getVar(store, ctx, SLOT)))
    return false
  end
  -- Oak asks for it when the League is won.
  local asked = numbers.from.specials.byName[region.starters.species]
  allow["special:" .. numbers:special(asked)] = function(ctx)
    local number = flags.getVar(engine.Space.store, ctx, numbers.from.vars.byName[region.starters.var])
    return false, starters:species(id, number)
  end
end

local function namesOf(trioId)
  for _, trio in ipairs(Starters.TRIOS) do
    if trio.id == trioId then return trio.species end
  end
end

function StarterScenes:romNames(trioId)
  local out = {}
  for _, species in pairs(namesOf(trioId)) do out[#out + 1] = self.engine.Pokemon.name(species) end
  return out
end

-- The laboratory of a region, once its scripts are among Emerald's.
function StarterScenes:installLab(region, numbers, bundle)
  local starters = region.starters
  local reached = StarterScripts.reached(bundle, starters.map)
  local scene = { var = numbers.from.vars.byName[starters.scene.var], value = starters.scene.value }
  local asking = StarterScripts.addAsking(bundle, region.id .. ":", Starters.TRIOS, ASK)
  local giver
  for _, person in ipairs(bundle.events[starters.map].objects) do
    if person.localId == starters.giver then giver = person.scriptKey end
  end
  StarterScripts.fillBalls(bundle, reached, BALL)
  StarterScripts.rename(bundle, reached, self:romNames(starters.trio),
    { op = "bufferspeciesname", [1] = 0, [2] = HELD })
  StarterScripts.askInScene(bundle, reached, scene, asking)
  StarterScripts.askAgain(bundle, giver, scene, asking)
end

-- Birch's bag holds the trio that was chosen, and B goes back to choose
-- another.
function StarterScenes:installBag(choose)
  local host, starters = Starters.HOST, self.starters
  local open = choose.open
  function choose.species(_, selection) return starters:species(host.id, selection) end
  local function show(opts)
    return self:ask(host.id, function() self:openBag(open, opts, show) end)
  end
  choose.open = show
end

function StarterScenes:openBag(open, opts, again)
  local bag = { frameType = opts.frameType }
  function bag.onDone(selection)
    if selection == nil then return again(opts) end
    opts.onDone(selection)
  end
  local screen = open(bag)
  local frame = screen.frame
  function screen.frame(own, input)
    if own.state == "input" and input.new.b then
      self.engine.Kit.playSe("SE_SELECT")
      own.done = true
      return true
    end
    return frame(own, input)
  end
  return screen
end

-- Those of Emerald's people who name the player's first POKéMON.
function StarterScenes:installNames(numbers, bundle)
  local engine, host = self.engine, Starters.HOST
  local var = numbers.to.vars.byName[host.starters.var]
  engine.Natives.ALLOW["special:" .. NAME] = function(ctx, adapters)
    local species = self.starters:species(host.id, engine.Flags.getVar(engine.Space.store, ctx, var))
    self:tell(ctx, adapters, species)
    return false
  end
  StarterScripts.rename(bundle, StarterScripts.reached(bundle, TYPES_MAN), self:romNames(host.starters.trio),
    { op = "special", [1] = NAME, id = NAME })
end

return StarterScenes
