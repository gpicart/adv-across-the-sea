-- What the drivers of Johto's story share (violet.lua and those after it):
-- any_kit.lua, for a driver that is all Johto's.
local JohtoKit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "any_kit.lua")
JohtoKit.Kit.onlyJohto()
return JohtoKit
