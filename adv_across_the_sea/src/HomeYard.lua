-- The yard behind a house of the player's (docs/dev/house-plan.md): its beds
-- of earth, the bushes over those that wait for GARDEN, the WAILMER PAIL and
-- the GARDENER.  A place's file says where they stand:
--
--   key       begins the names of its flags
--   beds      { x, y } of each one; the last ones wait for GARDEN
--   first     the number, in the save, of the tree of the first bed
--   gardener  { x, y, way }
--   pail      { x, y }
--   pen       as src/HomePen.lua reads it
local HomeYard = {}

HomeYard.OPEN = 8 -- beds that come with the house
-- What each yard keeps in the save.
HomeYard.FLAGS = { "PAIL", "GARDEN", "GARDENER", "GARDENER_AWAY", "PEN1", "PEN2", "PEN3" }

local BUSH = { { "say", "A wild bush covers this bed.\nGARDEN, in the PC, has it cleared." } }

local GARDENER = {
  { "call", "gardenBasket", cases = { {
    { "tell", "The garden is doing fine!\nThis is what I picked for you." },
    { "loop", { "call", "gardenBasket",
      cases = { { { "gift", yes = { { "call", "gardenTaken" } }, no = {
        { "say", "Your BAG is full. I'll keep\nthe rest here for you!" }, { "stop" } } }, { "again" } } },
      no = { { "say", "That's all for now. I planted\neverything again!" } } } },
  } }, no = { { "say", "I water every bed that has a BERRY\nin it, every day.\\p"
    .. "When they are ripe, I pick them for\nyou and plant them again." } } },
}

function HomeYard.flag(yard, name) return yard.key .. "_" .. name end

-- `first`: the number of the first one.
function HomeYard.addFlags(flags, yard, first)
  for i, name in ipairs(HomeYard.FLAGS) do flags[HomeYard.flag(yard, name)] = first + i - 1 end
  return flags
end

-- The people of its map (src/OwnEvents.lua).  Who is first is who is spoken
-- to: a bush hides the bed under it.
function HomeYard.people(yard)
  local out, at = {}, yard.gardener
  for i = HomeYard.OPEN + 1, #yard.beds do
    out[#out + 1] = { "OBJ_EVENT_GFX_CUT_TREE", yard.beds[i][1], yard.beds[i][2], "down", name = "bush" .. i,
      hidden = HomeYard.flag(yard, "GARDEN"), talk = BUSH }
  end
  for i, bed in ipairs(yard.beds) do
    out[#out + 1] = { "OBJ_EVENT_GFX_BERRY_TREE", bed[1], bed[2], "down", name = "bed" .. i,
      tree = yard.first + i - 1 }
  end
  out[#out + 1] = { "OBJ_EVENT_GFX_OLD_WOMAN", at[1], at[2], at[3], name = "gardener",
    hidden = HomeYard.flag(yard, "GARDENER_AWAY"), talk = GARDENER }
  out[#out + 1] = { "OBJ_EVENT_GFX_ITEM_BALL", yard.pail[1], yard.pail[2], "down", name = "pail",
    hidden = HomeYard.flag(yard, "PAIL"), found = "ITEM_WAILMER_PAIL" }
  return out
end

-- Before its people are seen: the pail is for who has none, the GARDENER
-- comes once hired, and the pen has its visitors.
function HomeYard.arrives(yard)
  local away = HomeYard.flag(yard, "GARDENER_AWAY")
  return {
    { "ifItem", "ITEM_WAILMER_PAIL", yes = { { "set", HomeYard.flag(yard, "PAIL") } } },
    { "ifSet", HomeYard.flag(yard, "GARDENER"), yes = { { "clear", away } }, no = { { "set", away } } },
    { "call", "penArrives" },
  }
end

return HomeYard
