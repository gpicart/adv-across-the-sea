-- The game's first screen, while a ROM it needs is not imported yet: one
-- boarding pass for each, filled by dropping the file on the window or by
-- picking it.  When both are on board it calls back and the game starts.
-- main.lua shows it in the launcher's place (exe/patches/start.diff).
local Extraction = require("src.own.Extraction")
local OldSaves = require("src.own.OldSaves")
local RomFile = require("src.own.RomFile")

local Boarding = {}
Boarding.__index = Boarding

-- What goes aboard: the game that is played, and the one Kanto is read from.
local PASSES = {
  { games = { "emerald" }, name = "EMERALD", wants = "EMERALD goes here" },
  { games = { "firered", "leafgreen" }, name = "FIRERED", wants = "FIRERED or LEAFGREEN goes here" },
}
local ASK = { "DROP YOUR ROM FILES HERE", "or press A to pick one" }
local SHIP_SPEED = 0.35     -- of the whole way, a second
local LEAVING = 1.2         -- seconds the full screen stays before the game starts
local PICK_KEYS = { ["return"] = true, kpenter = true, space = true, z = true, x = true }
local YES_KEYS, NO_KEYS = { ["return"] = true, kpenter = true }, { escape = true }
local ROM_FILES = { label = "Game Boy Advance ROM", exts = { "gba", "zip", "7z" }, tempName = "tale_rom_pick" }

local function shown(version)
  return require("src.core.GameVersion").info(version).displayName:gsub("^Pok.mon ", ""):upper()
end

-- The game of a pass that is imported already, or nil.
local function aboard(pass)
  for _, game in ipairs(pass.games) do
    if Extraction.isReady(game) then return game end
  end
end

-- Every start a person makes goes through this screen, if only for the
-- moment the ship takes to leave: it is where the engine's credit is shown.
-- A scripted run (a driver, the autopilot) only stops here for a missing
-- ROM or for the question about the saves.
function Boarding.needed()
  if not (os.getenv("POKEPORT_DRIVER") or os.getenv("POKEPORT_AUTOPILOT")) then return true end
  for _, pass in ipairs(PASSES) do
    if not aboard(pass) then return true end
  end
  return OldSaves.offer() ~= nil
end

local function newPass(row)
  local game = aboard(row)
  return { games = row.games, wants = row.wants, name = game and shown(game) or row.name,
    state = game and "ready" or "missing", fraction = 0 }
end

-- `files` are paths given when the program was started, as Windows does
-- with files dropped on its icon; what is no ROM's name among them is left.
function Boarding.new(onDone, files)
  local self = setmetatable({ onDone = onDone, passes = {}, waiting = {}, frame = 0, ship = 0 }, Boarding)
  for i, row in ipairs(PASSES) do self.passes[i] = newPass(row) end
  self.ship = self:crossing()  -- what was read another day is already sailed
  self:say(ASK[1], ASK[2])
  if self:allAboard() then
    self:embark()
  else
    self:readAll(files or {})
  end
  return self
end

-- The ROMs named when the program was started: dropped on it, or handed
-- over by a launcher that keeps them (exe/windows/recomplauncher.json).
function Boarding:readAll(paths)
  for _, path in ipairs(paths) do
    if require("src.core.FilePicker").matches(path, ROM_FILES) then self:read(path) end
  end
end

function Boarding:read(path)
  local data, why = RomFile.read(path)
  if not data then return self:refuse("THAT FILE IS NO USE", tostring(why)) end
  table.insert(self.waiting, { data = data, name = path })
end

function Boarding:say(headline, detail, tone)
  self.headline, self.detail, self.tone = headline, detail, tone or "plain"
end

function Boarding:passFor(version)
  for _, pass in ipairs(self.passes) do
    for _, game in ipairs(pass.games) do
      if game == version then return pass end
    end
  end
end

-- A file that is no use: said on the plate, and on its pass when it has one.
function Boarding:refuse(headline, detail, pass)
  if pass and pass.state ~= "ready" then pass.state = "wrong" end
  self:say(headline, detail, "bad")
end

function Boarding:begin(rom, pass)
  local job, why = Extraction.start(rom)
  if not job then return self:refuse("THAT DID NOT WORK", tostring(why), pass) end
  self.job, self.jobPass = job, pass
  pass.state, pass.fraction, pass.name = "working", 0, shown(rom.version)
  self:say("LOADING " .. pass.name, job.stage)
end

function Boarding:take(data, name)
  local rom, why = RomFile.identify(data, name)
  if not rom then return self:refuse("THAT FILE IS NO USE", why) end
  local pass = self:passFor(rom.version)
  if not pass then
    return self:refuse("THAT ROM IS " .. shown(rom.version), "EMERALD and FIRERED are the ones")
  end
  if pass.state == "ready" then return self:say(pass.name .. " IS ON BOARD ALREADY", ASK[2]) end
  self:begin(rom, pass)
end

function Boarding:filedropped(file)
  if not file:open("r") then return self:refuse("THAT FILE IS NO USE", "It could not be opened.") end
  local data = file:read()
  file:close()
  table.insert(self.waiting, { data = data, name = file:getFilename() })
end

function Boarding:pick()
  if self.job or self.leaving or self.offer then return end
  local FilePicker = require("src.core.FilePicker")
  if not FilePicker.available() then return end
  local path = FilePicker.open("Choose your ROM", ROM_FILES)
  if not path then return end
  self:read(path)
  -- Windows hands over a copy in its temporary folder: it is not left there.
  if love.system.getOS() == "Windows" then require("src.core.SaveData").removeNative(path) end
end

-- Both games are on board: the old saves are offered once, if there are
-- any, and then the ship leaves.
function Boarding:embark()
  self.offer = OldSaves.offer()
  if not self.offer then
    self.leaving = LEAVING
    return self:say("ALL ABOARD", "")
  end
  self:say("YOUR OLD SAVES WERE FOUND", "ENTER or A: bring them   ESC or B: no")
end

-- The player's answer about the saves found in gen1recomp's folder.
function Boarding:answer(yes)
  local place = self.offer
  self.offer = nil
  OldSaves.answered()
  self.leaving = LEAVING
  if not yes then return self:say("ALL ABOARD", "") end
  local copied, why = OldSaves.bring(place)
  if not copied then return self:say("THE SAVES STAYED BEHIND", tostring(why), "bad") end
  self:say("ALL ABOARD", "with your " .. place.label .. " saves")
end

function Boarding:keypressed(key)
  if self.offer then
    if YES_KEYS[key] or NO_KEYS[key] then self:answer(YES_KEYS[key] == true) end
  elseif PICK_KEYS[key] then
    self:pick()
  end
end

function Boarding:gamepadpressed(_, button)
  if self.offer then
    if button == "a" or button == "b" then self:answer(button == "a") end
  elseif button == "a" or button == "start" then
    self:pick()
  end
end

function Boarding:mousepressed()
  self:pick()
end

function Boarding:allAboard()
  for _, pass in ipairs(self.passes) do
    if pass.state ~= "ready" then return false end
  end
  return true
end

function Boarding:finished(state, why)
  local pass = self.jobPass
  self.job, self.jobPass = nil, nil
  if state == "failed" then return self:refuse("THAT DID NOT WORK", tostring(why), pass) end
  pass.state = "ready"
  if self:allAboard() then return self:embark() end
  self:say(ASK[1], ASK[2])
end

function Boarding:work()
  if self.job then
    local state, why = Extraction.poll(self.job)
    if state ~= "working" then return self:finished(state, why) end
    self.jobPass.fraction, self.detail = self.job.fraction, self.job.stage
  elseif #self.waiting > 0 and not self.leaving and not self.offer then
    local file = table.remove(self.waiting, 1)
    self:take(file.data, file.name)
  end
end

-- How far across the ship should be: a pass on board is half the way.
function Boarding:crossing()
  local done = 0
  for _, pass in ipairs(self.passes) do
    done = done + (pass.state == "ready" and 1 or pass.state == "working" and pass.fraction or 0)
  end
  return done / #self.passes
end

function Boarding:update(dt)
  dt = dt or 1 / 60
  self.frame = self.frame + 1
  self:work()
  local target = self:crossing()
  self.ship = math.min(target, self.ship + SHIP_SPEED * dt)
  if not self.leaving then return end
  self.leaving = self.leaving - dt
  if self.leaving <= 0 and self.ship >= 1 then self.onDone() end
end

function Boarding:draw()
  self.view = self.view or require("src.own.BoardingView").new()
  self.view:draw(self)
end

-- What main.lua passes on to whatever is on screen and this has no use for.
for _, name in ipairs({ "textinput", "focus", "mousemoved", "mousereleased", "touchmoved",
    "touchpressed", "touchreleased", "gamepadaxis", "gamepadreleased", "joystickaxis",
    "joystickhat", "joystickpressed", "joystickreleased" }) do
  Boarding[name] = function() end
end

return Boarding
