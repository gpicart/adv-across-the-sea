-- The badges of the two regions together, on stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local numbers = Kit.numbers()
local inKanto = false
local row = { region = Kit.kanto(), numbers = numbers, here = function() return inKanto end }

local HOENN_FIRST, KANTO_FIRST = 0x867, 0x2820
local store = { flags = {} }
local function count(first, from)
  local n = 0
  for id = first, first + 7 do if from.flags[id] then n = n + 1 end end
  return n
end
local flags = {
  getFlag = function(from, _, id) return from.flags[id] == true end,
  countBadges = function(from) return count(HOENN_FIRST, from) end,
}
local fieldMoves = {
  BADGE_FLAGS = { FLASH = 0x820, CUT = 0x821 },
  badgeFlag = function() return HOENN_FIRST end,
}
local battle = { hasBadge = function(state, n)
  if state.badges then return state.badges[n] == true end
  return store.flags[HOENN_FIRST + n - 1] == true
end }
local menu = { continueInfoFromSave = function(save)
  return save and { badges = count(HOENN_FIRST, save) }
end }
local badges = Kit.module("RegionBadges").new({
  Flags = flags, FieldMoves = fieldMoves, BattleEngine = battle, MainMenu = menu, Space = { store = store },
}, { row })
badges:install()

t.equal(row.firstBadge, KANTO_FIRST, "Kanto's first badge")
t.equal(fieldMoves.badgeFlag("CUT"), HOENN_FIRST, "in Hoenn, Cut asks for Hoenn's badge")
inKanto = true
t.equal(fieldMoves.badgeFlag("CUT"), 0x2821, "in Kanto, for the Cascade Badge")
t.equal(fieldMoves.badgeFlag("DIG"), nil, "and a move without one asks for none")

store.flags[HOENN_FIRST], store.flags[KANTO_FIRST], store.flags[KANTO_FIRST + 7] = true, true, true
t.equal(flags.countBadges(store), 3, "all are counted")
t.equal(menu.continueInfoFromSave({ flags = store.flags }).badges, 3, "in CONTINUE too")
t.equal(menu.continueInfoFromSave(nil), nil, "no saved game, no badges")
local held = badges:held(row, store)
local JOHTO_FIRST = 0x3100
Kit.module("RegionBadges").new({ Flags = flags, MainMenu = menu }, {}, { JOHTO_FIRST, JOHTO_FIRST + 1 })
  :wrapCounts(flags, menu)
store.flags[JOHTO_FIRST + 1] = true
t.equal(flags.countBadges(store), 4, "with those of a region read from no game")
t.equal(menu.continueInfoFromSave({ flags = store.flags }).badges, 4, "and in CONTINUE")
t.check(held[1] and held[8] and not held[2], "which of Kanto's are held")

t.check(battle.hasBadge({}, 1) and battle.hasBadge({}, 8), "in battle either region's will do")
t.check(not battle.hasBadge({}, 2), "but one of them there must be")
t.check(not battle.hasBadge({ link = true }, 8), "a link battle has none")
t.check(not battle.hasBadge({ badges = {} }, 8), "and one with its own is left alone")

t.finish()
