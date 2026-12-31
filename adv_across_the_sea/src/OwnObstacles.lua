-- The trees, rocks and boulders of a region that is read from no game: they do
-- what those of the region across the sea do, but ask for the badge of theirs
-- (its story's `fieldMoves`).  Without a script the engine asks by itself, and
-- takes the question away before YES and NO.
local OwnObstacles = {}
OwnObstacles.__index = OwnObstacles

-- By picture: the move each one asks for, and a map that has one.
OwnObstacles.KINDS = {
  OBJ_EVENT_GFX_CUT_TREE = { move = "CUT", map = "FR_ROUTE_2" },
  OBJ_EVENT_GFX_ROCK_SMASH_ROCK = { move = "ROCK_SMASH", map = "FR_MT_EMBER_EXTERIOR" },
  OBJ_EVENT_GFX_PUSHABLE_BOULDER = { move = "STRENGTH", map = "FR_SEAFOAM_ISLANDS_1F" },
}

-- `pictureOf(who)`: the number of a picture.  The scripts are added to `out`.
function OwnObstacles.new(region, bundle, pictureOf, out)
  return setmetatable({ region = region, bundle = bundle, pictureOf = pictureOf, out = out }, OwnObstacles)
end

function OwnObstacles:likeIt(who, map)
  local picture = self.pictureOf(who)
  for _, object in ipairs(self.bundle.events[map].objects) do
    if object.graphicsId == picture then return self.bundle.scripts[object.scriptKey] end
  end
  error("no " .. who .. " in " .. map)
end

-- The first flag those scripts look at is the badge.
function OwnObstacles:withOwnBadge(rows, move)
  local story, out, isDone = self.region.story, {}, false
  local badge = self.region.flags + story.flags[story.fieldMoves[move]]
  for i, row in ipairs(rows) do
    local isBadge = row.op == "checkflag" and not isDone
    isDone = isDone or isBadge
    out[i] = isBadge and { op = "checkflag", [1] = badge, flag = badge } or row
  end
  return out
end

-- The key of what one of them does; nil for anybody else.
function OwnObstacles:scriptOf(who)
  local kind = OwnObstacles.KINDS[who]
  if not kind then return end
  local key = self.region.id .. ":obstacle:" .. kind.move
  self.out.scripts[key] = self.out.scripts[key] or self:withOwnBadge(self:likeIt(who, kind.map), kind.move)
  return key
end

return OwnObstacles
