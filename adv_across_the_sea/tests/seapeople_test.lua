-- Who knows of the other side of the sea: the nurses, who are cousins, and the
-- man who sells a MAGIKARP in SLATEPORT CITY.  And the bird over both.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local NurseCousins, FishSeller = Kit.module("NurseCousins"), Kit.module("FishSeller")
local KANTO, HOENN = NurseCousins.REGIONS.kanto, NurseCousins.REGIONS.hoenn

-- The nurses.
local flags, here, ran = {}, "hoenn", nil
local engine = {
  Flags = { getFlag = function(_, _, id) return flags[id] == true end,
    setFlag = function(_, _, id, on) flags[id] = on end },
  Space = { store = {} }, TextIR = { fromAscii = function(text) return text end },
  Ops = { dispatch = function(_, row) ran = row.target end },
}
local cousins, bundle = NurseCousins.new(engine, function() return here end), { scripts = {}, text = {} }
cousins:add(bundle)
cousins:install()
local function call(target, op)
  engine.Ops.dispatch({}, { op = op or "call", target = target })
  return ran
end

t.equal(call(HOENN.script), HOENN.script, "the first nurse of all has nobody to speak of")
here = "kanto"
t.equal(call("other"), "other", "only the nurses' script is changed")
t.equal(call(KANTO.script, "goto"), KANTO.script, "and only when it is called")
local ours = call(KANTO.script)
t.check(bundle.scripts[ours] and bundle.text[ours], "across the sea, hers has a script and words")
local calls
for _, row in ipairs(bundle.scripts[ours]) do calls = row.op == "call" and row.target or calls end
t.equal(calls, KANTO.script, "and she heals all the same")
t.equal(call(KANTO.script), KANTO.script, "once")
here = "hoenn"
t.equal(call(HOENN.script), HOENN.script, "the first region's says nothing later")
flags = { [KANTO.healed] = true }
t.check(call(HOENN.script) ~= HOENN.script, "who began in Kanto hears it in Hoenn")
here = "johto"
t.equal(call(KANTO.script), KANTO.script, "a region without words is left as it is")

-- The salesman: every script he goes to is there, with its words.
local KNOWN = 77
for id, place in pairs(FishSeller.PLACES) do
  local scripts, texts = FishSeller.scripts(id, KNOWN, { name = 1, nameInPc = 2 }), FishSeller.texts(id)
  local paid, asked = 0, 0
  for name, rows in pairs(scripts) do
    for _, row in ipairs(rows) do
      if row.target then t.check(scripts[row.target], name .. " goes to " .. row.target) end
      if row.op == "loadword" then t.check(texts[row.value], name .. " says " .. row.value) end
      if row.op == "removemoney" then
        paid = paid + 1
        t.equal(row[1], FishSeller.PRICE, name .. " takes the price")
      end
      if row.op == "checkflag" and row.flag ~= place.sold then asked = asked + 1 end
    end
  end
  t.equal(paid, 2, "paid once it is in the party or in the PC, and not when there is no room")
  t.equal(asked, 2, "he knows who bought one in the other two regions")
  for i = 1, 2 do Kit.fits(t, texts[place.key .. "stranger" .. i], id .. " " .. i) end
end

-- The bird's shadow.
local BirdShadow, Art = Kit.module("BirdShadow"), Kit.module("BirdShadowArt")
local time, cries, party = 0, 0, {}
engine.Map = { current = "EM_ROUTE101", currentDef = function() return { mapType = 3 } end }
engine.Player, engine.Field = { cellX = 5, cellY = 5 }, { isLocked = function() return false end }
engine.Audio = { playCry = function() cries = cries + 1 end }
engine.Runtime = { getSession = function() return { party = party } end }
flags, here = {}, "hoenn"
local bird = BirdShadow.new(engine, function() return here end, function() return time end)
local function walk(steps)
  for _ = 1, steps do
    engine.Player.cellY = engine.Player.cellY + 1
    if bird.waits then bird:watch() end
  end
end
bird:enter()
walk(9)
t.equal(cries, 0, "not before the first POKéMON")
party[1] = {}
bird:enter()
walk(3)
t.equal(cries, 0, "nor as soon as the player arrives")
walk(6)
t.equal(cries, 1, "she passes")
t.check(bird:place(0) and select(2, bird:place(0)) > select(2, bird:place(1)), "going north")
t.equal(bird:place(60), nil, "and is gone")
bird:enter()
walk(9)
t.equal(cries, 1, "once")
flags, engine.Map.current = {}, "EM_ROUTE110"
bird:enter()
walk(9)
t.equal(cries, 1, "no other road brings her")
here, engine.Map.current = "kanto", "FR_VERMILION_CITY"
bird:enter()
walk(9)
t.equal(cries, 2, "but another region does")
flags = {}
bird:forget()
here = "hoenn"
bird:enter()
walk(9)
t.equal(cries, 2, "another save's region does not count")
for i, rows in ipairs(Art.frames) do t.equal(#rows, Art.height, "every row of picture " .. i) end
t.finish()
