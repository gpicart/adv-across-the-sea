-- The tables of VOLTORB FLIP in Goldenrod City's GAME CORNER: what one is
-- asked before playing, the rules, and the coins that come of it.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")
local VoltorbFlipScreen = require(folder .. "VoltorbFlipScreen")

local CornerFlip = {}
CornerFlip.__index = CornerFlip

local COINS_MAX = 9999
local LINES = { "PLAY", "HOW TO PLAY", "CANCEL" }

--   flipMenu     writes what one chooses from
--   voltorbFlip  plays, until one has enough
CornerFlip.NAMES = { "flipMenu", "voltorbFlip" }

local RULES = "Turn the cards over. Each one\nmultiplies your coins by its number.\\p"
  .. "But if you turn over a VOLTORB, all\nthe coins of the round are gone!\\p"
  .. "The numbers beside each line are its\nsum and how many VOLTORB it hides.\\p"
  .. "Find every 2 and every 3 to win and\ngo up a level.\\p"
  .. "With SELECT you can write on a card\nwhat you think is under it."

-- What a table does.  It takes no coins to play.
CornerFlip.STEPS = { { "ifItem", "ITEM_COIN_CASE", yes = {
  { "say", "VOLTORB FLIP!\nIt takes no coins to play." }, { "menu", "flipMenu" },
  { "ifAnswer", 0, yes = { { "call", "voltorbFlip" } }, no = {
    { "ifAnswer", 1, yes = { { "say", RULES } } },
  } },
}, no = { { "say", "VOLTORB FLIP! But without a COIN\nCASE you can't play." } } } }

-- `scenes`: src/StarterScenes.lua, for its screens in the dark.
function CornerFlip.new(region, engine, scenes)
  return setmetatable({ engine = engine, scenes = scenes, list = region.lists + OwnScripts.MENU }, CornerFlip)
end

function CornerFlip:purse()
  local session = self.engine.Runtime.getSession()
  local function get() return tonumber(session.coins) or 0 end
  return { get = get, add = function(coins) session.coins = math.min(COINS_MAX, get() + coins) end }
end

function CornerFlip:handlers()
  return {
    flipMenu = function()
      self.engine.Multichoice.LISTS[self.list] = { labels = LINES }
      return false
    end,
    voltorbFlip = self.scenes:inTheDark(function(_, done)
      VoltorbFlipScreen.open(self.engine, self:purse(), math.random, done)
    end),
  }
end

return CornerFlip
