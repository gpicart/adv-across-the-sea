-- This mod's rows of OPTIONS.  In the game's own list they are on two pages,
-- COMFORT, right after SPEED, and REGIONS, right after BATTLE OPTIONS; on the
-- POKéPAD, src/OptionSections.lua says where.  Each one is kept per save, in the mod's
-- bucket.
local RegionOptions = {}
RegionOptions.__index = RegionOptions

local PREFIX = "adv_across_the_sea."
local PAGES = {
  { id = "group.adv_across_the_sea", label = "REGIONS", after = "group.battle" },
  { id = "group.adv_across_the_sea_comfort", label = "COMFORT", after = "group.speed", isComfort = true },
}
-- A row: its key, its name, and the values it goes round, the default first.
RegionOptions.ROWS = {
  { key = "menu", label = "MENU", values = { { "pokepad", "POKéPAD" }, { "classic", "CLASSIC" } } },
  { key = "screens", label = "SCREENS", values = { { "pokepad", "POKéPAD" }, { "classic", "CLASSIC" } } },
  { key = "boxes", label = "TEXT BOXES", values = { { "paper", "PAPER" }, { "classic", "CLASSIC" } } },
  { key = "levels", label = "LEVELS", values = { { "badges", "BY BADGES" }, { "original", "ORIGINAL" } } },
  -- It was REGION LOCK: the key stays, for the saves that have it.
  { key = "regionLock", label = "FRESH START", values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "freeHm", label = "FREE HM", isComfort = true, values = { { "on", "ON" }, { "off", "OFF" } } },
  { key = "repelAgain", label = "REPEL AGAIN", isComfort = true, values = { { "on", "ON" }, { "off", "OFF" } } },
  { key = "quickHeal", label = "QUICK HEAL", isComfort = true, values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "autosave", label = "AUTOSAVE", isComfort = true, values = { { "on", "ON" }, { "off", "OFF" } } },
  { key = "retryBosses", label = "RETRY BOSSES", isComfort = true, values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "lowHpBeep", label = "LOW HP BEEP", isComfort = true,
    values = { { "short", "SHORT" }, { "always", "ALWAYS" }, { "off", "OFF" } } },
  { key = "doubleMoney", label = "DOUBLE MONEY", isComfort = true, values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "halfPrices", label = "HALF PRICES", isComfort = true, values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "cheapImprovements", label = "CHEAP IMPROVEMENTS", isComfort = true,
    values = { { "off", "OFF" }, { "on", "ON" } } },
}

-- `isShown[key]()`: whether there is a use for that row; one that is not in
-- it is always there.
function RegionOptions.new(save, isShown)
  return setmetatable({ save = save, isShown = isShown }, RegionOptions)
end

local function place(row, value)
  for i, pair in ipairs(row.values) do
    if pair[1] == value then return i end
  end
  return 1
end

function RegionOptions:pair(row) return row.values[place(row, self.save:get("option." .. row.key, nil))] end

function RegionOptions:get(key)
  for _, row in ipairs(RegionOptions.ROWS) do
    if row.key == key then return self:pair(row)[1] end
  end
end

function RegionOptions:step(row, direction)
  local at = place(row, self:pair(row)[1]) + (direction and direction < 0 and -1 or 1)
  self.save:set("option." .. row.key, row.values[(at - 1) % #row.values + 1][1])
  return true
end

-- The pages are two more of the engine's own table
-- (ui/game3/option_rows.lua); one without rows is not drawn.
local function addPage(pages, page)
  local members, at = {}, #pages.ORDER + 1
  for _, row in ipairs(RegionOptions.ROWS) do
    if row.isComfort == page.isComfort then members[#members + 1] = PREFIX .. row.key end
  end
  for i, id in ipairs(pages.ORDER) do
    if id == page.after then at = i + 1 end
  end
  pages.GROUPS[#pages.GROUPS + 1] = { id = page.id, label = page.label, members = members }
  table.insert(pages.ORDER, at, page.id)
end

function RegionOptions:install(pages, hooks)
  for _, page in ipairs(PAGES) do addPage(pages, page) end
  hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    for _, row in ipairs(RegionOptions.ROWS) do
      local isShown = self.isShown[row.key]
      if not isShown or isShown() then
        rows[#rows + 1] = {
          id = PREFIX .. row.key, label = row.label,
          value = function() return self:pair(row)[2] end,
          step = function(_, direction) return self:step(row, direction) end,
        }
      end
    end
    return rows
  end)
end

return RegionOptions
