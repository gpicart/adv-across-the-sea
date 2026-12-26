-- What the badges of a region that is read from no game let the player do out
-- of battle (its story's `fieldMoves`).  Elsewhere the other regions' count.
local OwnBadges = {}

function OwnBadges.install(region, fieldMoves, here)
  local own, story = fieldMoves.badgeFlag, region.story
  function fieldMoves.badgeFlag(move)
    if not here() then return own(move) end
    local badge = story.fieldMoves[move]
    return badge and region.flags + story.flags[badge]
  end
end

return OwnBadges
