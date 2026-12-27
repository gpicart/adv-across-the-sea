-- ITEM > GIVE from the team without the game: A in the bag gives the item to
-- who was chosen, and the team is back.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local TeamGive = Kit.module("TeamGive")

local kind, log, answer
local function note(what) log[#log + 1] = what end
local party = { open = true, cursor = 2, mode = "item_action" }
function party.showMessage(text, done)
  note("says " .. text)
  done()
end
function party.showYesNo(text, done)
  note("asks " .. text)
  done(answer)
end
local menu = { cursor = 1, _session = {}, _bag = {} }
function menu.list() return { { id = 139 } } end
function menu.close()
  note("bag closes")
  party.cursor = 1
end
function menu.showMessage(text) note("bag says " .. text) end
local engine = {
  PartyMenu = party, BagMenu = menu, Kit = { playSe = function() end },
  BagSkin = { handleInput = function() note("engine") end },
  TextIR = { splitPages = function(text)
    local out = {}
    for page in text:gmatch("[^\f]+") do out[#out + 1] = page end
    return out
  end },
  ItemUse = {
    partyGiveSource = function() return {} end, checkGive = function() return kind, nil, "holds one\fswitch?" end,
    giveHeld = function(_, _, item, slot) return "gave " .. item .. " to " .. slot end,
    switchHeld = function(_, _, item, slot) return true, "switched " .. item .. " on " .. slot end,
  },
}
TeamGive.new(engine):install()

local function press(button, location, mode)
  log, menu._exit, menu._location, menu.mode, party.mode = {}, nil, location, mode or "list", "item_action"
  engine.BagSkin.handleInput({ wasPressed = function(_, key) return key == button end }, menu)
  if menu._exit then menu._exit.cb() end
  return table.concat(log, ", ")
end

kind = "give"
t.equal(press("a", "party"), "bag closes, says gave 139 to 2", "A gives it to who was chosen")
t.equal(party.mode .. party.cursor, "list2", "and the team is back, on them")
kind, answer = "switch", true
t.equal(press("a", "party"), "bag closes, says holds one, asks switch?, says switched 139 on 2", "one for another")
answer = false
t.equal(press("a", "party"), "bag closes, says holds one, asks switch?", "or not")
t.equal(party.mode, "list", "and the team is back too")
kind = "mail"
t.equal(press("a", "party"), "bag closes, says holds one\fswitch?", "MAIL has to be taken first")
kind = "cant_hold"
t.equal(press("a", "party"), "bag says holds one\fswitch?", "the bag says what cannot be held, and stays")
kind = "give"
t.equal(press("a", nil), "engine", "on the map the bag is as always")
t.equal(press("a", "shop"), "engine", "and in a shop")
t.equal(press("b", "party"), "engine", "B is the engine's")
t.equal(press("a", "party", "message"), "engine", "and so is a message")
menu.cursor = 2
t.equal(press("a", "party"), "engine", "and the way out")

t.finish()
