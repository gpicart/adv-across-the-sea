-- The SHOP clerk of a house of the player's: the everyday items of a MART, a
-- few more with each badge of the region the house is in.  They come when the
-- shops of the towns one is in by then have them.
local ClerkShop = { MART = "homeShop" }

local KEY = "homes:mart:shop"

-- What there is with no badge, and what each one adds.
ClerkShop.STOCK = { [0] = { "POKE_BALL", "POTION", "ANTIDOTE", "PARALYZE_HEAL" },
  { "AWAKENING", "BURN_HEAL", "REPEL", "ESCAPE_ROPE", "SUPER_POTION" }, -- Cerulean, Azalea, Slateport
  { "GREAT_BALL", "ICE_HEAL" },
  { "REVIVE", "SUPER_REPEL" },
  { "FRESH_WATER", "SODA_POP", "LEMONADE" },
  { "ULTRA_BALL", "FULL_HEAL", "HYPER_POTION" }, -- Saffron, Olivine, Fortree
  { "MAX_REPEL" },
  { "MAX_POTION" }, -- Blackthorn, Sootopolis
  { "FULL_RESTORE" },
}
-- As the bag has them: Balls, what heals, and what is for the road.
local ORDER = { "POKE_BALL", "GREAT_BALL", "ULTRA_BALL", "POTION", "SUPER_POTION", "HYPER_POTION", "MAX_POTION",
  "FULL_RESTORE", "REVIVE", "FRESH_WATER", "SODA_POP", "LEMONADE", "ANTIDOTE", "PARALYZE_HEAL", "AWAKENING",
  "BURN_HEAL", "ICE_HEAL", "FULL_HEAL", "REPEL", "SUPER_REPEL", "MAX_REPEL", "ESCAPE_ROPE" }

ClerkShop.TALK = {
  { "tell", "Welcome home! What can I get you\ntoday?" }, { "sell", ClerkShop.MART },
  { "say", "I'll be right here if you need\nanything else!" },
}

-- The items for so many `badges`; `ids`: the engine's numbers by name.
function ClerkShop.items(badges, ids)
  local has, out = {}, {}
  for number = 0, badges do
    for _, name in ipairs(ClerkShop.STOCK[number]) do has[name] = true end
  end
  for _, name in ipairs(ORDER) do
    if has[name] then out[#out + 1] = assert(ids["ITEM_" .. name], name) end
  end
  return out
end

-- Gives the engine the list, and answers with its key.
function ClerkShop.add(marts)
  marts.ensure()
  marts._byKey[KEY] = { key = KEY, items = {} }
  return KEY
end

-- What there is today.
function ClerkShop.fill(marts, badges, ids) marts._byKey[KEY].items = ClerkShop.items(badges, ids) end

return ClerkShop
