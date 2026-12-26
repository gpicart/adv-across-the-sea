-- Hoenn's days, for TODAY (src/TodayBook.lua): what Emerald does by its clock.
-- Each one is there from the first visit to the town beside it.
local TodayHoenn = {}

-- Who gives a BERRY a day: the flag that says today's was given, the town
-- after which the player knows of them, where they are, and the flag that is
-- set while they are not there.
TodayHoenn.BERRIES = {
  { flag = "FLAG_DAILY_FLOWER_SHOP_RECEIVED_BERRY", town = "RUSTBORO_CITY", hint = "Ask at Route 104's FLOWER SHOP." },
  { flag = "FLAG_DAILY_ROUTE_111_RECEIVED_BERRY", town = "FALLARBOR_TOWN", hint = "Ask the girl on Route 111." },
  { flag = "FLAG_DAILY_ROUTE_114_RECEIVED_BERRY", town = "FALLARBOR_TOWN", hint = "Ask the man on Route 114." },
  { flag = "FLAG_DAILY_ROUTE_120_RECEIVED_BERRY", town = "FORTREE_CITY", hint = "Ask the girl on Route 120." },
  { flag = "FLAG_DAILY_LILYCOVE_RECEIVED_BERRY", town = "LILYCOVE_CITY", hint = "Ask in LILYCOVE CITY." },
  { flag = "FLAG_DAILY_CONTEST_LOBBY_RECEIVED_BERRY", town = "LILYCOVE_CITY",
    away = "FLAG_HIDE_LILYCOVE_CONTEST_HALL_BLEND_MASTER_REPLACEMENT", hint = "Ask in LILYCOVE's CONTEST HALL." },
  { flag = "FLAG_DAILY_BERRY_MASTER_RECEIVED_BERRY", town = "LILYCOVE_CITY",
    hint = "Ask Route 123's BERRY MASTER." },
  { flag = "FLAG_DAILY_BERRY_MASTERS_WIFE", town = "LILYCOVE_CITY", hint = "Ask the BERRY MASTER's wife." },
  { flag = "FLAG_DAILY_SOOTOPOLIS_RECEIVED_BERRY", town = "SOOTOPOLIS_CITY", hint = "Ask KIRI in SOOTOPOLIS CITY." },
}

-- What the television tells of, by the engine's name for it.
TodayHoenn.NEWS = {
  { kind = "POKENEWS_SLATEPORT", name = "ENERGY GURU", status = "Half price", hint = "In SLATEPORT's market." },
  { kind = "POKENEWS_GAME_CORNER", name = "GAME CORNER", status = "Lucky day", hint = "In MAUVILLE CITY." },
  { kind = "POKENEWS_LILYCOVE", name = "ROOFTOP SALE", status = "On now", hint = "On the roof of LILYCOVE's store." },
  { kind = "POKENEWS_BLENDMASTER", name = "BLEND MASTER", status = "On now", hint = "In LILYCOVE's CONTEST HALL." },
}

local HOURS = 24

local function been(rse, town)
  return function() return rse.flag("FLAG_VISITED_" .. town) == true end
end

local function lottery(rse)
  return { region = "hoenn", name = "POKéMON LOTTERY", icon = "ticket", hint = "In LILYCOVE's DEPARTMENT STORE.",
    known = been(rse, "LILYCOVE_CITY"),
    state = function()
      if rse.flag("FLAG_DAILY_PICKED_LOTO_TICKET") then return { status = "Done", done = true } end
      return { status = "One ticket" }
    end }
end

local function canGive(rse, row)
  return been(rse, row.town)() and not rse.flag(row.flag) and not (row.away and rse.flag(row.away))
end

local function berries(rse)
  local function known()
    for _, row in ipairs(TodayHoenn.BERRIES) do
      if been(rse, row.town)() then return true end
    end
    return false
  end
  local function state()
    local count, first = 0, nil
    for _, row in ipairs(TodayHoenn.BERRIES) do
      if canGive(rse, row) then count, first = count + 1, first or row end
    end
    if not first then return { status = "Done", done = true } end
    return { status = count .. " left", hint = first.hint }
  end
  return { region = "hoenn", name = "FREE BERRIES", icon = "berries", hint = "Some people give one every day.",
    known = known, state = state }
end

-- The hour the tide turns, after `hour`.
function TodayHoenn.turn(tides, hour)
  for ahead = 1, HOURS do
    local at = (hour + ahead) % HOURS
    if tides[at] ~= tides[hour] then return at end
  end
end

-- 1 on the engine's table is high tide.
local function tide(engine, session)
  local tides = engine.FieldNatives.SHOAL_TIDE
  return { region = "hoenn", name = "SHOAL CAVE", icon = "wave", hint = "By Route 125. The tide turns.",
    known = been(engine.Rse, "MOSSDEEP_CITY"),
    state = function()
      local hour = engine.Rtc.calcLocalTime(session()).hours % HOURS
      return { status = tides[hour] == 1 and "High tide" or "Low tide",
        hint = ("By Route 125. It turns at %d:00."):format(TodayHoenn.turn(tides, hour)) }
    end }
end

local function outbreak(engine, session)
  return { region = "hoenn", name = "OUTBREAK", icon = "grass", news = true,
    state = function()
      local found = (session() or {}).outbreak
      if not found or not found.map then return nil end
      local species = engine.Pokemon.name(found.species)
      local where = found.map:gsub("^EM_ROUTE_?(%d+)$", "Route %1")
      return { status = where, hint = ("Many wild %s on %s."):format(species, where) }
    end }
end

local function mirage(engine)
  return { region = "hoenn", name = "MIRAGE ISLAND", icon = "island", news = true,
    hint = "Off Route 130, for today only.", known = been(engine.Rse, "PACIFIDLOG_TOWN"),
    state = function() return engine.FieldNatives.isMirageIslandPresent() and { status = "In sight!" } or nil end }
end

local function onTelevision(engine, row, session)
  local tv = engine.Tv
  return { region = "hoenn", name = row.name, icon = "tag", hint = row.hint, news = true,
    state = function()
      for _, entry in pairs((session() or {}).pokeNews or {}) do
        local isActive = entry.state == tv.POKENEWS_STATE_ACTIVE
        if isActive and entry.kind == tv[row.kind] then return { status = row.status } end
      end
    end }
end

function TodayHoenn.addTo(book, engine)
  local session = engine.Runtime.getSession
  book:add(outbreak(engine, session))
  book:add(mirage(engine))
  for _, row in ipairs(TodayHoenn.NEWS) do book:add(onTelevision(engine, row, session)) end
  book:add(tide(engine, session))
  book:add(lottery(engine.Rse))
  book:add(berries(engine.Rse))
end

return TodayHoenn
