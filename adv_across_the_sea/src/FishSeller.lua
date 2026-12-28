-- The man of the POKéMON CENTER of Kanto's ROUTE 4, who sells a MAGIKARP, has
-- crossed the sea: he sells another one in SLATEPORT CITY's.  Whoever bought
-- his first one is told that it was somebody else.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")
local StarterGift = require(folder .. "StarterGift")
local MapmakerPeople = require(folder .. "MapmakerPeople")

local FishSeller = {}

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE, YES_NO = ScriptRows.MESSAGE, ScriptRows.YES_NO
local NO, SET = 0, 1

FishSeller.MAP = "EM_SLATEPORT_CITY_POKEMON_CENTER_1F"
FishSeller.AT = { x = 12, y = 4, facing = "down" }
FishSeller.SOLD = 0x2F40 -- a flag that no game uses
FishSeller.PRICE = 500
local KEY, PERSON = "sea:fishSeller:", 141
local SPRITE, SOLD_IN_KANTO = "OBJ_EVENT_GFX_BALDING_MAN", 0x249 -- FireRed's numbers
local MAGIKARP = 129

FishSeller.TEXTS = {
  stranger = "MAN: ROUTE 4? KANTO? I've never set\nfoot there in my life!\\p"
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

local function ending(name)
  return join({ say(KEY .. name, MESSAGE) }, MONEY_BOX, { op = "release" }, { op = "end" })
end

-- `known`: the flag of who bought Kanto's; `specials`: the game's screens that
-- name a POKéMON (StarterGift.lua).
function FishSeller.scripts(known, specials)
  local paid = { { op = "removemoney", [1] = FishSeller.PRICE, [2] = 0 },
    { op = "setflag", flag = FishSeller.SOLD, [1] = FishSeller.SOLD } }
  local out = StarterGift.giving(KEY, specials, paid)
  out[KEY .. "talk"] = join({ op = "lock" }, { op = "faceplayer" }, { ifFlag(FishSeller.SOLD, KEY .. "sold") },
    { ifFlag(known, KEY .. "stranger") }, jump(KEY .. "offer"))
  out[KEY .. "stranger"] = join({ say(KEY .. "stranger", MESSAGE) }, jump(KEY .. "offer"))
  out[KEY .. "offer"] = join({ op = "showmoneybox", [1] = 0, [2] = 0, [3] = 0 }, { say(KEY .. "offer", YES_NO) },
    { when(NO, KEY .. "no") }, { op = "checkmoney", [1] = FishSeller.PRICE, [2] = 0 }, { when(NO, KEY .. "poor") },
    MONEY_BOX, { op = "setvar", [1] = StarterGift.SPECIES, [2] = MAGIKARP },
    { op = "call", target = KEY .. "give", [1] = KEY .. "give" }, jump(KEY .. "bye"))
  out[KEY .. "bye"] = join({ ifFlag(FishSeller.SOLD, KEY .. "thanks") }, { op = "release" }, { op = "end" })
  out[KEY .. "thanks"] = join({ say(KEY .. "bye", MESSAGE) }, { op = "release" }, { op = "end" })
  for _, name in ipairs({ "no", "poor", "sold" }) do out[KEY .. name] = ending(name) end
  return out
end

function FishSeller.texts()
  local out = StarterGift.texts(KEY)
  for name, words in pairs(FishSeller.TEXTS) do out[KEY .. name] = words end
  return out
end

-- When the game is ready.  `kanto`: its row, for its numbers and his picture;
-- `maps`: the game's.
function FishSeller.install(engine, kanto, maps)
  local bundle, names = engine.Space.ensureBundle(nil), kanto.numbers.to.specials.byName
  local scripts = FishSeller.scripts(kanto.numbers:flag(SOLD_IN_KANTO),
    { name = names.ChangePokemonNickname, nameInPc = names.ChangeBoxPokemonNickname })
  for name, rows in pairs(scripts) do rawset(bundle.scripts, name, rows) end
  for name, words in pairs(FishSeller.texts()) do bundle.text[name] = engine.TextIR.fromAscii(words) end
  local objects = bundle.events[FishSeller.MAP].objects
  local number = kanto.numbers.from.event_objects.byName[SPRITE] + kanto.region.sprites
  local sprite = { id = number, region = kanto.region.id }
  objects[#objects + 1] = MapmakerPeople.person(PERSON, FishSeller.AT, sprite, 0, KEY .. "talk")
  engine.Space.attachEventsToMaps({ [FishSeller.MAP] = maps[FishSeller.MAP] }, bundle)
end

return FishSeller
