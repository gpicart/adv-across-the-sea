-- What the region's own rival is called.  The player names him, as in his
-- game; Emerald's rival is always BRENDAN or MAY, and Emerald's texts and
-- battles know no other.
local RegionRival = {}

-- The region's trainers who are its rival, as { [moved number] = true }: his
-- game names him in the battles against some kinds of trainer.
function RegionRival.trainers(region, numbers, trainers)
  local kinds, rivals = {}, {}
  for _, name in ipairs(region.rival.classes) do kinds[numbers.from.trainer_classes.byName[name]] = true end
  for id, trainer in pairs(trainers) do
    if kinds[tonumber(trainer.class)] then rivals[numbers:trainer(id)] = true end
  end
  return rivals
end

-- `rivals`: as above, or nil until the region is there.  `nameOf()`: what the
-- player called him.
function RegionRival.wrapBattles(trainers, rivals, nameOf)
  local get, info = trainers.get, trainers.info
  function trainers.get(id)
    local trainer = get(id)
    if trainer and (rivals() or {})[tonumber(id)] then trainer.name = nameOf() end
    return trainer
  end
  -- The engine puts the rival's name on FireRed's numbers of those kinds,
  -- which are other people in Emerald.
  function trainers.info(id, opts)
    return info(id, opts and setmetatable({ rivalName = false }, { __index = opts }))
  end
end

-- `speaks()`: is it the region that talks?
function RegionRival.wrapTexts(textIR, speaks, nameOf)
  local own = textIR.placeholdersFor
  function textIR.placeholdersFor(ctx)
    local words = own(ctx)
    if not words or not speaks() then return words end
    local name = ctx and ctx.rivalName or nameOf()
    local byGender = setmetatable({ RIVAL = { male = name, female = name } }, { __index = words.byGender })
    return setmetatable({ byGender = byGender }, { __index = words })
  end
end

return RegionRival
