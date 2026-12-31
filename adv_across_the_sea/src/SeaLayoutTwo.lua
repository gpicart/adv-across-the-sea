-- The mapmaker's sheet with KANTO and HOENN (src/SeaChart.lua).
--
--   regions   each one's corner on the sheet, and the part of its game's map
--             that is drawn, twice as small; `towns` are cells of 8 there.
--             `button`: what its game draws on the sea, down to the corner;
--             `fades`: its west goes on into a country nobody has drawn yet
--   isles     what lies beyond KANTO's own map.  A digit is how high the land
--             is; `spot` is where the sheet has a mark
--   courses   from each pier to the middle of the sea, around the islands;
--             the first and the last point only bend the line
--   card      the corner of src/LegendMarks.lua's
return {
  regions = {
    {
      id = "hoenn", x = 9, y = 78, left = 0, top = 0, width = 250, height = 150,
      towns = {
        { 5, 13 }, { 5, 11 }, { 2, 11 }, { 5, 8 }, { 3, 16 }, { 1, 7, 1, 2 }, { 9, 12, 1, 2 }, { 9, 8, 2, 1 }, { 6, 5 },
        { 4, 2 }, { 13, 2 }, { 19, 5, 2, 1 }, { 25, 7, 2, 1 }, { 22, 9 }, { 28, 10, 1, 2 }, { 18, 12 },
      },
    },
    {
      id = "kanto", x = 136, y = 6, left = 24, top = 16, width = 192, height = 143,
      fades = 13, button = { x = 192, y = 128 },
      towns = {
        { 8, 15 }, { 8, 12 }, { 8, 8 }, { 18, 7 }, { 18, 13 }, { 18, 10 }, { 15, 10 }, { 22, 10 },
        { 16, 16 }, { 8, 18 },
        { 6, 7 },
      },
    },
  },
  isles = {
    -- A little isle with a volcano, for the SEVII ISLANDS.
    sevii = { x = 204, y = 88, spot = { 4, 4 }, rows = {
      ".......11111......", ".....112222111....", "...1112233322111..", "..11222333322211..", ".112223333332221..",
      ".1122222332222211.", "..11222222222211..", "...111122221111...", "......11111.......",
    } },
  },
  courses = {
    { { 40, 126 }, { 51, 132 }, { 63, 138 }, { 74, 145 }, { 98, 149 }, { 126, 148 }, { 150, 126 }, { 163, 98 } },
    { { 200, 50 }, { 192, 53 }, { 176, 59 }, { 165, 74 }, { 163, 98 }, { 150, 126 }, { 126, 148 } },
  },
  title = { x = 19, y = 14, width = 96, text = "KANTO & HOENN" },
  signed = { x = 19, y = 38, width = 96 },
  card = { x = 13, y = 35 },
  rose = { x = 209, y = 126 }, ship = { x = 92, y = 54 },
}
