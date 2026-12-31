-- The National Park on the days of its BUG-CATCHING CONTEST: the same ground,
-- with other people and other POKéMON.
local folder = (...):gsub("[^.]+$", "")
local ContestLineUp = require(folder .. "ContestLineUp")
local ContestSteps = require(folder .. "ContestSteps")
local park = require(folder .. "PlaceNationalPark")

local looks = {}
for _, row in ipairs(ContestLineUp.LIST) do looks[row[1]] = row[2] end

-- Those who take part; five of them are seen each time.
local function rival(name, x, y, way, words)
  return { "OBJ_EVENT_GFX_" .. looks[name], x, y, way, name = name, hidden = "CONTEST_" .. name, restless = true,
    talk = { { "say", name .. ": " .. words } } }
end

return {
  id = "JO_NATIONAL_PARK_CONTEST", sameAs = park.id, -- where its gates lead on other days
  mapType = park.mapType, song = "MUS_RG_ENCOUNTER_BOY", border = park.border, grid = park.grid, things = park.things,
  doors = park.doors, signs = park.signs,
  people = {
    rival("DON", 13, 9, "down", "You won't find one like\nmine. I've been here since six!"),
    rival("ED", 27, 28, "left", "A PARASECT with SPORE.\nThat's how it's done."),
    rival("NICK", 8, 21, "right", "I only care for the\nfast ones. The rest can wait."),
    rival("WILLIAM", 30, 11, "down", "Winning? Oh, no. I come\nto see rare POKéMON."),
    rival("BENNY", 15, 27, "up", "Shhh! There's a SCYTHER\nover there. Don't move!"),
    rival("BARRY", 31, 24, "left", "First make it weak, and\nonly then throw the BALL."),
    rival("CINDY", 20, 8, "down", "Bugs are so cute! You\nthink so too, right?"),
    rival("JOSH", 7, 17, "right", "I had bugs in my cradle.\nI can't lose this!"),
    rival("SAMUEL", 24, 30, "up", "Chatting won't fill your\nBALLS, you know."),
    rival("KIPP", 33, 17, "left", "I read four books about\nbugs. I'm more than ready."),
  },
  scenes = {}, scripts = ContestSteps.NEWS,
}
