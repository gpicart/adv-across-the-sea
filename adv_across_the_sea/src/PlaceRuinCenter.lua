-- The RESEARCH CENTER of the RUINS OF ALPH, where the letters of the UNOWN are
-- counted.
local RuinWords = require((...):gsub("[^.]+$", "") .. "RuinWords")

local OUTSIDE = "JO_RUINS_OF_ALPH"

local function scholar(x, y, facing, name, talk)
  return { "OBJ_EVENT_GFX_SCIENTIST", x, y, facing, name = name, talk = talk }
end

return {
  id = "JO_RUINS_RESEARCH_CENTER",
  mapType = 8,
  room = { walls = "laboratory", width = 9, height = 9 },
  things = {
    { "books", 0, 0 }, { "books", 2, 0 }, { "labWindow", 4, 0 }, { "calendar", 5, 0 }, { "computer", 7, 0 },
    { "workbench", 4, 3 }, { "stool", 5, 5 }, { "books", 7, 3 }, { "plant", 0, 7 }, { "plant", 8, 7 }, { "mat", 2, 8 },
  },
  doors = { { 3, 8, "down", to = OUTSIDE, at = 9 } },
  people = {
    scholar(5, 6, "left", "counter", RuinWords.COUNT),
    scholar(6, 3, "up", "reader", { { "ifSet", "RUINS_VISITORS_OFF", yes = {
      { "say", "We've been here for ten years, and we\ncan't read a single line.\\p"
        .. "Letters, letters everywhere, and no\nbody to tell us what they say." },
    }, no = {
      { "say", "The words behind the chambers are in\nthe same letters as the UNOWN.\\p"
        .. "It's as easy as A, B, C, now that we\nknow which one is the A!" },
    } } }),
    scholar(2, 5, "down", "digger", {
      { "say", "The walls of the chambers sound empty\nbehind the panels.\\p"
        .. "There's something written up there.\nMaybe it says how to come in." },
      { "ifSet", "RADIO_GIVEN", yes = {
        { "say", "Is that a RADIO? Here it only picks up\none odd signal, on every station.\\p"
          .. "I left mine on in the hall once.\nThe UNOWN I had never seen came out!" },
      } },
    }),
  },
  signs = {
    { 4, 4, "The puzzle of a chamber, copied on\npaper. Somebody gave up halfway." },
    { 7, 2, "A list: A, B, C, D… Beside each letter\nthere's a drawing with one eye." },
    { 8, 2, "A list: A, B, C, D… Beside each letter\nthere's a drawing with one eye." },
    { 1, 2, "“Who built the ruins of the SEVII\nISLANDS?” A thick one, unread." },
    { 7, 5, "“The dream of the POKéMON that lives\nin the paintings.”" },
  },
  scenes = { { var = "RUINS", is = 1, steps = RuinWords.CENTER } },
}
