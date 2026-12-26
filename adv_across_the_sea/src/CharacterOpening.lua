-- The professors already know who the player is when they speak: they show the
-- character that was chosen and go on to the name, without asking whether they
-- are a boy or a girl.
local CharacterOpening = {}

local WIDTH, TALL, HEIGHT = 64, 96, 64 -- Oak's pictures of the player are taller
local BYTES = 4

-- Emerald's: `tasks` are the steps of Birch's speech, run by their name.
function CharacterOpening.wrapBirch(tasks, chosen)
  local fadeIn, ask = tasks.StartPlayerFadeIn, tasks.BoyOrGirl
  function tasks.StartPlayerFadeIn(speech, main, input)
    fadeIn(speech, main, input)
    local character = chosen()
    if not character or main.func ~= "WaitForPlayerFadeIn" then return end
    local shown = speech.sprites[main.player]
    main.gender = character.gender
    main.player = character.gender == 0 and "brendan" or "may"
    local own = speech.sprites[main.player]
    if own == shown then return end
    shown.invisible, shown.blend = true, false
    own.x, own.y, own.invisible, own.blend = shown.x, shown.y, false, true
  end
  function tasks.BoyOrGirl(speech, main, input)
    local character = chosen()
    if not character then return ask(speech, main, input) end
    speech.gender = character.gender
    main.func = "WhatsYourName"
  end
end

-- FireRed's: `scene` is the class of Oak's speech.
function CharacterOpening.wrapOak(scene, chosen)
  local ask = scene.Task_OakSpeech_AskPlayerGender
  function scene.Task_OakSpeech_AskPlayerGender(speech, task)
    local character = chosen()
    if not character then return ask(speech, task) end
    if task.data.picFadeState == 0 then return end
    task.data.picPosX = -60
    speech.gender = character.gender
    speech:clearTrainerPic()
    speech:_answered("gender", character.gender, "gender")
    task.func = scene.Task_OakSpeech_LoadPlayerPic
  end
end

-- What the professor of the region `host` shows for someone from another
-- game, by the name of the picture it replaces.
function CharacterOpening.pictures(character, region, host, readFront)
  if not character or region == host then return {} end
  local name = character.gender == 0 and "boySprite" or "girlSprite"
  return { [name] = CharacterOpening.tallPicture(readFront(character)) }
end

-- A picture of 64 x 64 as tall as Oak's, with the feet where theirs are.
function CharacterOpening.tallPicture(pixels)
  local above = ("\0"):rep(WIDTH * (TALL - HEIGHT) * BYTES)
  local image = love.graphics.newImage(love.image.newImageData(WIDTH, TALL, "rgba8", above .. pixels))
  image:setFilter("nearest", "nearest")
  return image
end

return CharacterOpening
