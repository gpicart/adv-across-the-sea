-- Whether a move is physical, special or status, and its mark: Advance
-- Split's, the same it shows in battle.  Without that mod nobody says it.
local MoveCategory = {}
MoveCategory.__index = MoveCategory

MoveCategory.WIDTH = 16 -- of a mark, which is 8 high

-- `split()`: what Advance Split exports, or nil.  It is asked each time,
-- because that mod may come after this one.
function MoveCategory.new(split) return setmetatable({ split = split }, MoveCategory) end

-- "physical", "special" or "status", or nil.
function MoveCategory:of(move)
  local other = self.split()
  return other and other.category(move) or nil
end

function MoveCategory:draw(category, x, y) self.split().Mark.draw(love.graphics, category, x, y) end

return MoveCategory
