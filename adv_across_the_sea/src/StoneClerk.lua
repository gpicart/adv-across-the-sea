-- The clerks who sell only the stones of evolution.  Goldenrod's is with the
-- rest of its DEPT. STORE (src/PlaceGoldenrodStore.lua); this is the one of
-- LILYCOVE's, on 3F, between the two of the game.
local StoneClerk = {}

StoneClerk.MAP = "EM_LILYCOVE_CITY_DEPARTMENT_STORE_3F"
StoneClerk.KEY = "sea:stoneClerk"
-- Fire, Water, Thunder, Leaf, Sun and Moon Stone, as in Goldenrod.
StoneClerk.ITEMS = { 95, 97, 96, 98, 93, 94 }
StoneClerk.PERSON = 142
local BESIDE = { x = 8, y = 2 } -- who sells the vitamins

-- The games give the MOON STONE no price, as nobody sells it, and it would be
-- free.  This is the other stones'.
local PRICE = 2100

function StoneClerk.register(content) content.items:patch("MOON_STONE", { price = PRICE }) end

-- What a clerk says and does, with another list.
function StoneClerk.script(rows, key)
  local out = {}
  for i, row in ipairs(rows) do
    out[i] = row.op == "pokemart" and { op = row.op, items = key, [1] = key } or row
  end
  return out
end

local function clerkOf(events)
  for _, person in ipairs(events.objects) do
    if person.x == BESIDE.x and person.y == BESIDE.y then return person end
  end
end

-- When the game is ready.  `maps`: the game's.
function StoneClerk.install(engine, maps)
  local bundle, KEY = engine.Space.ensureBundle(nil), StoneClerk.KEY
  local events = bundle.events[StoneClerk.MAP]
  local other = events and clerkOf(events)
  if not other then return end
  engine.Marts.ensure()
  engine.Marts._byKey[KEY] = { key = KEY, items = StoneClerk.ITEMS }
  rawset(bundle.scripts, KEY, StoneClerk.script(bundle.scripts[other.scriptKey], KEY))
  local person = {}
  for field, value in pairs(other) do person[field] = value end
  person.localId, person.index, person.scriptKey, person.scriptPtr = StoneClerk.PERSON, StoneClerk.PERSON, KEY, nil
  person.x = BESIDE.x + 1
  events.objects[#events.objects + 1] = person
  engine.Space.attachEventsToMaps({ [StoneClerk.MAP] = maps[StoneClerk.MAP] }, bundle)
end

return StoneClerk
