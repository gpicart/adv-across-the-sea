-- The other end of the MAGNET TRAIN: a place of the region across the sea,
-- told with Johto because its story is (src/SaffronStation.lua is the
-- building).
local folder = (...):gsub("[^.]+$", "")
local TrainStation = require(folder .. "TrainStation")
local SaffronStation = require(folder .. "SaffronStation")

return TrainStation.place({
  id = SaffronStation.INSIDE,
  song = "MUS_RG_VERMILLION",
  -- Which of the city's doors it is, is known when the building is there.
  door = { 7, 13, "down", to = SaffronStation.MAP, at = 1, across = true },
  to = "GOLDENROD", way = "johto", seen = "SAW_GOLDENROD_STATION",
  noPass = "Do you have a PASS for the MAGNET\nTRAIN?\\p…No? Then I can't let you through.\\p"
    .. "They say that a girl of this city won\none. The one who copies everybody.",
  unseen = "Your PASS is fine, but you have never\nbeen in GOLDENROD CITY, have you?\\p"
    .. "The first trip has to be on foot.\nAfter it, ride as much as you like!",
  aside = "The MAGNET TRAIN goes to GOLDENROD\nCITY, on the other side of the sea.",
  hello = "Welcome to SAFFRON CITY!\nMind the step.",
  people = {
    { "OBJ_EVENT_GFX_WOMAN_2", 10, 12, "left", talk = {
      { "say", "I work in the RADIO TOWER and live\nhere.\\pI sleep on the train. It's so smooth\n"
        .. "that I once woke up back at home!" },
    } },
    { "OBJ_EVENT_GFX_BOY", 5, 8, "right", restless = true, talk = {
      { "say", "It doesn't touch the rails, you know?\\pMagnets hold it up. That's why there's\nno noise!" },
    } },
  },
})
