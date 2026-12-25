-- The first time in a region by boat: its opening is not played, and its
-- story is left as if it had been (`after` in Shores.lua).
local Arrival = {}

-- Emerald's opening is another one for a girl: hers is the house next door.
local function swapped(name, pairs_)
  return (name:gsub("%u+", function(word)
    for from, to in pairs(pairs_) do
      if word:sub(1, #from) == from then return to .. word:sub(#from + 1) end
    end
  end))
end

-- The names of `list` as the player's own opening would leave them.
local function each(after, isGirl, list, work)
  for key, value in pairs(list) do
    local name = type(key) == "string" and key or value
    if isGirl and after.girl then name = swapped(name, after.girl) end
    work(name, value)
  end
end

-- `ids`: the region's flags and variables by name, where Emerald keeps them.
-- `starter`: the number of the first Pokemon in the region left behind.
function Arrival.apply(after, ids, store, isGirl, starter)
  each(after, isGirl, after.set, function(name) store.flags[ids.flag(name)] = true end)
  each(after, isGirl, after.clear, function(name) store.flags[ids.flag(name)] = false end)
  each(after, isGirl, after.vars, function(name, value) store.vars[ids.var(name)] = value end)
  store.vars[ids.var("VAR_STARTER_MON")] = after.starter[starter] or 0
end

return Arrival
