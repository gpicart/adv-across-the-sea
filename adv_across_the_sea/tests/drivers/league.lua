-- The end of Kanto's story inside Emerald: the Hall of Fame, the walk out
-- of the Plateau, the whole credits, and the game that goes on in Pallet
-- Town, with Hoenn's League still to be won.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/league.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local KANTO_CLEAR, HOENN_CLEAR = 0x282C, 0x864
local PLATEAU_SCENE, HOENN_VAR = 0x24085, 0x4085
local Hall, Credits

local function prepare()
  Hall, Credits = require("src.ui.game3.hall_of_fame"), require("src.ui.game3.credits")
  for _, mon in ipairs({ { 6, 62 }, { 25, 58 }, { 131, 57 } }) do M.Party.giveMon(Kit.session(), mon[1], mon[2]) end
end

local function rowsOfPc()
  local rows, pc = {}, { _session = Kit.session() }
  for _, row in ipairs(require("src.ui.game3.rse.player_pc").rootEntries(pc)) do rows[#rows + 1] = row.id end
  return table.concat(rows, " ")
end

local function hall()
  equal(rowsOfPc(), "storage player quit", "the PC before the League")
  Kit.go("FR_POKEMON_LEAGUE_HALL_OF_FAME", 5, 12, "up")
  check(Kit.press("a", function() return Hall.isOpen() end, 400), "OAK leads to the Hall of Fame")
  Kit.waitFor(function() return Hall.phase() == "hold" end, 1500)
  Kit.shot("league-1-hall")
  Kit.waitFor(function() return Hall.phase() == "exitwait" end, 6000)
  Kit.shot("league-2-card")
  check(Kit.flag(KANTO_CLEAR) or Kit.session().flags[KANTO_CLEAR], "Kanto's League is won")
  check(not Kit.flag(HOENN_CLEAR) and not Kit.session().flags[HOENN_CLEAR], "and Hoenn's is not")
end

local function credits()
  local before = M.Space.store.vars[HOENN_VAR]
  local seen = {}
  Kit.press("a", function() return not Hall.isOpen() end)
  equal(M.Map.current, "FR_INDIGO_PLATEAU_EXTERIOR", "the walk out of the Plateau")
  equal(M.Space.store.vars[HOENN_VAR], before, "without touching Hoenn's variable")
  equal(M.Flags.getVar(M.Space.store, nil, PLATEAU_SCENE), 1, "but Kanto's")
  if not check(Kit.waitFor(function() return Credits.isOpen() end, 6000), "leads to the credits") then return end
  local shots, last, frame = 0, nil, 0
  Kit.waitFor(function()
    local state = Credits.state()
    if M.Map.current ~= last then last = M.Map.current; seen[#seen + 1] = last; frame = 0 end
    frame = frame + 1
    if state and frame == 400 and shots < 6 then shots = shots + 1; Kit.shot("league-3-credits-" .. shots) end
    return Kit.game.phase == "boot"
  end, 40000)
  print("[league]", "maps of the credits: " .. table.concat(seen, " "))
  check(#seen >= 1 and not table.concat(seen, " "):find("EM_"), "all of them Kanto's")
  check(Kit.game.phase == "boot", "to their end, and the title screen")
end

local function goingOn()
  Kit.atTitle()
  Kit.enter({ action = "continue" })
  check(M.Map.current:find("FR_PALLET_TOWN") or M.Map.current:find("FR_PLAYERS_HOUSE"),
    "the game goes on at home: " .. Kit.where())
  check(Kit.flag(KANTO_CLEAR) and not Kit.flag(HOENN_CLEAR), "with Kanto's League won, and only it")
  equal(rowsOfPc(), "storage player hall quit", "and the Hall of Fame in the PC")
  U.wait(120)
  Kit.shot("league-4-home")
  check(Kit.wasSaid("OAK"), "OAK comes to talk about the next journey")
  check(Kit.finish("a") and Kit.step("left"), "and then the player walks: " .. Kit.where())
end

return Kit.run("league", { prepare, hall, credits, goingOn })
