-- A station of the MAGNET TRAIN, the same in both cities (drawn by
-- src/StationHall.lua and src/StationThings.lua): the hall, the officer between
-- the gates of the platform, and the scene of who arrives.
-- The ride is in src/TrainRide.lua.
local TrainStation = {}

-- By the door of the train, where the player comes out of it.
TrainStation.PLATFORM = { x = 7, y = 5, facing = "down" }

local INSIDE = 8 -- MAP_TYPE_INDOOR
local WAITING, ARRIVED = 0, 1 -- of the variable TRAIN

local function board(way)
  return {
    { "say", "Thank you! Please go up to the\nplatform. The doors are about to\\lclose." },
    { "sound", "SE_DING_DONG" },
    { "walk", "officer", "up", "left", "look right" },
    { "walk", "player", "up", "up", "up" },
    { "var", "TRAIN", ARRIVED },
    { "ride", way },
  }
end

local function officer(row)
  return {
    { "ifFacing", "up", yes = { { "ifItem", "ITEM_PASS", yes = { { "ifSet", row.seen, yes = {
      { "ask", ("Welcome to the MAGNET TRAIN! The next\none goes to %s CITY.\\pMay I see your PASS? Will you ride?")
        :format(row.to), yes = board(row.way), no = { { "say", "We hope to see you soon!" } } },
    }, no = { { "say", row.unseen } } } }, no = { { "say", row.noPass } } } }, no = { { "say", row.aside } } },
  }
end

local ARRIVES = {
  { "walk", "officer", "up", "left", "look right" },
  { "walk", "player", "down", "down", "down" },
  { "walk", "officer", "right", "down", "look down" },
  { "walk", "player", "look up" },
  { "var", "TRAIN", WAITING },
}

-- `row`: the id and song of the place, its `door` out, `to` and `way`, where
-- the train goes; what the officer says without a PASS, to who has not been
-- in the other city (without the flag `seen`), from the platform and to who
-- arrives (`hello`); and the `people` and `signs` that are only there.
function TrainStation.place(row)
  local place = {
    id = row.id, mapType = INSIDE, song = row.song, arrives = row.arrives,
    room = { walls = "station", width = 15, height = 14 },
    things = { { "trackSide", 0, 0 }, { "barrier6", 0, 6 }, { "barrier6", 9, 6 }, { "gateLeft", 6, 6 },
      { "gateRight", 8, 6 }, { "lineMap", 2, 6 }, { "trainHours", 11, 6 }, { "postClock", 13, 5 },
      { "orangeSeats", 1, 9 }, { "orangeSeats", 1, 11 }, { "ticketMachines", 9, 9 }, { "kiosk", 12, 9 },
      { "palmPot", 0, 7 }, { "treePot", 14, 7 }, { "treePot", 0, 12 }, { "palmPot", 14, 12 }, { "towerMat", 6, 13 } },
    doors = { row.door },
    people = { { "OBJ_EVENT_GFX_POLICEMAN", 7, 7, "down", name = "officer", talk = officer(row) } },
    signs = {
      { 2, 7, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 3, 7, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 11, 7, ("TO %s CITY\nPlease have your PASS ready."):format(row.to) },
    },
    scenes = { { var = "TRAIN", is = ARRIVED, steps = { unpack(ARRIVES) } } },
  }
  table.insert(place.scenes[1].steps, { "say", row.hello })
  for _, person in ipairs(row.people) do table.insert(place.people, person) end
  return place
end

return TrainStation
