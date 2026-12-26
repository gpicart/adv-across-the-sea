-- Saving, inside the POKéPAD.  The engine's own menu goes on underneath: it
-- asks, writes and says how it went; only its drawing is ours.  The Battle
-- Frontier and the Union Room save through it too.
local folder = (...):gsub("[^.]+$", "")
local PadSaveScreen = require(folder .. "PadSaveScreen")

local PadSave = {}
PadSave.__index = PadSave

local FRONT = "data/generated/gba/trainers/front/%d.rgba"
local TEXTS = {
  confirm = "gText_ConfirmSave", overwrite = "gText_AlreadySavedFile", saving_msg = "gText_SavingDontTurnOff",
  saving = "gText_SavingDontTurnOff", saved = "gText_PlayerSavedGame",
}
local FAILED = "The game could not be saved."
local RESTING = "Save your climb and stop for now?" -- the game's own words take three lines
local ASKS = { confirm = true, overwrite = true }

function PadSave.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, screen = PadSaveScreen.new(frame) }, PadSave)
end

-- Johto's maps are not on Emerald's list of places: "JO_NEW_BARK_TOWN".
function PadSave.placeOf(name, map)
  if name ~= "" then return name end
  return (tostring(map or ""):gsub("^%u%u_", ""):gsub("_", " "))
end

function PadSave:picture(session)
  local kit = self.engine.Kit
  local pics = kit.manifest("rse/trainer_card").pics
  local isGirl = (session.gender or session.playerGender) == 1
  return kit.rgbaImage(FRONT:format(isGirl and pics.female or pics.male), 64, 64)
end

function PadSave:gather(menu)
  local session = menu._session or {}
  local time = session.playtime or session.playTime or session
  local rows = { { "BADGES", tostring(menu.countBadges(session)) } }
  if menu.hasDex(session) then rows[2] = { "POKéDEX", tostring(menu.countDex(session)) } end
  rows[#rows + 1] = { "TIME", ("%d:%02d"):format(tonumber(time.hours) or 0, tonumber(time.minutes) or 0) }
  return {
    name = tostring(session.name or session.playerName or ""), rows = rows, picture = self:picture(session),
    place = PadSave.placeOf(self.engine.Strings(menu.locationName(session)), session.map),
  }
end

-- What the engine would say now, but for the Battle Pyramid's question.
function PadSave:words(menu)
  local engine, phase = self.engine, menu._phase
  local pyramid = phase == "confirm" and engine.Rse.system("pyramid")
  if pyramid and pyramid.inPyramid(menu._session) then
    return RESTING
  end
  if TEXTS[phase] then return engine.RomText.plain(TEXTS[phase], { playerName = self.facts.name }) end
  return engine.Strings(FAILED)
end

function PadSave:text(menu) return self.engine.Font.wrap(self:words(menu), PadSaveScreen.WIDTH) end

function PadSave:draw(menu)
  if not menu.open then return end
  local plain, asks = self.engine.RomText.plain, ASKS[menu._phase]
  self.screen:draw({
    facts = self.facts, text = self:text(menu), saved = menu._phase == "saved" and self.since or nil,
    answers = asks and { plain("gText_Yes"), plain("gText_No") } or nil, cursor = menu.cursor,
  })
end

function PadSave:take(menu, update)
  self.facts, self.since = self:gather(menu), 0
  if not self.engine.StartList.open then self.frame:open() end
  function menu.draw() self:draw(menu) end
  function menu.update(dt)
    self.frame:tick(dt or 1 / 60)
    if menu._phase == "saved" then self.since = self.since + (dt or 1 / 60) end
    return update(dt)
  end
end

-- As src/Pokepad.lua does with START's.
function PadSave:install()
  local menu = self.engine.SaveMenu
  local show, plain = menu.show, nil
  function menu.show(...)
    if plain then menu.draw, menu.update, plain = plain.draw, plain.update, nil end
    show(...)
    if not self.isOn() then return end
    plain = { draw = menu.draw, update = menu.update }
    self:take(menu, menu.update)
  end
end

return PadSave
