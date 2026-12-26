-- NEW GAME: the cards, going back, and the opening of the one that is chosen.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants()
local RegionChoice, NewGame = Kit.module("RegionChoice"), Kit.module("NewGame")
local CharacterChoice = Kit.module("CharacterChoice")
local RegionOpening = Kit.module("RegionOpening")

local fading = 0
local engine = {
  PalFade = { ALL = 1, BLACK = 0, new = function()
    return { beginFade = function() fading = 2 end, updateFade = function() fading = math.max(0, fading - 1) end,
      fadeActive = function() return fading > 0 end }
  end },
  Kit = { playSe = function() end, stepper = function()
    return { collect = function(self, input) self.new = input end,
      run = function(self, _, frame) return frame({ new = self.new }) end }
  end },
}
-- Presses each button once the screen listens, and what it answers.
local function press(screen, ...)
  local answer
  for _, button in ipairs({ ... }) do
    for _ = 1, 3 do answer = answer or screen:update({}, 0) end
    answer = answer or screen:update({ [button] = true }, 0)
  end
  for _ = 1, 3 do answer = answer or screen:update({}, 0) end
  return answer
end
local cards = { { name = "KANTO" }, { name = "HOENN" } }
local function choose() return RegionChoice.new(cards, engine) end

t.equal(press(choose(), "a"), 1, "the first card")
t.equal(press(choose(), "right", "a"), 2, "the second")
t.equal(press(choose(), "right", "right", "left", "left", "a"), 1, "no further than the ends")
t.equal(press(choose(), "right", "b"), 0, "back")
t.equal(press(choose(), "right"), nil, "nothing chosen yet")
local screen = choose()
t.equal(screen:update({ a = true }, 0), nil, "deaf while it appears")
for _ = 1, 40 do screen:update({}, 0) end
t.check(screen.opening == 1 and screen.open[1] == 1 and screen.open[2] == 0, "the first region is open")
screen:update({ right = true }, 0)
for _ = 1, 16 do screen:update({}, 0) end
t.check(screen.open[1] == 0 and screen.open[2] == 1, "and closes for the next one")

local told = {}
local function story(name)
  return { card = { name = name }, begin = function(state, context)
    told[#told + 1] = name .. state .. context
    return { update = function() return "done " .. name end, draw = function() end,
      destroy = function() told[#told + 1] = "end" end }
  end }
end
local people = { { name = "RED", place = "KANTO" }, { name = "LEAF", place = "KANTO" },
  { name = "BRENDAN", place = "HOENN" }, { name = "MAY", place = "HOENN" } }
local pointed, chosen, playing = {}, {}, nil
local screens = {
  region = function(_, cursor) return RegionChoice.new(cards, engine, cursor) end,
  character = function(cursor)
    pointed[#pointed + 1] = cursor
    return CharacterChoice.new(people, engine, cursor)
  end,
  chosen = function(number) chosen[#chosen + 1] = number end,
  music = function(on) playing = on end,
}
local function start()
  local kanto, hoenn = story("KANTO"), story("HOENN")
  kanto.character, hoenn.character = 1, 3
  return NewGame.new({ kanto, hoenn }, screens, "s", "c")
end
t.equal(press(start(), "b"), "menu", "B goes back to the main menu")
t.equal(playing, false, "and the song ends")
local game = start()
t.equal(playing, true, "the song plays from the first screen on")
t.equal(press(game, "right", "a", "b", "a", "right", "a"), "done HOENN", "the opening's own answer")
t.equal(table.concat(pointed, " "), "3 3", "Hoenn's first is pointed at, and B went back to Hoenn's card")
t.equal(table.concat(chosen, " "), "4", "the next one is chosen, before the opening begins")
game:destroy()
t.equal(table.concat(told, " "), "HOENNsc end", "told once, as the title screen began it, and closed")
start():destroy()
t.equal(#told, 2, "closing it before choosing is fine")

local naming = { templateFromManifest = function(_, name) return name end }
RegionOpening.wrapNaming(naming)
t.equal(naming.templateFromManifest({}, "RIVAL"), "PLAYER", "the rival's name is written like the player's")
t.equal(naming.templateFromManifest({}, "BOX"), "BOX", "the others as always")

local asked = CharacterChoice.new(people, engine)
t.check(asked.cards[1].shift ~= asked.cards[2].shift, "two from the same place are not in the same spot of it")
t.check(asked.question ~= choose().question, "and the question is another")

-- Oak's speech asks for FireRed's songs, which Emerald has by other names.
local firered, emerald = Kit.constants()
local numbers = Kit.module("RegionNumbers").new(Kit.module("Regions")[1], firered, emerald)
local songIds, songs = { MUS_ROUTE122 = 374 }, emerald.songs.byName
local takeBack = RegionOpening.lendSongs(songIds, numbers)
t.equal(songIds.MUS_ROUTE24, songs.MUS_RG_ROUTE24, "Oak's song")
t.equal(songIds.MUS_NEW_GAME_INTRO, songs.MUS_RG_NEW_GAME_INTRO, "the one before him")
t.equal(songIds.MUS_NEW_GAME_EXIT, songs.MUS_RG_NEW_GAME_EXIT, "and the one between them")
takeBack()
t.check(songIds.MUS_ROUTE24 == nil and songIds.MUS_ROUTE122 == 374, "only while the speech lasts")

-- Elm's: Birch's speech in other words, that ends in New Bark.
local ElmWords, Johto = Kit.module("ElmWords"), Kit.module("Johto")
local TextIR = require("src.core.game3.scripting.text_ir")
for _, name in ipairs({ "Birch_Welcome", "ThisIsAPokemon", "Birch_MainSpeech", "Birch_AndYouAre", "Birch_BoyOrGirl",
  "Birch_WhatsYourName", "Birch_SoItsPlayer", "Birch_YourePlayer", "Birch_AreYouReady" }) do
  local words = ElmWords.of("gText_" .. name, TextIR)
  t.check(words and words[#words].t == "eos", "his words for " .. name)
  local line = 0
  for _, part in ipairs(words) do
    line = part.t == "text" and line + #part.s:gsub("[\128-\191]", "") or part.t == "player" and line + 7 or 0
    t.check(line <= 38, name .. " fits the box")
  end
end
local home = {}
for _, place in ipairs(Johto.places) do home[place.id] = place end
local begins = Johto.begins
local bed = home[begins.healMap].bed
t.check(home[begins.map] and bed.x == begins.healX and bed.y == begins.healY, "who loses wakes up where MOM heals")
local picture, width = Kit.module("ElmPicture"), nil
for _, row in ipairs(picture.rows) do
  width = width or #row
  t.equal(#row, width, "the rows of his picture are as long")
  for letter in row:gmatch("[^.]") do t.check(picture.colors[letter], "a colour for " .. letter) end
end
t.finish()
