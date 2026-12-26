-- The region's Safari Zone.  The engine has both: Emerald's, with its
-- Pokeblocks, and FireRed's, with bait and rocks.  It plays Emerald's
-- whenever the kind of battle says so; in the region it is not told.
local RegionSafari = {}

-- Emerald's kinds of battle without its Safari, made once for each.
local function wrapBattles(profile, here)
  local own, plain = profile.get, setmetatable({}, { __mode = "k" })
  function profile.get(...)
    local found = own(...)
    if not (found.safari and here()) then return found end
    if not plain[found] then
      local copy = {}
      for key, value in pairs(found) do copy[key] = value end
      copy.safari = nil
      plain[found] = copy
    end
    return plain[found]
  end
end

-- What a POKéMON makes of a POKéBLOCK is written in Emerald's Safari, and it
-- eats them in the region too.
local function wrapBlocks(blocks, profile)
  local own, whole = blocks.compatTable, profile.get
  function blocks.compatTable(...)
    local regional = profile.get
    profile.get = whole
    local found, result = pcall(own, ...)
    profile.get = regional
    if not found then error(result, 0) end
    return result
  end
end

-- `active` tells a wild battle that it is a Safari one.  The battle keeps
-- the words of its menu: they are read again.
local function wrapGame(safari, ui, here)
  local enter, exit, reset = safari.enter, safari.exit, safari.reset
  local function mark(session, on)
    local state = safari.state(session)
    if state then state.active = on end
    ui._menuLabels = nil
  end
  function safari.enter(session)
    local entered = enter(session)
    if entered and here() then mark(session, true) end
    return entered
  end
  function safari.exit(session)
    mark(session, nil)
    return exit(session)
  end
  function safari.reset(session)
    mark(session, nil)
    return reset(session)
  end
end

-- A game that was closed inside starts at the entrance, as in its own game
-- (pokefirered/src/overworld.c:345).
local function wrapContinue(region, safari, rules, flags)
  local own = rules.resetStateOnContinue
  function rules.resetStateOnContinue(session)
    own(session)
    local inside = type(session.map) == "string" and session.map:find("^" .. region.safariMaps) ~= nil
    flags.setFlag(session, nil, safari.FLAG_SYS_SAFARI_MODE, false)
    flags.setVar(session, nil, safari.VAR_ENTRANCE_SCENE, inside and 1 or 0)
    if not inside then return end
    session.map, session.x, session.y = safari.EXIT_MAP, safari.EXIT_X, safari.EXIT_Y
    session.facing = "down"
  end
end

-- Steps and balls, where Emerald's menu shows only balls.
local function wrapMenu(host, regional, here)
  local own = host.extraWindow
  function host.extraWindow(kind, ctx)
    if kind == "safari" and here() then return regional.extraWindow(kind, ctx) end
    return own(kind, ctx)
  end
end

function RegionSafari.install(region, numbers, engine, here)
  local safari = engine.Safari
  safari.FLAG_SYS_SAFARI_MODE = numbers:flag(safari.FLAG_SYS_SAFARI_MODE)
  safari.VAR_ENTRANCE_SCENE = numbers:var(safari.VAR_ENTRANCE_SCENE)
  wrapBlocks(engine.Pokeblock, engine.BattleProfile)
  wrapBattles(engine.BattleProfile, here)
  wrapGame(safari, engine.BattleUi, here)
  wrapContinue(region, safari, engine.SaveRules, engine.Flags)
  wrapMenu(engine.StartMenu, engine.StartMenuFrlg, here)
end

return RegionSafari
