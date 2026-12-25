-- The region's two items that teach: the FAME CHECKER and the TEACHY TV.
-- Emerald keeps them off.  The engine has them whole, with the numbers of
-- their own game for the people they show: they are moved to the region's.
-- The TEACHY TV has two more lessons for who owns a TM CASE; Emerald's bag has
-- a pocket instead, and they are not shown.
local RegionLessons = {}

local LESSONS = { fame_checker = true, teachy_tv = true } -- the engine's names
local POKE_DUDE, OLD_MAN = 4, 5

local function allow(capabilities)
  local own = capabilities.gate
  function capabilities.gate(session, feature)
    return LESSONS[feature] or own(session, feature)
  end
end

-- Some of the famous are trainers, and the rest have names of their own.
local function moveNames(numbers, fame)
  for person, id in pairs(fame.TRAINER_IDS) do
    if id < fame.NON_TRAINER_START then fame.TRAINER_IDS[person] = numbers:trainer(id) end
  end
end

local function movePictures(region, screen)
  local icons, portrait = screen.icons, screen.portraitSource
  function screen.icons(person)
    local out = icons(person)
    for _, icon in pairs(out) do
      if icon.graphicsId then icon.graphicsId = icon.graphicsId + region.sprites end
    end
    return out
  end
  function screen.portraitSource(person)
    local source, path = portrait(person)
    if source == "trainer" then
      path = path:gsub("(%d+)(%.rgba)$", function(id, extension) return id + region.sprites .. extension end)
    end
    return source, path
  end
end

-- The POKe DUDE and the old man of Viridian from behind: Emerald has others
-- by those numbers.
local function moveBacks(region, trainerPic, battle, anims)
  local back, backAnims = trainerPic.back, trainerPic.backAnims
  local function isTeacher(number)
    local state = battle._st
    if not state then return false end
    return state.pokedude and number == POKE_DUDE or state.oldManTutorial and number == OLD_MAN
  end
  function trainerPic.back(number)
    return back(isTeacher(number) and number + region.sprites or number)
  end
  function trainerPic.backAnims(number)
    return isTeacher(number) and anims[number] or backAnims(number)
  end
end

function RegionLessons.install(row, engine)
  local region, numbers = row.region, row.numbers
  allow(engine.Capabilities)
  moveBacks(region, engine.TrainerPic, engine.Battle, row.import:table("trainers/back_anims.lua"))
  moveNames(numbers, engine.FameChecker)
  movePictures(region, engine.FameScreen)
  engine.TeachyTv.HOST_GFX = engine.TeachyTv.HOST_GFX + region.sprites
end

return RegionLessons
