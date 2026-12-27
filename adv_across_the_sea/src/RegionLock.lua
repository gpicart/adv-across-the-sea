-- REGION LOCK in the battles: those over the limit (LevelLimit.lua) do not
-- enter them, and nobody goes over it by growing.  With nobody left the
-- region is quiet, no wild POKéMON and no trainer who sees the player, and a
-- battle of a scene is lost without a fight.
local RegionLock = {}
RegionLock.__index = RegionLock

-- Battles with rules of their own, by what they are marked with.
local LEFT_ALONE = {
  "link", "frontier", "battleTower", "trainerHill", "trainerTower", "eReader", "secretBase", "dome", "palace",
  "arena", "factory", "pike", "pyramid", "partner", "safariTutorial", "oldManTutorial", "tutorialKind", "firstBattle",
  "firstBattleKind",
}
local WORDS = "None of your POKéMON can battle in\n%s! They go up to Lv. %d there.\\pYou hurried away to rest..."
local CHOOSE = "choose_multi"

function RegionLock.new(engine, limit)
  return setmetatable({ engine = engine, limit = limit, paying = 0 }, RegionLock)
end

function RegionLock:isSafari() return self.engine.Safari.isActive(self.engine.Runtime.getSession()) end

function RegionLock:isLeftAlone(foe, opts)
  for _, key in ipairs(LEFT_ALONE) do
    if opts[key] or type(foe) == "table" and foe[key] then return true end
  end
  return self:isSafari()
end

function RegionLock:team()
  local session = self.engine.Runtime.getSession()
  return session and session.party or {}
end

function RegionLock:isQuiet() return self.limit:leavesNobody(self:team()) end

-- A loss that costs nothing leaves the player where they are.
local function staysThere(opts)
  return opts.noWhiteout or opts.earlyRival and (tonumber(opts.rivalFlags) or 0) % 2 == 1
end

-- What the engine does after a lost battle, but for the money.
function RegionLock:lose(opts)
  local engine = self.engine
  if staysThere(opts) then engine.Party.healAll(self:team())
  elseif not opts.scriptedLoss then engine.Field.respawnAtHeal() end
  engine.Space.returnToField()
  opts.done("lose")
end

-- Only who starts it from a scene waits for how it ends (`opts.done`).
function RegionLock:forfeit(opts)
  if not opts.done then return nil, "nobody can battle here" end
  local engine, fade = self.engine, self.engine.Fade
  engine.Runtime.getSession().battleOutcome = engine.Natives.outcome_to_code("lose")
  engine.Message.show(WORDS:format(self.limit:region().name, self.limit:now()), { done = function()
    fade.begin(fade.MODE.TO_BLACK, 1, function() self:lose(opts) end)
  end })
  return true
end

function RegionLock:start(own, mod, game, foe, opts)
  opts = opts or {}
  if not self.limit:now() or self:isLeftAlone(foe, opts) then return own(mod, game, foe, opts) end
  local team = self:team()
  if self:isQuiet() then return self:forfeit(opts) end
  if self.limit:countLocked(team) > 0 then opts.playerPartyIndices = self.limit:fitting(team) end
  return own(mod, game, foe, opts)
end

function RegionLock:wrapBattles()
  local bridge, party, encounters = self.engine.BattleBridge, self.engine.Party, self.engine.Encounters
  local start, state, step = bridge.start, party.monsStateToDoubles, encounters.onStep
  function bridge.start(...) return self:start(start, ...) end
  -- Whether there are two for a battle of two against two.
  function party.monsStateToDoubles(team, ...)
    if team ~= self:team() or self.limit:countLocked(team) == 0 then return state(team, ...) end
    local answer = state(self.limit:able(team), ...)
    -- The others are there, but of no use.
    return answer == party.PLAYER_HAS_ONE_MON and party.PLAYER_HAS_ONE_USABLE_MON or answer
  end
  function encounters.onStep(...)
    if self:isQuiet() and not self:isSafari() then return nil end
    return step(...)
  end
end

-- What a trainer who has seen the player asks before coming.
function RegionLock:wrapSight()
  local sight = self.engine.TrainerSight
  local isBlocked = sight.blockedByDoubles
  function sight.blockedByDoubles(...) return self:isQuiet() or isBlocked(...) end
end

-- The three beside STEVEN are chosen from the team.
function RegionLock:wrapChoice()
  local menu = self.engine.PartyMenu
  local show = menu.show
  function menu.show(team, overlay, opts, ...)
    if opts and opts.mode == CHOOSE and not opts.eligible and self.limit:now() then
      opts.eligible = function(_, mon)
        return not mon.isEgg and (tonumber(mon.hp) or 0) > 0 and not self.limit:locks(mon)
      end
    end
    return show(team, overlay, opts, ...)
  end
end

-- What one may still win: up to the first point of the limit's level.
function RegionLock:allowed(mon, amount)
  local limit, experience = self.limit:now(), self.engine.Experience
  if not limit or self.paying == 0 then return amount end
  if (tonumber(mon.level) or 1) >= limit then return 0 end
  experience.syncExpToLevel(mon)
  local room = experience.expForLevel(experience.growthRate(mon), limit) - mon.exp
  return math.max(0, math.min(tonumber(amount) or 0, room))
end

-- Only what a battle pays: the DAY-CARE's goes the same way.
function RegionLock:wrapGrowth()
  local experience, items = self.engine.Experience, self.engine.ItemUse
  local award, apply, candy = experience.awardFoe, experience.apply, items.useRareCandy
  local function paid(ok, ...)
    self.paying = self.paying - 1
    if not ok then error((...), 0) end
    return ...
  end
  function experience.awardFoe(...)
    self.paying = self.paying + 1
    return paid(pcall(award, ...))
  end
  function experience.apply(mon, amount, ...) return apply(mon, self:allowed(mon, amount), ...) end
  function items.useRareCandy(session, mon, ...)
    local limit = mon and self.limit:now()
    if limit and (tonumber(mon.level) or 1) >= limit then
      return false, "no_effect", (self.engine.RomText.box("gText_WontHaveEffect"))
    end
    return candy(session, mon, ...)
  end
end

function RegionLock:install()
  self:wrapBattles()
  self:wrapSight()
  self:wrapChoice()
  self:wrapGrowth()
end

return RegionLock
