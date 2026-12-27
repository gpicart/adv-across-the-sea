-- BUENA's PASSWORD: one word every evening on the RADIO, and whoever tells it
-- to her in the TOWER gets a point on their BLUE CARD, which is worth prizes
-- upstairs (src/RadioPrizes.lua has the talk and the desk).
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")
local RadioDays = require(folder .. "RadioDays")

local BuenaShow = {}
BuenaShow.__index = BuenaShow

BuenaShow.FULL = 30
-- What `buenaOpen` and `buenaTold` answer.
BuenaShow.OPEN, BuenaShow.CARD_FULL = 1, 2
BuenaShow.WRONG, BuenaShow.RIGHT, BuenaShow.LAST_POINT, BuenaShow.LEFT = 0, 1, 2, 3

-- { what it is about, three words }: one of them is the night's.
BuenaShow.WORDS = {
  { "a POKéMON to carry in your arms", "TOGEPI", "CLEFFA", "IGGLYBUFF" },
  { "a town with an old story", "ECRUTEAK", "AZALEA", "BLACKTHORN" },
  { "something to drink", "MOOMOO MILK", "FRESH WATER", "LEMONADE" },
  { "one of KURT's BALLS", "LURE BALL", "MOON BALL", "HEAVY BALL" },
  { "a GYM LEADER", "WHITNEY", "JASMINE", "CLAIR" },
  { "a move that makes noise", "GROWL", "SCREECH", "PERISH SONG" },
  { "a POKéMON of the night", "HOOTHOOT", "MURKROW", "MISDREAVUS" },
  { "something from a tree", "BERRY", "APRICORN", "HONEY" },
  { "a place to get lost in", "DARK CAVE", "UNION CAVE", "ILEX FOREST" },
  { "a type of POKéMON", "STEEL", "GHOST", "DRAGON" },
  { "a POKéMON that sleeps a lot", "SNORLAX", "SLOWPOKE", "ABRA" },
  { "a way to travel", "BICYCLE", "MAGNET TRAIN", "LAPRAS" },
  { "a stone that shines", "SUN STONE", "MOON STONE", "FIRE STONE" },
  { "a show of this RADIO", "POKéDEX SHOW", "LUCKY NUMBER", "POKéMON TALK" },
}

-- The desk's lists, by the special that writes each one.
BuenaShow.LISTS = {
  buenaPrizes = { { name = "ULTRA BALL", item = "ITEM_ULTRA_BALL", price = 2 },
    { name = "FULL RESTORE", item = "ITEM_FULL_RESTORE", price = 2 },
    { name = "NUGGET", item = "ITEM_NUGGET", price = 3 },
    { name = "RARE CANDY", item = "ITEM_RARE_CANDY", price = 3 },
    { name = "VITAMINS", list = "buenaVitamins", price = 5 } },
  buenaVitamins = { { name = "HP UP", item = "ITEM_HP_UP", price = 5 },
    { name = "PROTEIN", item = "ITEM_PROTEIN", price = 5 }, { name = "IRON", item = "ITEM_IRON", price = 5 },
    { name = "CALCIUM", item = "ITEM_CALCIUM", price = 5 }, { name = "CARBOS", item = "ITEM_CARBOS", price = 5 },
    { name = "ZINC", item = "ITEM_ZINC", price = 5 } },
}
BuenaShow.NAMES = { "buenaOpen", "buenaWords", "buenaTold", "buenaPoints", "buenaCan", "buenaPay", "buenaPrizes",
  "buenaVitamins" }

local STAY, CARD = "CANCEL", "ITEM_BLUE_CARD"

-- `days`: src/RadioDays.lua's; `card`: the number of the BLUE CARD.
function BuenaShow.new(region, engine, days, card)
  return setmetatable({ region = region, engine = engine, days = days, card = card,
    list = region.lists + OwnScripts.MENU }, BuenaShow)
end
BuenaShow.CARD = CARD

function BuenaShow:var(name, value)
  local flags, id = self.engine.Flags, self.region.vars + self.region.story.vars[name]
  if value then return flags.setVar(self.engine.Space.store, nil, id, value) end
  return flags.getVar(self.engine.Space.store, nil, id)
end

function BuenaShow:points() return self:var("BUENA_POINTS") end
function BuenaShow:isDone() return self:var("BUENA_DAY") == self.days:show() end
-- Whether the player has her number.
function BuenaShow:isFriend()
  return self.engine.Flags.getFlag(self.engine.Space.store, nil,
    self.region.flags + self.region.story.flags.BUENA_NUMBER) == true
end
function BuenaShow:hasCard()
  return self.engine.Bag.has(self.engine.Runtime.getSession().bag, self.card, 1) == true
end

-- Tonight's, or last night's until 18: its row, and which of the three it is.
function BuenaShow:secret()
  local mixed = RadioDays.mix(self.days:show(), 1)
  return BuenaShow.WORDS[mixed % #BuenaShow.WORDS + 1], math.floor(mixed / 100) % 3 + 1
end

function BuenaShow:password()
  local row, which = self:secret()
  return row[which + 1], row[1]
end

function BuenaShow:show(rows)
  rows[#rows + 1] = STAY
  self.engine.Multichoice.LISTS[self.list] = { labels = rows }
end

function BuenaShow:open()
  if self:isDone() then return 0 end
  return self:points() >= BuenaShow.FULL and BuenaShow.CARD_FULL or BuenaShow.OPEN
end

-- `line`: of the list of three, from 0.
function BuenaShow:told(line)
  if line > 2 then return BuenaShow.LEFT end
  local _, which = self:secret()
  self:var("BUENA_DAY", self.days:show())
  if line + 1 ~= which then return BuenaShow.WRONG end
  local points = self:points() + 1
  self:var("BUENA_POINTS", points)
  return points == BuenaShow.FULL and BuenaShow.LAST_POINT or BuenaShow.RIGHT
end

local function label(row) return ("%s  %d"):format(row.name, row.price) end

function BuenaShow:handlers()
  local flags, space, out = self.engine.Flags, self.engine.Space, {}
  local function get(ctx, var) return flags.getVar(space.store, ctx, var) end
  local function answer(ctx, value) flags.setVar(space.store, ctx, OwnCalendar.RESULT, value) end
  local function add(name, run)
    out[name] = function(ctx)
      local value = run(ctx)
      if value then answer(ctx, value) end
      return false
    end
  end
  local function write(ctx) ctx.stringVars[1] = tostring(self:points()) end
  add("buenaOpen", function(ctx) write(ctx) return self:open() end)
  add("buenaWords", function() self:show({ unpack((self:secret()), 2) }) end)
  add("buenaTold", function(ctx)
    local told = self:told(get(ctx, OwnCalendar.RESULT))
    write(ctx)
    return told
  end)
  add("buenaPoints", write)
  add("buenaCan", function(ctx) return self:points() >= get(ctx, OwnScripts.ARGUMENT) and 1 or 0 end)
  add("buenaPay", function(ctx)
    self:var("BUENA_POINTS", self:points() - get(ctx, OwnScripts.ARGUMENT))
    write(ctx)
  end)
  for name, rows in pairs(BuenaShow.LISTS) do
    add(name, function()
      local labels = {}
      for i, row in ipairs(rows) do labels[i] = label(row) end
      self:show(labels)
    end)
  end
  return out
end

return BuenaShow
