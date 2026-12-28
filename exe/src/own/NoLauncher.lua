-- gen1recomp's launcher is not in this package (its licence keeps it out of
-- forks: exe/launcher-files.txt), but the engine still asks for its modules
-- by name.  Each of them is answered here by a table whose every function
-- does nothing and returns nothing; and where it asks for the launcher's
-- importer it gets ours.  main.lua requires this file first.
local NoLauncher = {}

NoLauncher.MODULES = {
  "src.import.LauncherView",
  "src.import.LauncherSettings",
  "src.import.OnlinePanel",
  "src.import.CartLabelArt",
  "src.import.CartShape",
  "src.mods.LauncherMods",
  -- Not the launcher's by the licence, but they only show its films.
  "src.import.LauncherSplash",
  "src.import.LauncherThemeVideo",
}

-- The launcher's name for a part, and the file of ours that does its work.
NoLauncher.OURS = {
  ["src.import.RomImporter"] = "src.own.Importer",
}

local function nothing() end

-- One table for all: none of them keeps anything.
local absent = setmetatable({}, {
  __index = function() return nothing end,
  __newindex = function() end,
})

-- The engine's menus take their icons from two sheets in the launcher's
-- folder; ours are the same icons drawn again (tools/exe_icons/draw.py).
local function ownIcons(name)
  local Icons = assert(love.filesystem.load("src/ui/kit/Icons.lua"))(name)
  for _, atlas in ipairs(Icons.ATLASES) do
    atlas.path = atlas.path:gsub("^assets/launcher/", "assets/own/")
  end
  return Icons
end

-- Where the engine would go back to its launcher (EXIT on the title's menu,
-- leaving an online room), the program ends: there is nothing to go back to.
function NoLauncher.leave()
  love.event.quit()
end

function NoLauncher.install(preload)
  preload["src.ui.kit.Icons"] = ownIcons
  for _, name in ipairs(NoLauncher.MODULES) do
    preload[name] = function() return absent end
  end
  for name, ours in pairs(NoLauncher.OURS) do
    preload[name] = function() return require(ours) end
  end
end

NoLauncher.install(package.preload)
return NoLauncher
