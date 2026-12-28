-- What a roof of src/DeepRoof.lua is covered with.  Each skin answers how much
-- darker a pixel is than its face: `across` counts beside the slope, from the
-- middle of the front or from the corner of a side, and `along` down it.
local RoofSkins = {}

-- Boards that lie across the roof.
function RoofSkins.boards(across, along)
  local at = along % 7
  if at == 6 then return 1 end
  return at == 0 and across % 23 > 2 and -1 or 0
end

-- Flat slates, each row half a slate from the next.
function RoofSkins.slates(across, along)
  local row = math.floor(along / 6)
  if along % 6 == 5 then return 1 end
  local at = (across + row % 2 * 4) % 8
  if at == 0 then return 1 end
  return along % 6 == 0 and at < 6 and -1 or 0
end

-- Sheets of metal side by side, with a rib where two of them meet.
function RoofSkins.sheets(across)
  local at = across % 7
  if at == 0 then return 1 elseif at == 1 then return -1 end
  return 0
end

return RoofSkins
