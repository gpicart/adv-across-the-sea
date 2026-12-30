-- FREE HM: who uses a move that nobody knows, what the scripts are told, the
-- rows of the party menu, and MAP that flies.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local FreeHm, FreeHmRows, MapFlight = Kit.module("FreeHm"), Kit.module("FreeHmRows"), Kit.module("MapFlight")

local CUT, FLY, POUND, HM_CUT, HM_FLY = 15, 19, 1, 339, 340
local FLASH, HM_FLASH = 148, 343
local NUMBERS = { CUT = CUT, FLY = FLY, POUND = POUND, FLASH = FLASH }
local hasPad, cave, isLit = false, 0, false
local isOn, bag, badges, known = true, { [HM_CUT] = true }, { CUT = true, FLY = true }, nil
local egg, fish, crab = { species = 1, isEgg = true }, { species = 129 }, { species = 98 }
local session, vars = { party = { egg, fish, crab }, bag = bag }, {}

local engine = {
  Runtime = { getSession = function() return session end },
  Bag = { has = function(held, item) return held[item] == true end },
  Ctx = { VAR_RESULT = 0x800D }, Space = { store = {} },
  Pokemon = {
    canLearnTmItem = function(species, item) return species == 98 and (item == HM_CUT or item == HM_FLASH) end,
    isHmMove = function(move) return move == CUT or move == FLY end },
  FieldMoves = { normalizeMoveId = function(move) return tonumber(move) or NUMBERS[move] end,
    hasBadge = function(_, name) return badges[name] == true end,
    fromMenu = function(_, context) return { ok = context.isCave and not isLit } end },
  PartyMenu = {},
  Map = { currentDef = function() return { cave = cave } end },
  Flags = { getVar = function(_, _, id) return vars[id] end, setVar = function(_, _, id, value) vars[id] = value end },
  Ops = { dispatch = function(_, row)
    if row.op == "checkpartymove" then vars[0x800D] = known or 6 end
    return "wait"
  end },
}
local wraps = {}
FreeHm.new(engine, function() return isOn end, function() return hasPad end)
  :install({ wrap = function(_, name, call) wraps[name] = call end })

local function user(move, someone)
  return wraps["fieldmove.eligibility"](function() return someone end, move, { party = session.party })
end
t.equal(user(CUT), crab, "the first who could learn it")
t.equal(user(CUT, fish), fish, "whoever knows it goes first")
t.equal(user(FLY), nil, "not without its HM")
bag[HM_FLY] = true
t.equal(user("FLY"), fish, "nobody could learn it: the first who is no Egg")
t.equal(user(POUND), nil, "a move with no HM")
isOn = false
t.equal(user(CUT), nil, "OFF")
isOn = true

-- The scripts.
local function ask(move)
  vars = {}
  t.equal(engine.Ops.dispatch({}, { op = "checkpartymove", move }), "wait", "the engine's own answer goes on")
  return vars[0x800D], vars[0x8004]
end
local slot, species = ask(CUT)
t.equal(slot, 2, "the scripts get the place, from 0")
t.equal(species, 98, "and the species")
t.equal(ask(POUND), 6, "nobody knows another move")
known = 1
t.equal(ask(CUT), 1, "who knows it stays")
known = nil
session.party = { egg }
t.equal(ask(CUT), 6, "an Egg is nobody")
session.party = { egg, fish, crab }

-- Forgetting.
t.equal(engine.Pokemon.isHmMove(CUT), false, "it can be forgotten")
bag[HM_CUT] = nil
t.equal(engine.Pokemon.isHmMove(CUT), false, "also without its HM")
isOn = false
t.equal(engine.Pokemon.isHmMove(FLY), false, "and with OFF")
isOn = true

-- The party menu.
local function rows(mon, context, extra)
  local list = { { action = "SUMMARY" }, { action = "CANCEL" } }
  for _, row in ipairs(extra or {}) do table.insert(list, 2, row) end
  engine.PartyMenu._party = session.party
  for at, one in ipairs(session.party) do
    if one == mon then engine.PartyMenu.cursor = at end
  end
  -- The engine's hook gives a view, not the Pokemon itself.
  local view, out = { species = "NAME", isEgg = mon.isEgg }, {}
  for i, row in ipairs(wraps["ui.party.submenu"](function(_, all) return all end, nil, list, view, context)) do
    out[i] = row.move or row.action
  end
  return table.concat(out, " ")
end
t.equal(rows(fish), "SUMMARY FLY CANCEL", "nobody could learn FLY: on the first who is no Egg")
t.equal(rows(crab), "SUMMARY CANCEL", "and on no other")
hasPad = true
t.equal(rows(fish), "SUMMARY CANCEL", "no FLY where MAP flies")
t.equal(rows(fish, {}, { { action = "FLY" } }), "SUMMARY FLY CANCEL", "but for whoever knows it")
t.equal(user("FLY"), fish, "and MAP still has who flies")
hasPad = false
cave, badges.FLASH = 1, true
t.equal(rows(crab), "SUMMARY CANCEL", "no FLASH without its HM")
bag[HM_FLASH] = true
t.equal(rows(crab), "SUMMARY FLASH CANCEL", "FLASH in a dark cave, on who could learn it")
t.equal(rows(fish), "SUMMARY FLY CANCEL", "and not on who could not")
isLit = true
t.equal(rows(crab), "SUMMARY CANCEL", "nor once it is lit")
isLit, cave = false, 0
t.equal(rows(crab), "SUMMARY CANCEL", "nor outside")
t.equal(rows(fish, { battle = true }), "SUMMARY CANCEL", "not in battle")
t.equal(rows(egg), "SUMMARY CANCEL", "nor for an Egg")
t.equal(rows(fish, {}, { { action = "FLY" } }), "SUMMARY FLY CANCEL", "once, for whoever knows it")
badges.FLY = nil
t.equal(rows(fish), "SUMMARY CANCEL", "nor without the badge")
local full = {}
for i = 1, 9 do full[i] = { action = "row" .. i } end
t.equal(#FreeHmRows.add(full, fish, {}, function() return true end), 9, "no more than fit")

-- MAP.
local answer, shown, flown, closed = { ok = true, action = "fly" }, nil, nil, nil
local moves = { partyMoveUser = function(party) return party[1] end, fromMenu = function() return answer end }
local flight = MapFlight.new({ FieldMoves = moves, Space = {}, Map = { currentDef = function() return {} end },
  Fade = { clear = function() closed = "back" end },
  Field = { flyTo = function(place, mon, info) flown = place .. mon .. info.dest end },
  TownMap = { show = function() shown = "wall" end },
  MapScreen = { flyWarpDestination = function(_, place) return "landing" .. place end,
    show = function(options)
      shown = options
      return options
    end } })
local menu = { close = function() closed = "all" end }
flight:open(menu, { party = { "bird" } })
t.equal(shown.mode .. " " .. shown.title, "fly MAP", "it is FLY's map, and says MAP")
shown.onClose(false)
t.equal(closed, "back", "B goes back to the POKéPAD")
shown.onPick(7, {})
t.equal(flown .. " " .. closed, "7birdlanding7 all", "and A flies there")
answer = { ok = false }
flight:open(menu, { party = { "bird" } })
t.equal(shown, "wall", "where one cannot fly it is only a map")
answer = { ok = true, action = "braille_rs_fly" }
flight:open(menu, { party = { "bird" } })
t.equal(shown, "wall", "and it opens no secret door")

t.finish()
