-- A region's own opening, played by the engine's code for its game with the
-- pictures of its import: Professor Oak's speech, up to the player's room.
local RegionOpening = {}

-- The pictures by the name the engine's scene gives them.
local PICTURES = {
  oakSprite = "oak", boySprite = "boy", girlSprite = "girl", rivalSprite = "rival", platform = "platform",
  oakSpeechBg = "oak_speech_bg", pikachuBg = "pikachu_intro_bg", pikachuBody = "pikachu_body",
  pikachuEars = "pikachu_ears", pikachuEyes = "pikachu_eyes", nidoranFront = "nidoran_f", ballPoke = "ball_poke",
}
-- The songs the scene asks for by the name they have in the region's game:
-- Emerald has them under others.
local SONGS = { "MUS_NEW_GAME_INTRO", "MUS_NEW_GAME_EXIT", "MUS_ROUTE24" }
local INTRO, NAMING = "data/generated/gba/intro/", "data/generated/gba/naming/"

-- The buttons' guide comes first in FireRed.  It tells of a help screen that
-- Emerald has not got, so the scene starts right after it.
local function skipGuide(scene, engine)
  local task = scene.tasks[1]
  local start = engine.NewGameScene.Task_PikachuIntro_LoadPage1
  task.data.timer = 0
  task.func = function(self, t)
    self.bgVisible[0], self.bgVisible[1] = true, true
    self.pal:blend(engine.PalFade.ALL, 16, engine.PalFade.BLACK)
    t.func = start
  end
end

-- Emerald's naming screen gets the picture of the region's rival.
function RegionOpening.showRival(engine, row)
  engine.NamingChrome.ready()
  engine.NamingChrome._images.rival = row.import:picture(NAMING .. "rival.png")
end

-- Lends the scene its songs while it lasts; what it returns takes them back.
function RegionOpening.lendSongs(songIds, numbers)
  for _, name in ipairs(SONGS) do songIds[name] = numbers:song(numbers.from.songs.byName[name]) end
  return function()
    for _, name in ipairs(SONGS) do songIds[name] = nil end
  end
end

-- `own`: pictures that take the place of the scene's.  `row.scene` is there
-- while it lasts: it knows the rival's name before anyone else.
function RegionOpening.new(engine, row, textSpeed, own)
  local function picture(path) return row.import:picture(path) end
  local assets = {}
  for name, file in pairs(PICTURES) do assets[name] = picture(INTRO .. file .. ".png") end
  for name, image in pairs(own) do assets[name] = image end
  RegionOpening.showRival(engine, row)
  local scene = engine.NewGameScene.new(assets, { textSpeed = textSpeed })
  skipGuide(scene, engine)
  row.scene = scene
  local takeBack = RegionOpening.lendSongs(engine.SongIds, row.numbers)
  local destroy = scene.destroy
  function scene:destroy()
    row.scene = nil
    takeBack()
    destroy(self)
  end
  return scene
end

-- Emerald's naming screen knows no rival: he gets the player's.
function RegionOpening.wrapNaming(naming)
  local own = naming.templateFromManifest
  function naming.templateFromManifest(manifest, name)
    return own(manifest, name == "RIVAL" and "PLAYER" or name)
  end
end

return RegionOpening
