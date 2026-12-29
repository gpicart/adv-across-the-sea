-- Whose mother is in each region's first house, and what she says there and
-- on the phone to who came on the boat.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Mothers, MotherWords = Kit.module("Mothers"), Kit.module("MotherWords")
local PhoneWords, CallWords = Kit.module("PhoneWords"), Kit.module("CallWords")
Kit.constants() -- the engine's folder
local TextIR = require("src.core.game3.scripting.text_ir")

local me, session, came = nil, { gender = 0 }, {}
local characters = { current = function() return me end }
local machine = { getText = function(_, key) return "own " .. key end }
local texts = { ir = function(key) return "own " .. key end }
local mothers = Mothers.new({ TextIR = TextIR, Vm = machine, RomText = texts,
  Runtime = { getSession = function() return session end } }, characters,
  function(region) return came[region] == true end)

local function names(id, gender)
  me = id and { id = id, gender = gender }
  return table.concat({ mothers:name("kanto"), mothers:name("hoenn"), mothers:name("johto") }, " ")
end
t.equal(names("red", 0), "MOM MOM MOM", "the player's, without the boat")
came = { hoenn = true, johto = true }
t.equal(names("red", 0), "MOM BRENDAN's MOM ETHAN's MOM", "from Kanto")
t.equal(names("leaf", 1), "MOM MAY's MOM ETHAN's MOM", "a girl's rival is BRENDAN")
came = { kanto = true, johto = true }
t.equal(names("brendan", 0), "RED's MOM MOM ETHAN's MOM", "from Hoenn")
came = { kanto = true, hoenn = true, johto = true }
t.equal(names("red", 0), "LEAF's MOM BRENDAN's MOM ETHAN's MOM", "never the player's own name: RED")
t.equal(names("brendan", 0), "RED's MOM RUBY's MOM ETHAN's MOM", "BRENDAN")
t.equal(names("may", 1), "RED's MOM SAPPHIRE's MOM ETHAN's MOM", "MAY")
t.equal(names("ethan", 0), "RED's MOM BRENDAN's MOM KRIS's MOM", "ETHAN")
t.equal(names("lyra", 1), "RED's MOM MAY's MOM KRIS's MOM", "LYRA, whose friend is ETHAN")
session.gender = 1
t.equal(names(nil), "RED's MOM SAPPHIRE's MOM ETHAN's MOM", "a save from before there was a choice")

-- Her words.
names("red", 0)
t.equal(mothers:words("kanto", "Dear!", "I'm {MOM}. {PLAYER}, call {KID}!"),
  "I'm LEAF's MOM. {PLAYER}, call LEAF!", "to who is not hers")
t.equal(mothers:words("kanto", "Dear!"), "Dear!", "the same, when there are no others")
came = {}
t.equal(mothers:words("kanto", "Dear!", "Hello."), "Dear!", "to her own")

-- The games' texts, by their first line.
local function said(ir) return TextIR.toAscii(ir, { playerName = "AAA" }) end
mothers:addGame("kanto", { ["kanto:1"] = TextIR.fromAscii("{PLAYER}'s house"),
  ["2"] = TextIR.fromAscii("{PLAYER}'s house"), ["kanto:3"] = TextIR.fromAscii("Hi!\n{PLAYER}'s house") },
  MotherWords.kanto, function(key) return key:find("kanto:", 1, true) == 1 end)
mothers:install()
t.equal(machine:getText("kanto:1"), "own kanto:1", "at home the game says its own")
came = { kanto = true }
t.equal(said(machine:getText("kanto:1")), "LEAF's house", "in a script")
t.equal(said(texts.ir("kanto:1")), "LEAF's house", "and on the engine's screens")
t.equal(texts.ir("2") .. machine:getText("kanto:3"), "own 2own kanto:3", "the others stay")

-- They all fit, and none is left in the mouth of the player's mother.
local function check(words, what)
  Kit.fits(t, words, what)
  t.check(not words:gsub("{MOM}", ""):find("MOM"), what .. " is not the player's MOM")
  t.check(TextIR.fromAscii(words), what .. " can be read")
end
for _, region in ipairs({ "kanto", "hoenn" }) do
  for line, words in pairs(MotherWords[region]) do check(words, line) end
end
for region, rows in pairs(PhoneWords.otherMother) do
  for key, words in pairs(rows) do
    check(words, region .. " " .. key)
    t.check(PhoneWords.mother[region][key], region .. "'s own mother says something then, too")
  end
end
for _, row in ipairs(Kit.module("CallList")) do
  if row.elsewhere then
    check(row.elsewhere, row.id)
    t.equal(row.name, Mothers.NAME, row.id .. " is a mother's")
  end
end
local _, name = CallWords.read(TextIR.fromAscii("BRENDAN's MOM: Hi!"))
t.equal(name, "BRENDAN's MOM", "the tab of a call has her whole name")

t.finish()
