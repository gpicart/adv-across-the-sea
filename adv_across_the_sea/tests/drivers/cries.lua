-- Every POKéMON of the maps cries when it is spoken to.  First all the
-- scripts of the three regions are read, each way they can go: none may say
-- something without a cry.  Then some of them are spoken to.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/cries.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal
local WEAK = 11 -- CRY_MODE_

-- Dolls, BILL as a CLEFAIRY, and those not yet seen for what they are.
local QUIET_MAPS = { FR_FOUR_ISLAND_LORELEIS_HOUSE = true, FR_SAFFRON_CITY_COPYCATS_HOUSE_2F = true,
  FR_ROUTE_25_SEA_COTTAGE = true }
local HIDDEN = { KECLEON = true, SNORLAX = true, SUDOWOODO = true }
local TALKS = 143 -- MEOWTH of JESSIE and JAMES speaks as people do (src/RocketTrio.lua)
local ENDS = { ["end"] = true, gotostd = true }

local function src(name) return require("mods.adv_across_the_sea.src." .. name) end

local function speciesNamed(name)
  local byName = M.Constants.of("emerald").species.byName
  name = name:gsub("^OBJ_EVENT_GFX_", ""):gsub("_%d$", ""):upper()
  if name == "REDGYARADOS" then name = "GYARADOS" end
  return byName["SPECIES_" .. name] and name
end

-- The name of each picture that is a POKéMON's, by its number.
local function pokemonPictures()
  local out, kanto, johto = {}, src("Regions")[1], src("Johto")
  local function add(names, first)
    for name, id in pairs(names) do out[first + id] = speciesNamed(name) or out[first + id] end
  end
  add(M.Constants.of("emerald").event_objects.byName, 0)
  add(M.Constants.of("firered").event_objects.byName, kanto.sprites)
  for i, name in ipairs(johto.drawn.order) do
    out[johto.sprites + i] = speciesNamed(name)
  end
  return out
end

-- Goes every way of a script; `found.silent` when one says something and ends
-- without a cry, `found.cries` when any has it.
local function follow(scripts, key, found)
  local seen = {}
  local go
  local function after(back, cried, said)
    if #back == 0 then found.silent = found.silent or said and not cried return end
    local rest = { unpack(back, 1, #back - 1) }
    go(back[#back][1], back[#back][2], rest, cried, said)
  end
  local function called(row, script, at, back, cried, said)
    local deeper = { unpack(back) }
    deeper[#deeper + 1] = { script, at + 1 }
    go(row.target, 1, deeper, cried, said)
  end
  function go(script, at, back, cried, said)
    local rows = scripts[script] or {}
    for i = at, #rows do
      local row, mark = rows[i], table.concat({ script, i, tostring(cried), tostring(said), #back }, " ")
      if seen[mark] then return end
      seen[mark] = true
      if row.op == "playmoncry" then cried, found.cries = true, true end
      said = said or row.op == "message" or row.op == "loadword"
      if ENDS[row.op] then return after({}, cried, said) end
      if row.op == "return" then return after(back, cried, said) end
      if row.op == "goto" then return go(row.target, 1, back, cried, said) end
      if row.op == "goto_if" then go(row.target, 1, back, cried, said) end
      if row.op == "call" then return called(row, script, i, back, cried, said) end
      if row.op == "call_if" then called(row, script, i, back, cried, said) end
    end
  end
  go(key, 1, {}, false, false)
  return found
end

local function audit()
  local bundle, pictures, count, silent = M.Space.ensureBundle(), pokemonPictures(), {}, {}
  for map, events in pairs(bundle.events) do
    for _, one in ipairs(QUIET_MAPS[map] and {} or events.objects or {}) do
      local name = one.localId ~= TALKS and pictures[one.graphicsId]
      local found = name and one.scriptKey and follow(bundle.scripts, one.scriptKey, {})
      if found then
        local region = map:sub(1, 2)
        count[region] = (count[region] or 0) + 1
        if found.silent and not HIDDEN[name] then silent[#silent + 1] = map .. ":" .. one.localId .. " " .. name end
      end
    end
  end
  table.sort(silent)
  equal(table.concat(silent, ", "), "", "POKéMON that say something without their cry")
  for _, region in ipairs({ "FR", "EM", Kit.hasJohto() and "JO" or nil }) do
    check((count[region] or 0) > 20, region .. ": " .. tostring(count[region]) .. " POKéMON read")
  end
end

-- The map, the number of who if there are several, the species and how it
-- cries; `mute`: it says nothing else.
local SPOKEN = {
  { "FR_CERULEAN_CITY", 5, "SLOWBRO", 0 }, { "FR_PEWTER_CITY_POKEMON_CENTER_1F", 1, "JIGGLYPUFF", 0 },
  { "EM_MT_CHIMNEY", 11, "POOCHYENA", 0 }, { "EM_MT_CHIMNEY", 12, "POOCHYENA", 0 },
  { "FR_FOUR_ISLAND", 5, "PSYDUCK", 0, mute = true }, { "EM_ROUTE117", 7, "PIKACHU", 0, mute = true },
}
local IN_JOHTO = {
  { "JO_LIGHTHOUSE_6F", 2, "AMPHAROS", WEAK }, { "JO_LIGHTHOUSE_6F", 2, "AMPHAROS", 0, AMPHY = 2 },
  { "JO_NATIONAL_PARK", nil, "MEOWTH", 0 }, { "JO_ROUTE_34", nil, "PSYDUCK", 0 },
  { "JO_AZALEA_TOWN", nil, "SLOWPOKE", 0 }, { "JO_ROUTE_30", nil, "RATTATA", 0 },
}

local function whoIs(map, number, species, pictures)
  for _, one in ipairs(M.Space.bundle.events[map].objects) do
    if one.localId == number or not number and pictures[one.graphicsId] == species then return one end
  end
end

-- Whom `row` names is spoken to; `cries` is written by `speak`.
local function speakTo(row, cries, pictures)
  local map, one = row[1], whoIs(row[1], row[2], row[3], pictures)
  Kit.go(map, one.x, one.y + 1, "up")
  if row.AMPHY then
    M.Flags.setVar(M.Space.store, nil, src("Johto").vars + src("Johto").story.vars.AMPHY, row.AMPHY)
  end
  Kit.finish()
  for i = #cries, 1, -1 do cries[i] = nil end
  Kit.said = {}
  M.Space.startScript(one.scriptKey, one.localId)
  Kit.waitFor(function() return #Kit.said > 0 or row.mute and #cries > 0 end, 300)
  local number = M.Constants.of("emerald").species.byName["SPECIES_" .. row[3]]
  equal(table.concat(cries, ", "), number .. " " .. row[4], map .. ": " .. row[3] .. " cries once")
  if not row.mute then check(#Kit.said > 0, map .. ": and says " .. tostring(Kit.said[1]):gsub("%s+", " ")) end
  check(Kit.finish(), map .. ": and the player can walk")
end

local function speak(rows)
  local audio, cries, pictures = require("src.core.game3.audio"), {}, pokemonPictures()
  local own = audio.playCry
  audio.playCry = function(species, mode, ...)
    cries[#cries + 1] = species .. " " .. tostring(mode)
    return own(species, mode, ...)
  end
  for _, row in ipairs(rows) do speakTo(row, cries, pictures) end
  audio.playCry = own
end

return Kit.run("cries", { audit, function() speak(SPOKEN) end, Kit.inJohto(function() speak(IN_JOHTO) end) })
