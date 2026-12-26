-- A station of the MAGNET TRAIN, the same in both cities: the hall, the
-- officer before the stairs of the platform, and the scene of who arrives.
-- The ride is in src/TrainRide.lua.
local TrainStation = {}

-- Above the stairs, where the player comes in from the train.
TrainStation.PLATFORM = { x = 7, y = 2, facing = "down" }

local INSIDE = 8 -- MAP_TYPE_INDOOR
local WAITING, ARRIVED = 0, 1 -- of the variable TRAIN

local function board(way)
  return {
    { "say", "Thank you! Please go up to the\nplatform. The doors are about to\\lclose." },
    { "sound", "SE_DING_DONG" },
    { "walk", "officer", "left", "look right" },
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
  { "walk", "officer", "left", "look right" },
  { "walk", "player", "down", "down" },
  { "walk", "officer", "right", "look down" },
  { "walk", "player", "look up" },
  { "var", "TRAIN", WAITING },
}

-- `row`: the id and song of the place, its `door` out, `to` and `way`, where
-- the train goes; what the officer says without a PASS, to who has not been
-- in the other city (without the flag `seen`), beside the stairs and to who
-- arrives (`hello`); and the `people` and `signs` that are only there.
function TrainStation.place(row)
  local place = {
    id = row.id, mapType = INSIDE, song = row.song, arrives = row.arrives,
    room = { walls = "laboratory", width = 15, height = 10 },
    things = { { "map", 2, 0 }, { "labWindow", 5, 0 }, { "stepsUp", 7, 1 }, { "labWindow", 9, 0 }, { "notes", 11, 0 },
      { "plant", 0, 1 }, { "plant", 14, 1 }, { "showTable", 1, 5 }, { "showTable", 11, 5 }, { "plant", 0, 8 },
      { "plant", 14, 8 }, { "mat", 6, 9 } },
    doors = { row.door },
    people = { { "OBJ_EVENT_GFX_POLICEMAN", 7, 3, "down", name = "officer", talk = officer(row) } },
    signs = {
      { 2, 1, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 3, 1, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 11, 1, ("TO %s CITY\nPlease have your PASS ready."):format(row.to) },
    },
    scenes = { { var = "TRAIN", is = ARRIVED, steps = { unpack(ARRIVES) } } },
  }
  table.insert(place.scenes[1].steps, { "say", row.hello })
  for _, person in ipairs(row.people) do table.insert(place.people, person) end
  return place
end

return TrainStation
