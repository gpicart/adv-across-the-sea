-- What stands on a map of ours, by name:
--
--   cells   { width, height } it takes on the ground
--   blocks  rows of blocks of Kanto's towns (src/HostTiles.lua), which may be
--           higher than its cells; or
--   draw    gives its picture, `high` cells high, which stands on the lowest
--           row of its cells.  What is higher than them is drawn over whoever
--           walks behind
--   steps   its cells that are walked: { column, rows above the lowest, what
--           the cell does }, as stairs with a rail
local folder = (...):gsub("[^.]+$", "")
local JohtoHouses = require(folder .. "JohtoHouses")

-- metatile_behaviors.h: a cell that is not left, or entered, by a side.
local NOT_EAST, NOT_WEST, NOT_SOUTH, NOT_NORTH_EAST = 0x30, 0x31, 0x33, 0x34

return {
  mailbox = { cells = { 1, 1 }, blocks = { { 0x2A5 }, { 0x2AD } } },
  -- Logs, side by side, and one behind the other on the left.
  fence = { cells = { 1, 1 }, blocks = { { 0x0E6 } } },
  fenceCorner = { cells = { 1, 1 }, blocks = { { 0x0E8 } } },
  sideFence = { cells = { 1, 1 }, blocks = { { 0x0F0 } } },
  -- The stairs on its right go up to a landing, where Elm's own door is.  The
  -- last two are the grass beyond its rail.
  lab = { cells = { 7, 4 }, high = 6, draw = JohtoHouses.lab,
    steps = { { 6, 0, NOT_EAST }, { 6, 1, NOT_EAST }, { 6, 2, NOT_EAST }, { 6, 3, NOT_NORTH_EAST },
      { 7, 3, NOT_WEST }, { 6, 4, NOT_SOUTH } } },
  playersHome = { cells = { 5, 4 }, high = 6, draw = JohtoHouses.playersHome },
  home = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.cabin },
}
