-- The window's own name and icon, in place of the engine's.
local Window = {}

local ICON = "assets/own/icon.png"

function Window.dress()
  if not (love.window and love.window.setTitle) then return end
  love.window.setTitle(require("src.own.Variant").title)
  if love.image and love.filesystem.getInfo(ICON) then
    pcall(love.window.setIcon, love.image.newImageData(ICON))
  end
end

return Window
