-- The TM clerk of a house of the player's: the fifty of the game's own, a few
-- more with each badge, and those that Advance Movesets adds when it is in.
-- The strong ones wait as that mod's do: more than 60 of power for the fifth
-- badge and more than 80 for the eighth (docs/dev/house-plan.md).
local ClerkTms = { MART = "homeTms" }

local KEY, BEFORE = "homes:mart:tms", 288 -- the item before TM01

-- By their numbers: with no badge, and what each one adds.
ClerkTms.STOCK = { [0] = { 5, 9, 10, 17, 21, 27, 32, 39, 45, 46 },
  { 3, 16, 20, 33, 34 }, -- WATER PULSE, the screens, SHOCK WAVE
  { 12, 28, 40, 41, 44 }, -- TAUNT, DIG, AERIAL ACE, TORMENT, REST
  { 7, 11, 18, 19, 37 }, -- the weather, GIGA DRAIN
  { 4, 6, 8, 48, 49 }, -- CALM MIND, TOXIC, BULK UP, SKILL SWAP, SNATCH
  { 2, 30, 31, 42, 43, 47 }, -- from 61 to 80 of power
  {}, {},
  { 1, 13, 14, 15, 22, 23, 24, 25, 26, 29, 35, 36, 38, 50 },
}

ClerkTms.TALK = {
  { "tell", "Any move you like, on its own TM!\nHave a look." }, { "sell", ClerkTms.MART },
  { "say", "Win more BADGES, and I'll have\nstronger ones for you." },
}

-- The items for so many `badges`, in order.  `others`: Advance Movesets' own,
-- { [item] = { badge } }, or nothing.
function ClerkTms.items(badges, others)
  local out = {}
  for number = 0, badges do
    for _, tm in ipairs(ClerkTms.STOCK[number]) do out[#out + 1] = BEFORE + tm end
  end
  for item, tm in pairs(others or {}) do
    if tm.badge <= badges then out[#out + 1] = item end
  end
  table.sort(out)
  return out
end

-- What the mod found by `find` adds, while it does.
function ClerkTms.others(find)
  local mod = find("adv_movesets")
  local exports = type(mod) == "table" and mod.exports or {}
  return exports.tmClerk and exports.tmClerk.isOn() and exports.machines or nil
end

-- Gives the engine the list, and answers with its key.
function ClerkTms.add(marts)
  marts.ensure()
  marts._byKey[KEY] = { key = KEY, items = {} }
  return KEY
end

-- What there is today.
function ClerkTms.fill(marts, badges, others) marts._byKey[KEY].items = ClerkTms.items(badges, others) end

return ClerkTms
