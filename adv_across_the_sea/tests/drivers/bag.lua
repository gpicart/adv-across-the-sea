-- One bag and sixteen badges: both regions' key items at once and kept in
-- the save, Kanto's used in both regions, and what the badges of each region
-- let the player do.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/bag.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local FLUTE, BICYCLE, FAME_CHECKER, TEACHY_TV, MACH_BIKE = 350, 360, 363, 366, 259
local KEYS, CONTAINERS = "KEY_ITEMS", { [364] = true, [365] = true }
local CASCADE, STONE = 0x2821, 0x867

local function engine(name) return require("src." .. name) end
local function use(id)
  local session = Kit.session()
  return engine("core.game3.item_use").useField(session, session.bag, id)
end
local function pocket(name) return Kit.session().bag.pockets[name] end

-- Every item of every pocket, as if both games had been played to the end.
local function fill()
  local items, bag, lost = engine("core.game3.items_data"), Kit.session().bag, {}
  for id = 1, 376 do
    local info = items.info(id)
    local real = info and not info.name:find("?", 1, true) and not CONTAINERS[id]
    if real and info.pocket ~= "ITEMS" and not M.Bag.add(bag, id, 1) then lost[#lost + 1] = info.name end
  end
  equal(table.concat(lost, " "), "", "everything but plain items fits, " .. #pocket(KEYS) .. " key items")
  local before = #pocket(KEYS)
  Kit.saveAndContinue()
  equal(#pocket(KEYS), before, "and is there after CONTINUE")
end

local function shownBag()
  local menu = engine("ui.game3.bag_menu")
  menu.show(Kit.session(), Kit.session().bag, {})
  U.wait(60)
  for _ = 1, 4 do Kit.tap("right", 40) end
  for _ = 1, #pocket(KEYS) do Kit.tap("down", 4) end
  Kit.shot("bag-1-keys")
  equal(menu.currentPocket(), KEYS, "the bag shows them")
  Kit.press("b", function() return not menu.open end)
  U.wait(40)
end

local function riding(where)
  for _, id in ipairs({ BICYCLE, MACH_BIKE }) do
    local ok, kind = use(id)
    check(ok and kind == "bike" and M.Player.biking, where .. ": item " .. id .. " is ridden")
    if id == BICYCLE then
      check(Kit.step("left") or Kit.step("right"), "and moves")
      Kit.shot("bag-2-bicycle-" .. where)
    end
    use(id)
    check(not M.Player.biking, "and got off")
  end
end

local function flute(where)
  local mon = { species = 25, status = "SLP", hp = 10 }
  local session = Kit.session()
  local party = session.party
  session.party = { mon }
  local ok, kind = use(FLUTE)
  check(ok and kind == "flute" and mon.status ~= "SLP", where .. ": the POKe FLUTE wakes the team")
  session.party = party
  check(engine("core.game3.battle.items").isBattleUsable(FLUTE), "and can be played in battle")
end

local function screens(where)
  check(use(FAME_CHECKER), where .. ": the FAME CHECKER opens")
  U.wait(90)
  Kit.shot("bag-3-fame-" .. where)
  Kit.press("b", function() return not M.Stack.top() end, 20)
  U.wait(60)
  check(use(TEACHY_TV), where .. ": the TEACHY TV opens")
  U.wait(120)
  Kit.shot("bag-4-tv-" .. where)
  Kit.press("b", function() return not M.Stack.top() end, 30)
  check(not M.Stack.top(), "and closes")
  U.wait(60)
end

local function badges(where, cut)
  local moves = engine("core.game3.field_moves")
  equal(moves.hasBadge({ store = M.Space.store }, "CUT"), cut, where .. ": Cut may be used")
end

local function kanto()
  fill()
  Kit.go("FR_VIRIDIAN_CITY", 26, 27)
  shownBag()
  riding("kanto")
  flute("kanto")
  Kit.setFlag(CASCADE)
  badges("kanto", true)
  screens("kanto")
end

local function hoenn()
  Kit.go("EM_OLDALE_TOWN", 6, 17)
  riding("hoenn")
  flute("hoenn")
  badges("hoenn with Kanto's badge", false)
  Kit.setFlag(STONE)
  badges("hoenn with its own", true)
  equal(M.Flags.countBadges(M.Space.store), 2, "both count")
  screens("hoenn")
end

return Kit.run("bag", { kanto, hoenn })
