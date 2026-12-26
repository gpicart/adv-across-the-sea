-- Who the player can be: the choice and where it is kept, the numbers of
-- their sheets, the painted ones, and the professors' speeches.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Regions, Characters = Kit.module("Regions"), Kit.module("Characters")
local CharacterSheets, SheetPainter = Kit.module("CharacterSheets"), Kit.module("SheetPainter")
local CharacterWalk, CharacterPictures = Kit.module("CharacterWalk"), Kit.module("CharacterPictures")
local CharacterOpening = Kit.module("CharacterOpening")
local HeroClothes, Johto = Kit.module("HeroClothes"), Kit.module("Johto")
local firered, emerald = Kit.constants()

local kept = {}
local save = { get = function(_, key) return kept[key] end }
local characters = Characters.new({ Regions[1], Johto }, save)
local function play(id) kept.character = id end

-- The choice.
t.equal(characters:current(), nil, "a save from before the choice has nobody")
t.equal(characters:firstOf(Regions[1]), 1, "Kanto's first is Red")
t.equal(characters:firstOf(Johto), 3, "Johto's is Ethan")
t.equal(characters:firstOf(nil), 5, "Hoenn's is Brendan")
characters:choose(characters.list[2])
t.equal(characters:current().id, "leaf", "known before there is a save")
local session = {}
characters:keep("mod", session)
t.equal(session.modData.mod.character, "leaf", "kept in the new game's save")
t.equal(characters:current(), nil, "and only there")
characters:keep("mod", { modData = setmetatable({}, { __newindex = error }) })
characters:choose(characters.list[2])
characters:forget()
t.equal(characters:current(), nil, "forgotten when the speech is left")
t.equal(Characters.hostOf(characters.byId.leaf.character).id, "may", "Leaf stands where May does")

-- The names of the table are in both games.
for _, character in ipairs(Regions[1].characters) do
  t.check(emerald.trainer_classes.byName[character.front], "picture of " .. character.id)
  t.check(emerald.event_objects.byName[character.stands], character.id .. " standing")
end

-- The sheets.
local engine = {
  Constants = { of = function() return emerald end }, GameVersion = { get = function() end },
}
local walk = CharacterWalk.new(characters, { kanto = { numbers = { from = firered } } }, engine)
local STATES = { "NORMAL", "MACH_BIKE", "ACRO_BIKE", "SURFING", "UNDERWATER", "FIELD_MOVE", "FISHING", "WATERING",
  "VS_SEEKER", "VS_SEEKER_BIKE" }
local seen = {}
for i = 1, 4 do
  for _, state in ipairs(STATES) do
    local number = walk:sheetFor(characters.list[i], state)
    t.check(number and number >= 10000 and not seen[number], characters.list[i].id .. " " .. state)
    seen[number] = true
  end
end
t.equal(walk:sheetFor(characters.byId.may.character, "SURFING"), nil, "May surfs as Emerald draws her")
t.equal(walk:standing(characters.byId.may.character), 89, "and stands so")
local entry, name = walk:painted(walk:sheetFor(characters.byId.may.character, "VS_SEEKER"))
t.check(entry.character.id == "may" and name == "seeking", "but the Vs. Seeker is painted for her")
t.equal(walk:painted(19000), nil, "no such painted sheet")
local shared = { read = function() return "another's" end, exists = function() return true end,
  assetWorkerSpec = function() return "worker" end }
walk:wrapCache(shared)
t.equal(shared:read("gba/ow/30001.rgba"), "another's", "numbers past the painted ones are not the player's")
t.check(shared:exists("gba/ow/20001.meta") and shared:assetWorkerSpec("", "sprite", 20001) == "worker",
  "nor asked for as theirs")

-- Painting: every recipe with sheets of one colour, 32 wide.
local function plain(width, frames)
  return { width = width, height = 32, frameCount = frames, pixels = ("\200\100\50\255"):rep(width * 32 * frames) }
end
local function sheetOf(sheet)
  return plain((sheet == "own.walk") and 16 or 32, 40)
end
for recipe, row in pairs(CharacterSheets.RECIPES) do
  local sheet = CharacterSheets.paint(recipe, sheetOf)
  t.equal(#sheet.pixels, (row.width or 16) * 32 * #row.frames * 4, recipe .. " has all its pixels")
end
local moved = SheetPainter.paint({ { { from = "a", frame = 0, area = { 0, 0, 1, 1 }, move = { 1, 0 } } } }, 2, 1,
  function() return { width = 2, height = 1, pixels = "\1\2\3\255\4\5\6\255" } end)
t.equal(moved, "\0\0\0\0\1\2\3\255", "a piece is moved")

-- Those we draw, over sheets of one colour that is somebody's red shirt.
local SHEETS = { NORMAL = { 16, 20 }, BIKE = { 32, 9 }, SURF = { 16, 12 }, FIELD_MOVE = { 16, 9 }, FISH = { 32, 12 },
  VS_SEEKER = { 16, 9 }, VS_SEEKER_BIKE = { 32, 6 } }
for what, size in pairs(SHEETS) do
  for _, id in ipairs({ "ethan", "lyra" }) do
    local art = characters.byId[id].character.drawn.art
    local sheet = HeroClothes.dress(art, what, plain(size[1], size[2]), plain(size[1], size[2]))
    t.equal(#sheet.pixels, 32 * 32 * 4 * size[2], id .. " has every frame of " .. what)
    t.equal(sheet.frameCount, size[2], "and says how many")
  end
end
local own, reflected = HeroClothes.palettes(characters.byId.ethan.character.drawn.art)
t.check(own[0] == 0 and own[15] and reflected[1] > own[1], "their reflection is lighter")
for _, id in ipairs({ "ethan", "lyra" }) do
  local count = 0
  for _ in pairs(characters.byId[id].character.drawn.art.colors) do count = count + 1 end
  t.check(count <= 15, id .. " has the colours of a sheet")
end

-- Their backs, with the hand of the player's own game.
local drawn = Kit.module("OwnPictures").new(Johto.drawn, Johto.sprites)
drawn:lend(nil, function(number)
  t.check(number == 2 or number == 3, "the back of Red or Leaf")
  return ("\248\200\160\255"):rep(64 * 64 * 5)
end)
for _, number in ipairs({ 3, 4 }) do
  t.equal(#drawn:read("gba/trainers/back_" .. number .. ".rgba"), 64 * 64 * 5 * 4, "five frames of a back")
  t.equal(#drawn:read("gba/trainers/front/" .. number .. ".rgba"), 64 * 64 * 4, "and the picture")
end
t.check(not drawn:exists("gba/trainers/back_1.rgba"), "Elm has no back")

-- The states and their numbers.
local owSprites = {
  avatarState = function(player) return player.state end,
  avatarGraphicsId = function(state) return state end,
  getDraw = function(number) return number end,
}
walk:wrapStates(owSprites)
t.equal(owSprites.avatarState({ state = "FIELD_MOVE", fieldMoveKind = "vs_seeker" }), "VS_SEEKER", "the Vs. Seeker")
t.equal(owSprites.avatarState({ state = "FIELD_MOVE" }), "FIELD_MOVE", "a field move")
play(nil)
t.equal(owSprites.avatarGraphicsId("VS_SEEKER"), "FIELD_MOVE", "without a choice, as Emerald")
play("red")
t.equal(owSprites.avatarGraphicsId("SURFING"), walk:sheetFor(characters.list[1], "SURFING"), "Red surfs")
t.equal(owSprites.avatarGraphicsId("NORMAL", false, nil, "rival"), "NORMAL", "the rival is the engine's")
t.equal(owSprites.getDraw(193), walk:sheetFor(characters.list[1], "NORMAL"), "Red decorates his base")
play("brendan")
t.equal(owSprites.getDraw(193), 193, "Brendan has a drawing for that")

-- The pictures.
local pictures = CharacterPictures.new(characters, {}, engine)
local function same(number) return number end
local trainerPic = { front = same, back = same, backAnims = same, backIdleFrame = same }
pictures:wrapTrainers(trainerPic)
play("leaf")
t.equal(trainerPic.front(72), 90, "Leaf's picture in May's place")
t.equal(trainerPic.front(71), 71, "and Brendan, the rival, is himself")
t.equal(trainerPic.back(1), 3, "Leaf's back")
t.equal(trainerPic.back(4), 4, "another's back")
local manifest = { pics = { male = 71, female = 72 }, x = 5 }
local card = pictures:card(manifest)
t.check(card.pics.female == 90 and card.pics.male == 71 and card.x == 5, "Leaf's card")
t.check(manifest.pics.female == 72 and pictures:card(manifest) == card, "made once, and Emerald's is as it was")
local kit = { image = same, rgbaImage = same, manifest = same }
pictures = CharacterPictures.new(characters, {},
  { Constants = engine.Constants, GameVersion = engine.GameVersion, Kit = kit })
pictures:wrapKit(kit)
t.check(kit.rgbaImage("x/trainers/front/72.rgba"):find("/90.rgba", 1, true), "what Emerald asks for is Leaf's")
t.check(pictures:picture(characters.byId.may.character):find("/72.rgba", 1, true),
  "but in NEW GAME May is herself, whoever the last game was played with")
play("lyra")
t.equal(trainerPic.front(72), 30004, "Lyra's picture")
t.equal(trainerPic.back(1), 30004, "and her back")
t.equal(trainerPic.backAnims(1), 3, "that moves like Leaf's")
play("may")
t.equal(trainerPic.back(1), 1, "May's back")
t.equal(pictures:card(manifest), manifest, "May's card")

-- The speeches.  Oak shows everybody, and the rival, at the same size.
local tallPicture = CharacterOpening.tallPicture
CharacterOpening.tallPicture = function(pixels) return pixels end
local shows = CharacterOpening.pictures(characters.byId.red.character, "red", "blue")
t.check(shows.boySprite == "red" and shows.rivalSprite == "blue" and not shows.girlSprite, "Red as in his battles")
shows = CharacterOpening.pictures(characters.byId.lyra.character, "lyra", "blue")
t.check(shows.girlSprite == "lyra" and not shows.boySprite, "and Lyra in the place of the girl")
CharacterOpening.tallPicture = tallPicture
t.check(firered.trainer_classes.byName[Regions[1].opening.rival], "FireRed has the rival's picture")
local tasks = { StartPlayerFadeIn = function(_, main) main.func, main.player = "WaitForPlayerFadeIn", "brendan" end,
  BoyOrGirl = function(_, main) main.func = "asks" end }
local someone = characters.byId.leaf.character
CharacterOpening.wrapBirch(tasks, function() return someone end)
local speech = { sprites = { brendan = { x = 180, y = 60, blend = true }, may = { invisible = true } } }
local main = {}
tasks.StartPlayerFadeIn(speech, main)
t.check(speech.sprites.brendan.invisible and not speech.sprites.may.invisible, "Birch shows her")
t.equal(speech.sprites.may.x, 180, "in the same place")
tasks.BoyOrGirl(speech, main)
t.check(speech.gender == 1 and main.func == "WhatsYourName", "and does not ask")
someone = nil
tasks.BoyOrGirl(speech, main)
t.equal(main.func, "asks", "without a choice he does")
t.finish()
