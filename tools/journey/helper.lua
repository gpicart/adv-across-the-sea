-- The engine's story helper (walking, talking, fighting) for a game with two
-- regions: a flag, a variable or a trainer is the one of that name in the
-- region the player is in.
local S = require("tests.drivers.em_story_util")
local regions

local function flags() return require("src.core.game3.scripting.flags") end
local function store() return require("src.core.game3.scripting.space").store end

function S.watch(game) regions = game.mods.exports.adv_across_the_sea.regions end

-- The row of the player's region (src/RegionRows.lua), and which it is:
-- "hoenn" also on the title.
function S.here() return regions()[1] end
function S.region() return S.here().id end

-- A name that only Emerald has is Hoenn's own in Kanto too: the bot asks for some
-- of the menus' everywhere.
local function flagOf(name)
  local here = S.here()
  if require("src.core.game3.constants").of(here.game).flags.byName[name] then return here.flag(name) end
  for _, row in ipairs(regions()) do
    if row.id == "hoenn" then return row.flag(name) end
  end
end

function S.C() return require("src.core.game3.constants").of(S.here().game) end
-- The PokeNav has no RIBBONS before its MATCH CALL, though Kanto's League may
-- have given one by then.
local NEEDS = { FLAG_SYS_RIBBON_GET = "FLAG_ADDED_MATCH_CALL_TO_POKENAV" }

function S.flag(name)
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

require("tools.story.spinners").install(S)

return S
