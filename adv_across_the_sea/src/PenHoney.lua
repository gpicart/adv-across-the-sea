-- The kinds of HONEY for the tree of a pen (src/HomePen.lua), as gpicart chose
-- them: any brings rare visitors twice as often, and each but the first only
-- those of one of the rare groups of the list, by its place among them.
local PenHoney = {}

PenHoney.LIST = {
  { name = "SWEET", price = 300, color = { "f8ce42", "d08c21", "fff7b5" } },
  { name = "BABY", price = 500, rare = 1, color = { "f79cb5", "ce6384", "ffdee7" } },
  { name = "MEADOW", price = 1000, rare = 2, color = { "73c652", "398c42", "ceefa5" } },
  { name = "WILD", price = 1500, rare = 3, color = { "528ce7", "3152a5", "b5d6ff" } },
  { name = "ROYAL", price = 2500, rare = 4, color = { "a56bd6", "6b3994", "e7c6ff" } },
}

-- The rare groups of a list, in its order.
function PenHoney.groups(list)
  local out = {}
  for _, group in ipairs(list) do
    if not group.part then out[#out + 1] = group end
  end
  return out
end

-- The only group that comes with what is on the tree, or nothing.
function PenHoney.groupOf(record, list)
  return record.honey > 0 and record.rare and PenHoney.groups(list)[record.rare] or nil
end

-- Whether it is this one that is on the tree.
function PenHoney.isOn(record, honey) return record.honey > 0 and record.rare == honey.rare end

return PenHoney
