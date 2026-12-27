-- Who gives the RADIO in the regions with a game: PROF. OAK with the POKéDEX
-- and MR. STONE with the POKéNAV, whom nobody can go on without meeting.  It
-- is said inside the games' own scenes, right after what they give there; the
-- scene is found from the map by the flag it sets, never by where it is in a
-- ROM.  Johto's are in src/RadioStory.lua, and whoever was past them already
-- gets a call (src/CallList.lua).  `alone`: what is said in place of `gives`
-- while Johto is closed.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")
local StarterScripts = require(folder .. "StarterScripts")

local RadioGivers = {}

local say, join, MESSAGE = ScriptRows.say, ScriptRows.join, ScriptRows.MESSAGE
local SET, FANFARE = 1, 370 -- MUS_OBTAIN_ITEM
-- What a scene still writes down after its flag, before anybody goes on
-- talking.
local WRITES = { setflag = true, setvar = true, special = true }

RadioGivers.LIST = {
  { id = "kanto", map = "FR_OAKS_LAB", flag = "FLAG_SYS_POKEDEX_GET",
    gives = "OAK: And one more thing! In JOHTO I\ntalk on the RADIO with a girl, MARY.\\p"
      .. "Everybody should have one of these.\nI've put it in your POKéPAD.",
    alone = "OAK: And one more thing! I always had\nthis on when I looked for POKéMON.\\p"
      .. "Everybody should have a RADIO. I've\nput it in your POKéPAD.",
    after = "OAK: Each region has stations of its\nown. Turn it on wherever you are!",
    has = "OAK: Ah, you have a RADIO already!\nKANTO has its own stations, too.\\p"
      .. "Turn it on, and see what's on!" },
  { id = "hoenn", map = "EM_RUSTBORO_CITY_DEVON_CORP_3F", flag = "FLAG_SYS_POKENAV_GET",
    gives = "MR. STONE: And this is DEVON's newest\none. We finished it this morning!\\p"
      .. "It's a RADIO, and it fits in your\nPOKéPAD.",
    after = "MR. STONE: Each region has stations of\nits own. Turn it on wherever you are!",
    has = "MR. STONE: But you have a RADIO! A\ngood one, too. Is it one of ours?\\p"
      .. "HOENN has its own stations. Turn it\non, and see what's on!" },
}
RadioGivers.GOT = "{PLAYER} received the RADIO!"

-- The scripts of a row, by name, and its texts.  `hasJohto`: whether it is
-- open.
function RadioGivers.scripts(row, given, hasJohto)
  local key = "radio:" .. row.id
  local gives = not hasJohto and row.alone or row.gives
  local texts = { [key .. ":gives"] = gives, [key .. ":got"] = RadioGivers.GOT, [key .. ":after"] = row.after,
    [key .. ":has"] = row.has }
  local scripts = {
    [key] = join({ op = "checkflag", flag = given, [1] = given },
      { op = "goto_if", cond = SET, target = key .. ":held", [1] = SET, [2] = key .. ":held" },
      { say(key .. ":gives", MESSAGE) }, { op = "playfanfare", [1] = FANFARE }, { say(key .. ":got", MESSAGE) },
      { op = "waitfanfare" }, { op = "setflag", flag = given, [1] = given }, { say(key .. ":after", MESSAGE) },
      { op = "return" }),
    [key .. ":held"] = join({ say(key .. ":has", MESSAGE) }, { op = "return" }),
  }
  return key, scripts, texts
end

-- Has `key` called in the scenes of `map` that set `flag`; how many there are.
function RadioGivers.insert(bundle, map, flag, key)
  local count = 0
  for name in pairs(StarterScripts.reached(bundle, map)) do
    local rows = bundle.scripts[name]
    for i, row in ipairs(rows) do
      if row.op == "setflag" and row[1] == flag then
        local at = i + 1
        while rows[at] and WRITES[rows[at].op] do at = at + 1 end
        table.insert(rows, at, { op = "call", target = key, [1] = key })
        count = count + 1
        break
      end
    end
  end
  return count
end

-- `given`: the number of the flag that says the player has one; `numbers`:
-- src/RegionNumbers.lua's of Kanto, whose scripts have flags of its own.
function RadioGivers.install(engine, bundle, given, numbers, hasJohto)
  local flagOf = { hoenn = function(name) return numbers.to.flags.byName[name] end,
    kanto = function(name) return numbers:flag(numbers.from.flags.byName[name]) end }
  for _, row in ipairs(RadioGivers.LIST) do
    local key, scripts, texts = RadioGivers.scripts(row, given, hasJohto)
    if RadioGivers.insert(bundle, row.map, flagOf[row.id](row.flag), key) == 0 then
      error("nobody gives the RADIO in " .. row.id, 0)
    end
    for name, rows in pairs(scripts) do rawset(bundle.scripts, name, rows) end
    for name, words in pairs(texts) do bundle.text[name] = engine.TextIR.fromAscii(words) end
  end
end

return RadioGivers
