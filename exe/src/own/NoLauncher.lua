-- gen1recomp's launcher is not in this package (its licence keeps it out of
-- forks: exe/launcher-files.txt), but the engine still asks for its modules
-- by name.  Each of them is answered here by a table whose every function
-- does nothing and returns nothing.  main.lua requires this file first.
local NoLauncher = {}

NoLauncher.MODULES = {
  "src.import.LauncherView",
  "src.import.LauncherSettings",
  "src.import.OnlinePanel",
  "src.import.CartLabelArt",
  "src.import.CartShape",
  "src.mods.LauncherMods",
}

local function nothing() end

-- One table for all: none of them keeps anything.
local absent = setmetatable({}, {
  __index = function() return nothing end,
  __newindex = function() end,
})

function NoLauncher.install(preload)
  for _, name in ipairs(NoLauncher.MODULES) do
    preload[name] = function() return absent end
  end
end

NoLauncher.install(package.preload)
return NoLauncher
