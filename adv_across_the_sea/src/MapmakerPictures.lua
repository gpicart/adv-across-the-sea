-- The mapmaker's pictures (MapmakerArt.lua), under a number of their own.
local folder = (...):gsub("[^.]+$", "")
local MapmakerArt = require(folder .. "MapmakerArt")
local PersonSheets = require(folder .. "PersonSheets")

local MapmakerPictures = {}

MapmakerPictures.NUMBER = 19900 -- past the player's painted sheets (CharacterWalk.lua)
local PERSON = { number = MapmakerPictures.NUMBER, width = 16, front = MapmakerArt.FRONT, views = MapmakerArt.VIEWS,
  colors = MapmakerArt.COLORS }

function MapmakerPictures.front() return PersonSheets.front(PERSON) end

function MapmakerPictures.walk() return PersonSheets.walk(PERSON) end

function MapmakerPictures.install(cache, owExtract) PersonSheets.install(cache, owExtract, { PERSON }) end

return MapmakerPictures
