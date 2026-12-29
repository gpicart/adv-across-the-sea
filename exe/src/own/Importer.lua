-- What the engine starts when a game's ROM has not been imported, in the
-- place of gen1recomp's launcher: it takes a ROM (a path, or a file dropped
-- on the window), fills that game's private cache and says which game it was.
-- own/NoLauncher.lua gives it to the engine under the launcher's name.
local Importer = {}
Importer.__index = Importer

local Extraction = require("src.own.Extraction")
local RomFile = require("src.own.RomFile")

-- What main.lua passes on to whatever is on screen and this has no use for.
local UNUSED = {
  "keypressed", "textinput", "focus", "mousemoved", "mousepressed", "mousereleased",
  "touchmoved", "touchpressed", "touchreleased", "gamepadaxis", "gamepadpressed",
  "gamepadreleased", "joystickaxis", "joystickhat", "joystickpressed", "joystickreleased",
  "savesChanged", "resumeAfterOverlay", "prepareOverlayHandoff", "ignoreReturningPointer",
  "autoUpdateAll", "startLaunchRom",
}
for _, name in ipairs(UNUSED) do Importer[name] = function() end end

Importer.isReady = Extraction.isReady

local PLAYED = "emerald"

-- onComplete(version) is called once a game is imported.  With
-- opts.launcher the engine wanted its launcher: the game starts instead.
function Importer.new(onComplete, opts)
  return setmetatable({ onComplete = onComplete, launcher = opts and opts.launcher,
    status = "Drop a ROM on this window." }, Importer)
end

-- A build step (POKEPORT_IMPORT_ONLY) must end, and say that it failed.
function Importer:fail(why)
  self.job = nil
  self.error = why
  print("import failed: " .. tostring(why))
  if os.getenv("POKEPORT_IMPORT_ONLY") == "1" then love.event.quit(1) end
end

function Importer:startData(data, name)
  if self.job then return end
  self.error = nil
  local rom, why = RomFile.identify(data, name)
  if not rom then return self:fail(why) end
  local job, notStarted = Extraction.start(rom)
  if not job then return self:fail(notStarted) end
  self.job = job
end

function Importer:startPath(path)
  local data, why = RomFile.read(path)
  if not data then return self:fail(why) end
  self:startData(data, path)
end

function Importer:filedropped(file)
  if not file:open("r") then return self:fail("The file could not be opened.") end
  local data = file:read()
  file:close()
  self:startData(data, file:getFilename())
end

function Importer:update()
  local job = self.job
  if not job and self.launcher and Extraction.isReady(PLAYED) then return self.onComplete(PLAYED) end
  if not job then return end
  local state, why = Extraction.poll(job)
  if state == "working" then return end
  if state == "failed" then return self:fail(why) end
  self.job = nil
  self.onComplete(job.version)
end

-- Plain words for now: the screens are the next pull requests'.
function Importer:draw()
  local job = self.job
  local line = self.error or (job and ("%s  %d%%"):format(job.stage, job.fraction * 100)) or self.status
  love.graphics.clear(0, 0, 0)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf(line, 0, love.graphics.getHeight() / 2, love.graphics.getWidth(), "center")
end

return Importer
