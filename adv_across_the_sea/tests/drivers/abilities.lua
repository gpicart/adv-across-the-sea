-- Advance Items' ABILITY CAP and ABILITYPATCH in the POKéPAD: used from the
-- BAG on the team, the summary with the hidden ability, the PC, a save and a
-- battle; in Kanto and, where it is open, in Johto.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh \
--     adv_across_the_sea/tests/drivers/abilities.lua <adv-moves>/adv_items
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local CAPSULE, PATCH = 745, 746
local RATTATA, NIDOKING = 19, 34
local RUN_AWAY, GUTS, POISON_POINT, SHEER_FORCE = 50, 62, 38, 1001

local function bag() return require("src.ui.game3.bag_menu") end
local function party() return require("src.ui.game3.party_menu") end
local function menu() return require("src.ui.game3.summary_menu") end
local function out(mon) return Kit.game.mods.exports.adv_items.abilities.of(mon) end
local function left(item) return M.Bag.get(Kit.session().bag, item) or 0 end

local function team()
  local exports = Kit.game.mods.exports
  check(exports.adv_items and exports.adv_across_the_sea, "both mods are there")
  local session = Kit.session()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  M.Party.giveMon(session, NIDOKING, 40)
  M.Party.giveMon(session, RATTATA, 20)
  M.Party.giveMon(session, 303, 20)
  session.party[2].ability, session.party[2].abilityId = RUN_AWAY, RUN_AWAY
  M.Bag.add(session.bag, CAPSULE, 2)
  M.Bag.add(session.bag, PATCH, 2)
end

-- The item from the BAG until the team is asked.
local function use(item, name)
  bag().show(Kit.session().bag, { session = Kit.session(), pocket = "ITEMS" })
  U.wait(30)
  Kit.press("up", function() return bag().cursor == 1 end, 40)
  Kit.press("down", function()
    local row = bag().list()[bag().cursor]
    return row and require("src.core.game3.items_data").toNumericId(row.id) == item
  end, 40)
  Kit.shot(name .. "-bag")
  Kit.tap("a", 20)
  Kit.tap("a", 60)
  check(party().isOpen() and party().mode == "use", name .. ": the team is asked")
  Kit.shot(name .. "-team")
end

local function choose(place, name)
  Kit.press("down", function() return party().cursor == place end, 8)
  Kit.tap("a", 30)
  if name then Kit.shot(name) end
end

local function leave()
  Kit.press("b", function() return not Kit.busy() and not M.Stack.busy() end, 20)
end

local function items()
  local mons = Kit.session().party
  use(PATCH, "patch")
  choose(3)
  equal(party().mode, "message", "SHEDINJA has none")
  Kit.tap("a", 20)
  choose(1, "patch-ask")
  equal(party().mode, "yesno", "it asks first")
  Kit.tap("a", 30)
  Kit.shot("patch-done")
  equal(out(mons[1]) .. " " .. left(PATCH), SHEER_FORCE .. " 1", "NIDOKING has its hidden one")
  leave()
  use(CAPSULE, "capsule")
  choose(2, "capsule-ask")
  Kit.tap("a", 30)
  equal(out(mons[2]) .. " " .. left(CAPSULE), GUTS .. " 1", "RATTATA has the other")
  leave()
end

local function summary(name)
  menu().openMenu(Kit.session().party, 1, { session = Kit.session() })
  U.wait(90)
  Kit.shot(name)
  Kit.tap("b", 30)
  check(not menu().isOpen(), "B closes the summary")
end

local function says()
  local facts = require("mods.adv_across_the_sea.src.SummaryFacts").new({ Pokemon = require("src.core.game3.pokemon"),
    SummaryData = require("src.core.game3.summary_data"), abilityOut = out })
  equal(facts:abilityOf(Kit.session().party[1]).name, "SHEER FORCE", "the summary says")
  summary("summary-hidden")
end

local function kept()
  local Storage = require("src.core.game3.storage")
  Storage.deposit(Kit.session(), 1, 1, 1)
  Storage.withdraw(Kit.session(), 1, 1)
  local mons = Kit.session().party
  table.insert(mons, 1, table.remove(mons))
  equal(out(mons[1]), SHEER_FORCE, "the PC keeps it")
  Kit.saveAndContinue()
  local mon = Kit.session().party[1]
  equal(out(mon) .. " " .. mon.ability, SHEER_FORCE .. " " .. POISON_POINT, "and the save")
end

local function battle()
  local Bridge, Battle = require("src.core.game3.battle_bridge"), require("src.core.game3.battle")
  local Trainers, foe = require("src.core.game3.scripting.trainers"), nil
  for id = 1, 800 do
    foe = Trainers.foeFromId(id)
    if foe and foe.party and #foe.party > 0 then break end
  end
  assert(Bridge.start(nil, Kit.game, foe, { headless = true, autoFight = false, fade = false }))
  equal(Battle._adapter:abilityOf(Battle.getState().player), "SHEER_FORCE", "in battle it has")
  Bridge.finishPending("win")
  U.wait(60)
  equal(Kit.session().party[1].ability, POISON_POINT, "and after it the game's own field has")
end

local function johto()
  if not Kit.hasJohto() then return end
  Kit.go("JO_VIOLET_CENTER", 5, 6)
  Kit.finish()
  battle()
  summary("summary-johto")
end

return Kit.run("abilities", { team, items, says, kept, battle, johto })
