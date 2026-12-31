-- The ten sections of OPTIONS on the POKéPAD (docs/dev/ui-plan.md), and which
-- one each of the engine's rows goes to.  Pure Lua.
local OptionSections = {}

-- `rows`: the order of the ones we know.  `pages`: the engine's and our
-- mods' pages (ui/game3/option_rows.lua) whose other rows go here too.
-- `room`: for a name wider than its tile's column.
OptionSections.LIST = {
  { id = "comfort", name = "COMFORT", color = "f8d08c", hint = "Small helps on the way, and speeds.",
    pages = { "group.speed", "group.adv_across_the_sea_comfort" },
    rows = { "adv_across_the_sea.freeHm", "adv_across_the_sea.repelAgain", "adv_across_the_sea.quickHeal",
      "adv_across_the_sea.autosave", "adv_across_the_sea.retryBosses", "adv_across_the_sea.lowHpBeep",
      "adv_across_the_sea.doubleMoney", "adv_across_the_sea.halfPrices",
      "adv_across_the_sea.cheapImprovements",
      "textSpeed", "speedOverworld", "speedBattle", "speedMenu" } },
  { id = "sound", name = "SOUND", color = "b8e4b0", hint = "Music, effects and how they mix.",
    pages = { "group.audio" }, rows = { "musicVol", "sfxVol", "sound", "musicFilter", "audioMode" } },
  { id = "screen", name = "SCREEN", color = "a8d0f4", hint = "The window, its look and the zoom.",
    pages = { "group.adv_across_the_sea", "group.video", "group.graphics", "group.extras" },
    rows = { "adv_across_the_sea.menu", "adv_across_the_sea.screens", "adv_across_the_sea.boxes", "frameType",
      "zoom", "tilt", "videoMode", "orientation", "uiLayout", "uiLetterbox", "faithfulRes", "screenPos", "voidFill",
      "colors", "shaderfx", "shaderfx2", "fpsCap", "vsync", "logicClock", "performance" } },
  { id = "buttons", name = "BUTTONS", color = "d0c4f8", hint = "Which key does what.",
    pages = {}, rows = { "controls", "tapToMove", "buttonMode", "touchControls", "haptics", "hotbar" } },
  { id = "battle", name = "BATTLE", color = "f4a89c", hint = "How battles look and are fought.",
    pages = { "group.battle", "group.adv_battle" },
    rows = { "battleScene", "battleStyle", "adv_battle.hud", "adv_battle.lastBall", "adv_battle.catchChance" } },
  { id = "challenge", name = "CHALLENGE", room = 52, color = "d8bcf0", hint = "How hard the adventure is.",
    pages = { "group.adv_challenge" },
    rows = { "adv_challenge.trainerAi", "adv_challenge.difficulty", "adv_challenge.trainerDex",
      "adv_across_the_sea.regionLock", "adv_across_the_sea.levels", "adv_challenge.levelScaling",
      "adv_challenge.wildScaling", "adv_challenge.scaleFrom", "adv_challenge.levelCap", "adv_challenge.expShare",
      "adv_challenge.expRate", "adv_challenge.catchExp", "adv_challenge.rematch" } },
  { id = "dex", name = "DEX", color = "f0968c", hint = "Wild POKéMON, shinies and DEXNAV.",
    pages = { "group.adv_dex" },
    rows = { "adv_dex.wild", "adv_dex.timeOfDay", "adv_dex.tradeEvos", "adv_dex.shinyOdds", "adv_dex.dexnav",
      "adv_dex.dexnavCall", "adv_dex.dexnavChain", "adv_dex.dexStyle" } },
  { id = "moves", name = "MOVES", color = "a8e0d8", hint = "Moves, items, TMs and tutors.",
    pages = { "group.adv_moves" }, rows = { "adv_moves.split", "adv_moves.mark", "adv_moves.fairy" } },
  { id = "day", name = "DAY", color = "f8dc98", hint = "Day, night and their lights.",
    pages = { "group.adv_day" }, rows = { "adv_day.dayLength", "adv_day.colors", "adv_day.lights" } },
  { id = "mods", name = "MODS", color = "b0d4f0", hint = "What is installed, and the rest.",
    pages = {}, rows = { "mods", "eventTickets" } },
}
local LAST = #OptionSections.LIST

-- Each row's section and place in it, and each page's section.
local function known()
  local places, pages = {}, {}
  for number, section in ipairs(OptionSections.LIST) do
    for at, id in ipairs(section.rows) do places[id] = { number, at } end
    for _, id in ipairs(section.pages) do pages[id] = number end
  end
  return places, pages
end

local PLACES, PAGES = known()

-- The section of a row we do not know, by the page it is on.
local function byPage(groups)
  local out = {}
  for _, group in ipairs(groups) do
    for _, id in ipairs(group.members) do out[id] = PAGES[group.id] end
  end
  return out
end

-- The rows we know in our order, and the others behind them in the engine's.
local function inOrder(rows)
  local at = {}
  for index, row in ipairs(rows) do
    local place = row.id and PLACES[row.id]
    at[row] = place and place[2] or 1000 + index
  end
  table.sort(rows, function(a, b) return at[a] < at[b] end)
  return rows
end

-- `rows`: the engine's, all in one list; `groups`: its pages.  It answers
-- with the rows of each section, ten lists: none is lost.
function OptionSections.sort(rows, groups)
  local out, paged = {}, byPage(groups)
  for number = 1, LAST do out[number] = {} end
  for _, row in ipairs(rows) do
    local place = row.id and PLACES[row.id]
    local list = out[place and place[1] or row.id and paged[row.id] or LAST]
    list[#list + 1] = row
  end
  for _, list in ipairs(out) do inOrder(list) end
  return out
end

return OptionSections
