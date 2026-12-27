-- The mapmaker's sheet with the three regions: the blank to the west of KANTO
-- is JOHTO, and the two are one land.  src/SeaLayoutTwo.lua says what each row
-- is; `joins` is how far its west gives way to the land that is there, `wash`
-- the colours of a region, and `names` where each one is written.
return {
  regions = {
    {
      id = "hoenn", wash = "tropic", x = 9, y = 78, left = 0, top = 0, width = 250, height = 150,
      towns = {
        { 5, 13 }, { 5, 11 }, { 2, 11 }, { 5, 8 }, { 3, 16 }, { 1, 7, 1, 2 }, { 9, 12, 1, 2 }, { 9, 8, 2, 1 }, { 6, 5 },
        { 4, 2 }, { 13, 2 }, { 19, 5, 2, 1 }, { 25, 7, 2, 1 }, { 22, 9 }, { 28, 10, 1, 2 }, { 18, 12 },
      },
    },
    {
      id = "johto", wash = "autumn", x = 10, y = 6, left = 0, top = 0, width = 224, height = 120,
      towns = {
        { 20, 10 }, { 15, 10 }, { 12, 5 }, { 9, 13 }, { 8, 9 }, { 10, 3 }, { 5, 5 }, { 1, 9 }, { 15, 3 }, { 19, 3 },
        { 21, 6 },
      },
    },
    -- INDIGO PLATEAU is at the same place on both of their maps.
    {
      id = "kanto", x = 94, y = 6, left = 24, top = 16, width = 192, height = 143,
      joins = 14,
      button = { x = 192, y = 128 },
      towns = {
        { 8, 15 }, { 8, 12 }, { 8, 8 }, { 18, 7 }, { 18, 13 }, { 18, 10 }, { 15, 10 }, { 22, 10 },
        { 16, 16 }, { 8, 18 },
        { 6, 7 },
      },
    },
  },
  isles = {
    -- A little isle with a volcano, for the SEVII ISLANDS.
    sevii = { x = 200, y = 50, spot = { 4, 4 }, rows = {
      ".......11111......", ".....112222111....", "...1112233322111..", "..11222333322211..", ".112223333332221..",
      ".1122222332222211.", "..11222222222211..", "...111122221111...", "......11111.......",
    } },
  },
  courses = {
    { { 40, 126 }, { 51, 132 }, { 63, 138 }, { 74, 145 }, { 98, 149 }, { 122, 148 }, { 133, 134 },
      { 138, 113 }, { 156, 94 }, { 170, 80 } },
    { { 40, 20 }, { 31, 30 }, { 24, 46 }, { 28, 64 }, { 50, 73 }, { 78, 76 },
      { 104, 80 }, { 130, 87 }, { 156, 94 }, { 180, 98 } },
    { { 158, 40 }, { 150, 53 }, { 134, 59 }, { 127, 70 }, { 138, 84 }, { 156, 94 }, { 180, 98 } },
  },
  names = {
    { text = "JOHTO", x = 70, y = 58, width = 38, height = 14 },
    { text = "KANTO", x = 186, y = 14, width = 38, height = 14 },
    { text = "HOENN", x = 92, y = 87, width = 38, height = 14 },
  },
  title = { x = 145, y = 118, width = 82, text = "ACROSS THE SEA" },
  signed = { x = 145, y = 137, width = 82 },
  card = { x = 120, y = 113 },
  rose = { x = 216, y = 91 }, ship = { x = 173, y = 72 },
}
