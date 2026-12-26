-- This mod's rows of OPTIONS.  In the game's own list they are on the page
-- REGIONS, right after BATTLE OPTIONS; on the POKéPAD,
-- src/OptionSections.lua says where.  Each one is kept per save, in the mod's
-- bucket.
local RegionOptions = {}
RegionOptions.__index = RegionOptions

local PAGE = { id = "group.adv_across_the_sea", label = "REGIONS" }
local AFTER, PREFIX = "group.battle", "adv_across_the_sea."
-- A row: its key, its name, and the values it goes round, the default first.
RegionOptions.ROWS = {
  { key = "menu", label = "MENU", values = { { "pokepad", "POKéPAD" }, { "classic", "CLASSIC" } } },
  { key = "screens", label = "SCREENS", values = { { "pokepad", "POKéPAD" }, { "classic", "CLASSIC" } } },
  { key = "boxes", label = "TEXT BOXES", values = { { "paper", "PAPER" }, { "classic", "CLASSIC" } } },
  { key = "levels", label = "LEVELS", values = { { "badges", "BY BADGES" }, { "original", "ORIGINAL" } } },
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

-- The page is one more of the engine's own table (ui/game3/option_rows.lua);
-- one without rows is not drawn.
local function addPage(pages)
  local members, at = {}, #pages.ORDER + 1
  for i, row in ipairs(RegionOptions.ROWS) do members[i] = PREFIX .. row.key end
  for i, id in ipairs(pages.ORDER) do
    if id == AFTER then at = i + 1 end
  end
  pages.GROUPS[#pages.GROUPS + 1] = { id = PAGE.id, label = PAGE.label, members = members }
  table.insert(pages.ORDER, at, PAGE.id)
end

function RegionOptions:install(pages, hooks)
  addPage(pages)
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
