-- Devon's scenes about the POKéNAV: the box that says where it is, and the
-- lesson outside, cut short.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local NavScenes = Kit.module("NavScenes")

local GOT, HAS, ADDED, LESSON, IS_PAD = 10, 20, 30, 471, 29120

local function row(op, value) return { op = op, [1] = value } end
local function words(key) return { op = "loadword", value = key, [1] = 0, [2] = key } end

local function newBundle()
  return { text = {}, events = {
    EM_RUSTBORO_CITY_DEVON_CORP_3F = { mapScripts = { "office" } }, EM_RUSTBORO_CITY = { mapScripts = { "street" } },
  }, scripts = {
    office = { row("waitfanfare"), row("setflag", GOT), row("setflag", 11), words("device"), row("end") },
    street = { row("lockall"), words("asks"), row("callstd", 4), row("closemessage"), row("setflag", HAS),
      row("playse", 36), words("added"), row("callstd", 4), row("closemessage"), row("goto", "loop"),
      row("setflag", ADDED), row("special", 472), row("waitstate"), row("special", LESSON), row("waitstate"),
      words("bye"), row("callstd", 4), row("setvar", 7), row("end") },
    other = { row("setflag", GOT) },
  } }
end

local isPad = true
local engine = { Natives = { ALLOW = {} }, TextIR = { fromAscii = function(text) return text end } }
local names = { flags = { FLAG_SYS_POKENAV_GET = GOT, FLAG_HAS_MATCH_CALL = HAS,
  FLAG_ADDED_MATCH_CALL_TO_POKENAV = ADDED }, specials = { OpenPokenavForTutorial = LESSON } }
local bundle = newBundle()
NavScenes.install(engine, bundle, names, function() return isPad end)

local function ops(rows)
  local out = {}
  for index, one in ipairs(rows) do out[index] = one.op end
  return table.concat(out, " ")
end

local office = bundle.scripts.office
t.equal(ops(office), "waitfanfare specialvar compare_var_to_value call_if setflag setflag loadword end",
  "MR. STONE's box is before what the scene writes down")
t.equal(office[4].target, "sea:nav:kept", "and is ours")
t.equal(ops(bundle.scripts["sea:nav:kept"]), "loadword callstd return", "one box, and back to the scene")
t.equal(#bundle.scripts.other, 1, "no other place is touched")

local street = bundle.scripts.street
t.equal(ops({ unpack(street, 1, 5) }), "lockall specialvar compare_var_to_value goto_if loadword",
  "the scientist asks for the POKéPAD instead")
t.equal(#street, 22, "and the lesson is whole for the other menu")
local short = bundle.scripts[street[4].target]
t.equal(ops(short), "loadword callstd closemessage setflag playse loadword callstd closemessage setflag"
  .. " loadword callstd setvar end", "ours has no lesson")
t.equal(short[1].value .. " " .. short[6].value .. " " .. short[10].value, "sea:nav:asks sea:nav:added bye",
  "our words, and his goodbye")
t.equal(short[4][1] .. " " .. short[9][1], HAS .. " " .. ADDED, "both flags of MATCH CALL are set")

local asked = engine.Natives.ALLOW["special:" .. IS_PAD]
t.equal(select(2, asked()), 1, "with a POKéPAD")
isPad = false
t.equal(select(2, asked()), 0, "and with MENU on CLASSIC")

for name, said in pairs(NavScenes.WORDS) do
  t.equal(bundle.text["sea:nav:" .. name], said, name .. " is written")
  Kit.fits(t, said, name)
end

t.finish()
