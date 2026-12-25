-- Who the FAME CHECKER and the TEACHY TV show, on stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local capabilities = { gate = function() return false end }
local fame = { NON_TRAINER_START = 0xFE00, TRAINER_IDS = { [0] = 0xFE00, 414 } }
local screen = {
  icons = function() return { [0] = { graphicsId = 71 }, { unlocked = false } } end,
  portraitSource = function(person)
    if person == 0 then return "art", "fame_checker/0.rgba" end
    return "trainer", "gba/trainers/front/116.rgba"
  end,
}
local tv, battle = { HOST_GFX = 90 }, {}
local pictures = { back = function(number) return number end, backAnims = function() return "own" end }
local row = { region = Kit.kanto(), numbers = Kit.numbers(), import = {
  table = function() return { [4] = "dude", [5] = "old man" } end,
} }
Kit.module("RegionLessons").install(row, {
  Capabilities = capabilities, FameChecker = fame, FameScreen = screen, TeachyTv = tv, TrainerPic = pictures,
  Battle = battle,
})

t.check(capabilities.gate(nil, "teachy_tv") and capabilities.gate(nil, "fame_checker"), "both are on")
t.check(not capabilities.gate(nil, "help_system"), "and nothing else")
t.check(fame.TRAINER_IDS[1] == 8414 and fame.TRAINER_IDS[0] == 0xFE00, "Brock is Kanto's trainer, Oak is none")
t.equal(screen.icons(0)[0].graphicsId, 10071, "who tells it is a person of Kanto")
t.equal(select(2, screen.portraitSource(1)), "gba/trainers/front/10116.rgba", "Brock's picture is Kanto's")
t.equal(select(2, screen.portraitSource(0)), "fame_checker/0.rgba", "Oak's is the FAME CHECKER's own")
t.equal(tv.HOST_GFX, 10090, "the POKe DUDE too")
t.equal(pictures.back(4), 4, "outside a lesson, Emerald's backs")
battle._st = { pokedude = true }
t.check(pictures.back(4) == 10004 and pictures.backAnims(4) == "dude", "in one, the POKe DUDE's")
t.equal(pictures.back(5), 5, "and only his")
battle._st = { oldManTutorial = true }
t.check(pictures.back(5) == 10005 and pictures.backAnims(5) == "old man", "the old man's in Viridian")

local cache, kanto = Kit.module("RegionCache"), Kit.kanto()
t.equal(cache.pathIn(kanto, "gba/trainers/back_10004.rgba"), "gba/trainers/back_4.rgba", "where his picture is")
t.equal(cache.pathIn(kanto, "gba/trainers/back_4.rgba"), nil, "Emerald's is not the region's")
t.finish()
