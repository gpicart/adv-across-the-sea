-- The first POKéMON of each region: which trios are offered, which one a
-- number is, the games' scripts once they are changed, and the screen.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants()
local Starters, Scripts, Gift = Kit.module("Starters"), Kit.module("StarterScripts"), Kit.module("StarterGift")

local kept = {}
local save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
local starters = Starters.new({ Kit.module("Johto"), unpack(Kit.module("Regions")) }, save)
local KANTO, JOHTO, HOENN = unpack(Starters.TRIOS)

local function ids(list)
  local out = {}
  for i, trio in ipairs(list) do out[i] = trio.id end
  return table.concat(out, " ")
end

-- Before anything is chosen each region has its game's.
t.equal(ids(starters:offered("kanto")), "kanto johto hoenn", "all three to begin with")
t.check(starters:chosen("kanto") == nil and starters:trio("kanto") == KANTO, "Kanto's own until one is chosen")
t.check(starters:species("kanto", 1) == 7 and starters:species("kanto", 2) == 4, "Kanto counts water before fire")
t.check(starters:species("hoenn", 1) == 280 and starters:species("hoenn", 2) == 283, "Hoenn fire before water")

-- One each.
starters:choose("kanto", JOHTO)
t.equal(ids(starters:offered("hoenn")), "kanto hoenn", "the other region does not offer it")
t.equal(ids(starters:offered("kanto")), "kanto johto hoenn", "its own still does")
starters:choose("hoenn", HOENN)
t.equal(ids(starters:offered("johto")), "kanto", "and a third region has what is left")
t.equal(kept.starters.kanto, "johto", "the second choice keeps the first")
t.equal(starters:species("kanto", 1), 158, "the number is the type in any trio")
t.equal(starters:species("kanto", 9), 152, "what is no number is the first one")
for _, region in ipairs({ "kanto", "johto", "hoenn" }) do
  for _, kind in ipairs(Starters.TYPES) do
    t.equal(starters:species(region, starters:numberOf(region, kind)), starters:trio(region).species[kind],
      region .. " " .. kind)
  end
end

-- The scripts of the balls, as small as they can be.
local function text(words) return { { t = "text", s = words }, { t = "eos" } } end
local bundle = {
  text = { ball = text("You want CHARMANDER?"), other = text("Hello.") },
  events = { LAB = { objects = { { scriptKey = "ball" } }, scene = "scene" } },
  scripts = {
    ball = {
      { op = "setvar", [1] = 0x4002, [2] = 4 }, { op = "setvar", [1] = 0x4003, [2] = 7 },
      { op = "loadword", value = "ball" }, { op = "goto", target = "told" },
    },
    told = { { op = "loadword", value = "other" }, { op = "release" }, { op = "end" } },
    scene = { { op = "setvar", [1] = 0x4055, [2] = 2 }, { op = "end" } },
    away = { { op = "end" } },
  },
}
local reached = Scripts.reached(bundle, "LAB")
t.check(reached.ball and reached.told and reached.scene and not reached.away, "what the map leads to, and no more")
t.equal(Scripts.fillBalls(bundle, reached, 77), 1, "the ball is found")
Scripts.rename(bundle, reached, { "CHARMANDER" }, { op = "buffer" })
local ball = bundle.scripts.ball
t.check(ball[3].op == "special" and ball[3][1] == 77 and ball[4].op == "buffer", "filled, and then named")
t.check(bundle.text.ball[1].s == "You want " and bundle.text.ball[2].t == "strvar" and bundle.text.ball[3].s == "?",
  "with the name taken out of the text")
t.equal(bundle.text.other[1].s, "Hello.", "the other texts stay")
local scene = { var = 0x4055, value = 2 }
local asking = Scripts.addAsking(bundle, "kanto:", Starters.TRIOS, 78)
t.check(Scripts.askInScene(bundle, reached, scene, asking) and bundle.scripts.scene[1].target == asking,
  "Oak asks before the balls are free")
t.check(Scripts.askAgain(bundle, "told", scene, asking) and bundle.scripts.told[3].target == asking,
  "and when he is talked to")
for _, row in ipairs(bundle.scripts[asking]) do
  if row.op == "call_if" then t.check(bundle.scripts[row.target], "his words for " .. row.target) end
end

-- The gift where the opening is not played.
local gift, texts = Gift.scripts("g:", { choose = 1, name = 2, nameInPc = 3 }), Gift.texts("g:")
for key, rows in pairs(gift) do
  t.equal(rows[#rows].op, "return", key .. " goes back to who called it")
  for _, row in ipairs(rows) do
    if row.op == "goto_if" then t.check(gift[row.target], key .. " goes to " .. row.target) end
    if row.op == "loadword" then t.check(texts[row.value], key .. " says " .. row.value) end
  end
end

-- The screen.
local cries = {}
local engine = {
  PalFade = { ALL = 1, BLACK = 0, new = function()
    return { beginFade = function() end, updateFade = function() end, fadeActive = function() return false end }
  end },
  Kit = { stepper = function() return {} end, playSe = function() end },
  Audio = { playCry = function(species) cries[#cries + 1] = species end },
}
local Choice, Strips = Kit.module("TrioChoice"), Kit.module("RegionStrips")
local rows = { { name = "KANTO", species = { 1, 4, 7 } }, { name = "HOENN", species = { 277, 280, 283 } } }
local function press(screen, ...)
  local answer
  for _, key in ipairs({ ... }) do answer = screen:frame({ new = { [key] = true } }) end
  return answer or screen:frame({ new = {} })
end
local answer = press(Choice.new(rows, engine, { cursor = 2 }), "right", "a")
t.check(answer and answer.trio == 2 and answer.slot == nil, "it stops at the last region")
answer = press(Choice.new(rows, engine, {}), "left", "b", "right", "a")
t.equal(answer and answer.trio, 2, "B does not leave")
local one = Choice.new(rows, engine, { one = true })
t.check(press(one, "a", "right", "b", "right", "a", "right", "right", "right") == nil, "A opens a region, B closes it")
answer = press(one, "a")
t.check(answer.trio == 2 and answer.slot == 3 and cries[1] == 283, "and one of the three answers with its cry")

-- The regions always share the whole width.
for cursor = 1, 3 do
  local open = { 0, 0, 0 }
  open[cursor] = 1
  local edges = Strips.edges(open, 0, cursor)
  for i = 2, #edges do t.check(edges[i] > edges[i - 1], "no region is lost") end
end

-- The sceneries leave no pixel without a colour.
for _, name in ipairs({ "Kanto", "Johto", "Hoenn" }) do
  local seen, count = {}, 0
  local pixels = Kit.module("Pixels").new(240, 120, function(x, y, rgb)
    if not seen[y * 240 + x] then count = count + 1 end
    seen[y * 240 + x] = true
    if #rgb ~= 3 then t.check(false, name .. " has a colour that is none") end
  end)
  Kit.module("Scenery" .. name)(pixels)
  t.equal(count, 240 * 120, name .. " is all drawn")
end
t.finish()
