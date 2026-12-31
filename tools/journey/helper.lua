-- The engine's story helper (walking, talking, fighting) for a game with two
-- regions: a flag, a variable or a trainer is the one of that name in the
-- region the player is in.
local S = require("tests.drivers.em_story_util")
local BadgeLevels = require("adv_across_the_sea.src.BadgeLevels")
local regions, drawn

local function flags() return require("src.core.game3.scripting.flags") end
local function store() return require("src.core.game3.scripting.space").store end

function S.watch(game)
  regions = game.mods.exports.adv_across_the_sea.regions
  drawn = game.mods.exports.adv_across_the_sea.drawnRegions
end

-- Johto's row (src/DrawnRegion.lua) while the player is in it.
local function johto()
  for _, row in ipairs(drawn()) do
    if row.here() then return row end
  end
end

local function hoenn()
  for _, row in ipairs(regions()) do
    if row.id == "hoenn" then return row end
  end
end

-- The row of the player's region (src/RegionRows.lua), and which it is:
-- "hoenn" also on the title.  Johto is no game's: what is asked there by an
-- engine's name is Emerald's.
function S.here()
  if johto() then return setmetatable({ id = "johto" }, { __index = hoenn() }) end
  return regions()[1]
end
function S.region() return S.here().id end

-- Whether a region's League was won, wherever the player is.
function S.regionIsWon(id)
  for _, list in ipairs({ drawn(), regions() }) do
    for _, row in ipairs(list) do
      if row.id == id then return row.league() == true end
    end
  end
  return false
end

-- A name that only Emerald has is Hoenn's own in Kanto too: the bot asks for some
-- of the menus' everywhere.
local function flagOf(name)
  local here = S.here()
  if require("src.core.game3.constants").of(here.game).flags.byName[name] then return here.flag(name) end
  return hoenn().flag(name)
end

function S.C() return require("src.core.game3.constants").of(S.here().game) end
-- The PokeNav has no RIBBONS before its MATCH CALL, though Kanto's League may
-- have given one by then.
local NEEDS = { FLAG_SYS_RIBBON_GET = "FLAG_ADDED_MATCH_CALL_TO_POKENAV" }

-- The badges and the League of Johto, by the names the bot asks for them.
local function ofJohto(row, name)
  local badge = name:match("^FLAG_BADGE0(%d)_GET$")
  if badge then return row.hasBadge(tonumber(badge)) == true end
  if name == "FLAG_SYS_GAME_CLEAR" then return row.league() == true end
end

function S.flag(name)
  local own = johto()
  if own and ofJohto(own, name) ~= nil then return ofJohto(own, name) end
  if NEEDS[name] and not S.flag(NEEDS[name]) then return false end
  return flags().getFlag(store(), nil, flagOf(name)) == true
end
function S.setFlag(name, on) flags().setFlag(store(), nil, flagOf(name), on ~= false) end
function S.var(name) return tonumber(flags().getVar(store(), nil, S.here().var(name))) or 0 end
function S.setVar(name, value) flags().setVar(store(), nil, S.here().var(name), value) end

-- What the other region gave too, and the flag that says it is this one's: its
-- HM does not surf here before the fifth badge, and Kanto's S.S. TICKET is not
-- NORMAN's.
local HERE = {
  ITEM_HM03 = { hoenn = "FLAG_BADGE05_GET", kanto = "FLAG_BADGE05_GET" },
  ITEM_SS_TICKET = { hoenn = "FLAG_RECEIVED_SS_TICKET", kanto = "FLAG_GOT_SS_TICKET" },
}
local hasItem = S.hasItem
function S.hasItem(name)
  local flag = HERE[name] and HERE[name][S.region()]
  return hasItem(name) and (not flag or S.flag(flag))
end

local function isBeaten(name)
  return flags().getFlag(store(), nil, flags().trainerFlagId(S.here().trainer(name))) == true
end

-- A rival is another trainer for each first POKéMON; the bot's lists name the
-- one of theirs, and the player's may be any.
local FIRSTS = { SQUIRTLE = { "BULBASAUR", "CHARMANDER" }, MUDKIP = { "TREECKO", "TORCHIC" } }

function S.trainerBeaten(name)
  if isBeaten(name) then return true end
  local meeting, first = name:match("^(.*_)(%u+)$")
  for _, other in ipairs(FIRSTS[first] or {}) do
    if isBeaten(meeting .. other) then return true end
  end
  return false
end

-- LEVELS BY BADGES raises the trainers of a region by the Leagues won in the
-- others, so the bot's teams rise by the same rule: a GOLEM of level 55 blows
-- up a COMBUSKEN of level 22 whatever its HP.
local LEAGUE = 9
local function asHere(level)
  local points, here = 0, S.region()
  for _, id in ipairs({ "johto", "kanto", "hoenn" }) do
    if id ~= here and S.regionIsWon(id) then points = points + LEAGUE end
  end
  return BadgeLevels.raised(level, points)
end

local giveMon, setLevel = S.giveMon, S.setLevel
function S.giveMon(species, level, moves) return giveMon(species, asHere(level), moves) end
function S.setLevel(mon, level, species)
  return setLevel(mon, math.max(asHere(level), tonumber(mon.level) or 0), species)
end

-- After a battle a POKéMON may ask which move to forget: none.
local fight = S.fight
function S.fight(game, opts)
  local U, Summary = require("tests.drivers.util"), require("src.ui.game3.summary_menu")
  local inner, frames = opts and opts.onFrame, 0
  return fight(game, setmetatable({ onFrame = function(state, phase)
    frames = Summary.isOpen() and frames + 1 or 0
    if frames % 60 == 59 then U.tap(game, "b") end
    if inner then return inner(state, phase) end
  end }, { __index = opts }))
end

-- The bot and the engine's tests go down the START menu and the team one by
-- one; the POKéPAD has them in lines of several.  Down is the next one, as in
-- the game's lists.
local function nextRow(StartMenu, PartyMenu)
  if PartyMenu.isOpen() then
    if PartyMenu.mode ~= "list" or PartyMenu.cursor >= #S.session().party then return false end
    PartyMenu.cursor = PartyMenu.cursor + 1
    return true
  end
  local top = require("src.ui.game3.stack").top()
  if not (top and top.id == "start" and (StartMenu._kind == "normal" or StartMenu._tutorial)) then return false end
  StartMenu.cursor = StartMenu.cursor % #StartMenu.ENTRIES + 1
  return true
end

local function goesByRows()
  local U = require("tests.drivers.util")
  local StartMenu, PartyMenu = require("src.ui.game3.start_menu"), require("src.ui.game3.party_menu")
  local tap = U.tap
  function U.tap(game, key, ...)
    if key == "down" and nextRow(StartMenu, PartyMenu) then return U.wait(1) end
    return tap(game, key, ...)
  end
end

goesByRows()
require("tools.story.spinners").install(S)

return S
