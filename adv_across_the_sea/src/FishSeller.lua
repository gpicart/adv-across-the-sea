-- The man of the POKéMON CENTER of Kanto's ROUTE 4, who sells a MAGIKARP, has
-- crossed the sea: he sells another one in SLATEPORT CITY's and in OLIVINE
-- CITY's.  Whoever bought one before is told that it was somebody else.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")
local StarterGift = require(folder .. "StarterGift")
local MapmakerPeople = require(folder .. "MapmakerPeople")

local FishSeller = {}

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE, YES_NO = ScriptRows.MESSAGE, ScriptRows.YES_NO
local NO, SET = 0, 1

-- `sold`: a flag that no game uses; `from`: what he denies elsewhere.
FishSeller.PLACES = {
  hoenn = { map = "EM_SLATEPORT_CITY_POKEMON_CENTER_1F", at = { x = 12, y = 4, facing = "down" }, sold = 0x2F40,
    key = "sea:fishSeller:", from = "SLATEPORT? HOENN" },
  johto = { map = "JO_OLIVINE_CENTER", at = { x = 12, y = 4, facing = "down" }, sold = 0x2F4F,
    key = "sea:fishSellerJohto:", from = "OLIVINE? JOHTO" },
}
FishSeller.PRICE = 500
local PERSON, KANTO = 141, "ROUTE 4? KANTO"
local SPRITE, SOLD_IN_KANTO = "OBJ_EVENT_GFX_BALDING_MAN", 0x249 -- FireRed's numbers
local MAGIKARP = 129

FishSeller.TEXTS = {
  stranger = "MAN: %s? Never\nset foot there in my life!\\p"
    .. "It must have been some other honest\nman.",
  offer = "MAN: Psst! See this MAGIKARP? It swam\nhere all the way from KANTO.\\p"
    .. "A champion of the sea, for just ¥500!\nWhat do you say?",
  no = "MAN: Think it over. It isn't going\nanywhere. I mean, it's resting!",
  poor = "MAN: That's not ¥500. I'm generous,\nbut not that generous!",
  bye = "MAN: If it swims on its side, that's\nits racing style. No refunds!",
  sold = "MAN: That was my last champion, and I\ndon't give refunds.\\p"
    .. "I'm off to look for more. The sea is\nfull of them!",
}

local function ifFlag(flag, target)
  return { op = "checkflag", flag = flag, [1] = flag },
    { op = "goto_if", cond = SET, target = target, [1] = SET, [2] = target }
end

local MONEY_BOX = { op = "hidemoneybox", [1] = 0, [2] = 0 }

-- Where he may have sold one before: { flag, from }.  `kanto`: the flag of
-- Kanto's.
local function before(id, kanto)
  local out = { { flag = kanto, from = KANTO } }
  for _, other in ipairs({ "hoenn", "johto" }) do
    local place = FishSeller.PLACES[other]
    if other ~= id then out[#out + 1] = { flag = place.sold, from = place.from } end
  end
  return out
end

local function talks(key, sold, id, kanto, out)
  local asks = {}
  for i, one in ipairs(before(id, kanto)) do
    local name = key .. "stranger" .. i
    asks = join(asks, { ifFlag(one.flag, name) })
    out[name] = join({ say(name, MESSAGE) }, jump(key .. "offer"))
  end
  out[key .. "talk"] = join({ op = "lock" }, { op = "faceplayer" }, { ifFlag(sold, key .. "sold") }, asks,
    jump(key .. "offer"))
end

-- `id`: of PLACES; `kanto`: the flag of who bought Kanto's; `specials`: the
-- game's screens that name a POKéMON (StarterGift.lua).
function FishSeller.scripts(id, kanto, specials)
  local KEY, sold = FishSeller.PLACES[id].key, FishSeller.PLACES[id].sold
  local function ending(name)
    return join({ say(KEY .. name, MESSAGE) }, MONEY_BOX, { op = "release" }, { op = "end" })
  end
  local paid = { { op = "removemoney", [1] = FishSeller.PRICE, [2] = 0 },
    { op = "setflag", flag = sold, [1] = sold } }
  local out = StarterGift.giving(KEY, specials, paid)
  talks(KEY, sold, id, kanto, out)
  out[KEY .. "offer"] = join({ op = "showmoneybox", [1] = 0, [2] = 0, [3] = 0 }, { say(KEY .. "offer", YES_NO) },
    { when(NO, KEY .. "no") }, { op = "checkmoney", [1] = FishSeller.PRICE, [2] = 0 }, { when(NO, KEY .. "poor") },
    MONEY_BOX, { op = "setvar", [1] = StarterGift.SPECIES, [2] = MAGIKARP },
    { op = "call", target = KEY .. "give", [1] = KEY .. "give" }, jump(KEY .. "bye"))
  out[KEY .. "bye"] = join({ ifFlag(sold, KEY .. "thanks") }, { op = "release" }, { op = "end" })
  out[KEY .. "thanks"] = join({ say(KEY .. "bye", MESSAGE) }, { op = "release" }, { op = "end" })
  for _, name in ipairs({ "no", "poor", "sold" }) do out[KEY .. name] = ending(name) end
  return out
end

function FishSeller.texts(id)
  local key = FishSeller.PLACES[id].key
  local out = StarterGift.texts(key)
  for name, words in pairs(FishSeller.TEXTS) do
    if name ~= "stranger" then out[key .. name] = words end
  end
  for i, one in ipairs(before(id)) do out[key .. "stranger" .. i] = FishSeller.TEXTS.stranger:format(one.from) end
  return out
end

-- When the game is ready.  `kanto`: its row, for its numbers and his picture;
-- `maps`: the game's.  Where a region is closed he is not.
function FishSeller.install(engine, kanto, maps)
  local bundle, names = engine.Space.ensureBundle(nil), kanto.numbers.to.specials.byName
  local specials = { name = names.ChangePokemonNickname, nameInPc = names.ChangeBoxPokemonNickname }
  local number = kanto.numbers.from.event_objects.byName[SPRITE] + kanto.region.sprites
  local sprite, touched = { id = number, region = kanto.region.id }, {}
  for id, place in pairs(FishSeller.PLACES) do
    local events = bundle.events[place.map]
    if events then
      local scripts = FishSeller.scripts(id, kanto.numbers:flag(SOLD_IN_KANTO), specials)
      for name, rows in pairs(scripts) do rawset(bundle.scripts, name, rows) end
      for name, words in pairs(FishSeller.texts(id)) do bundle.text[name] = engine.TextIR.fromAscii(words) end
      events.objects[#events.objects + 1] = MapmakerPeople.person(PERSON, place.at, sprite, 0, place.key .. "talk")
      touched[place.map] = maps[place.map]
    end
  end
  engine.Space.attachEventsToMaps(touched, bundle)
end

return FishSeller
