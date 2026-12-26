-- A clipped hedge, a cell wide: which block of Kanto's (src/HostTiles.lua) each
-- cell of it is, by the ways it goes on.
local HedgeBlocks = {}

-- By "left", "right", "up" and "down", 1 where there is more of it.
local BLOCKS = {
  ["0100"] = 0x13D, ["1100"] = 0x13E, ["1000"] = 0x13F, ["0001"] = 0x145, ["0101"] = 0x146, ["1001"] = 0x147,
  ["0010"] = 0x14D, ["0110"] = 0x14E, ["1010"] = 0x14F, ["0011"] = 0x157,
}
local ALONE = 0x005 -- a bush
local WAYS = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }

function HedgeBlocks.at(grid, x, y)
  if grid:ground(x, y) ~= "hedge" then return nil end
  local key = {}
  for i, way in ipairs(WAYS) do
    key[i] = grid:ground(x + way[1], y + way[2]) == "hedge" and "1" or "0"
  end
  return BLOCKS[table.concat(key)] or ALONE
end

return HedgeBlocks
