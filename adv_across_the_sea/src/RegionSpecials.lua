-- What a region's scripts call by number and the engine does in Lua ("give
-- the boat ticket a page", "heal the team").  The engine has FireRed's too:
-- they are taken from it and called with their own numbers.
local folder = (...):gsub("[^.]+$", "")
local RegionScripts = require(folder .. "RegionScripts")
local RegionStory = require(folder .. "RegionStory")

local RegionSpecials = {}

-- Emerald's pockets in the order the region's scripts know.
local POCKETS = { 1, 3, 4, 5, 2 }
local VAR_RESULT = 0x800D

-- The engine's handlers for `game`, by name.  Emerald's are bound again.
function RegionSpecials.handlers(natives, game, host)
  local out = {}
  natives.bind(game)
  for name, handler in pairs(natives.BY_NAME) do out[name] = handler end
  natives.bind(host)
  return out
end

-- A handler warps to its own game's map numbers.
local function warping(numbers, adapters)
  if not (adapters and adapters.warp) then return adapters end
  return setmetatable({
    warp = function(group, ...) return adapters.warp(numbers:group(group), ...) end,
  }, { __index = adapters, __newindex = adapters })
end

local function set(names)
  local out = {}
  for _, name in ipairs(names) do out[name] = true end
  return out
end

-- What a handler leaves written for the script to say.  The script asks for
-- it by its place in its game's memory, where the engine keeps nothing: the
-- people of the Trainer Tower would say "(missing text)", as in FireRed.
local function keepWritten(region, engine, ctx)
  local written = ctx and ctx.stringVars and ctx.stringVars[4]
  if type(written) ~= "string" then return end
  local bundle = engine.Space.bundle
  if bundle then
    bundle.text[engine.Opcodes.key(region.writtenText)] = engine.TextIR.fromAscii(written)
  end
end

local function wrapped(region, numbers, engine, handler, isBare)
  local function run(ctx, adapters, ...)
    adapters = warping(numbers, adapters)
    if isBare then return RegionStory.within(handler, ctx, adapters, ...) end
    return handler(ctx, adapters, ...)
  end
  return function(ctx, ...)
    local waits, value = run(ctx, ...)
    keepWritten(region, engine, ctx)
    return waits, value
  end
end

local function pocketSpecial(engine)
  return function(ctx)
    local store = engine.Space.store
    local pocket = engine.Flags.getVar(store, ctx, VAR_RESULT)
    engine.Flags.setVar(store, ctx, VAR_RESULT, POCKETS[pocket] or pocket)
    return false
  end
end

-- The NATIONAL DEX is one for both regions, but the region's scripts ask for it
-- to know how far their own story is: whether PROF. OAK gave it, once its
-- CHAMPION was crowned.  With Hoenn's in hand from before, Kanto's League would
-- be shut and OAK's errand in the Sevii Islands never begin.
function RegionSpecials.nationalDex(numbers, engine, enable)
  local given = numbers:flag(numbers.from.flags.byName.FLAG_SYS_NATIONAL_DEX)
  local function give(ctx, ...)
    engine.Flags.setFlag(engine.Space.store, ctx, given, true)
    return enable(ctx, ...)
  end
  local function ask(ctx)
    local answer = engine.Flags.getFlag(engine.Space.store, ctx, given) and 1 or 0
    engine.Flags.setVar(engine.Space.store, ctx, VAR_RESULT, answer)
    return false, answer
  end
  return { EnableNationalPokedex = give, IsNationalPokedexEnabled = ask }
end

-- `names`: the region's specials by number.
function RegionSpecials.install(region, numbers, names, engine)
  local natives = engine.Natives
  local handlers = RegionSpecials.handlers(natives, numbers.from.game, numbers.to.game)
  local host, bare = set(region.hostSpecials), set(region.bareSpecials)
  local function add(id, handler) natives.ALLOW["special:" .. numbers:special(id)] = handler end
  local own = RegionSpecials.nationalDex(numbers, engine, natives.BY_NAME.EnableNationalPokedex)
  for id, name in pairs(names) do
    local handler = own[name] or host[name] and natives.BY_NAME[name] or handlers[name]
    if handler then add(id, wrapped(region, numbers, engine, handler, bare[name])) end
  end
  add(RegionScripts.POCKET_SPECIAL, pocketSpecial(engine))
end

-- The Pokemon people trade in the region's houses.
function RegionSpecials.wrapTrades(trades, trade, here)
  local own = trade.entry
  function trade.entry(id)
    if here() then return trades.trades[id] end
    return own(id)
  end
  local mail = trade.MAIL_MESSAGES
  trade.MAIL_MESSAGES = setmetatable({}, { __index = function(_, id)
    if here() then return trades.mail[id] end
    return mail[id]
  end })
end

return RegionSpecials
