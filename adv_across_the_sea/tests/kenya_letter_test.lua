-- KENYA's letter as the engine's own MAIL: who carries it, who gets another
-- one, and whom it is taken from.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local KenyaLetter = Kit.module("KenyaLetter")
local _, emerald = Kit.constants()
package.loaded["src.core.game3.profile"] = { forSession = function() return {} end }
local Mail = require("src.core.game3.mail")

local PIDGEY, SPEAROW, POTION = 16, 21, 13
local RESULT = 0x800D
local session, vars = nil, {}
local engine = {
  Mail = Mail, Space = {}, Runtime = { getSession = function() return session end },
  Flags = { setVar = function(_, _, var, value) vars[var] = value end },
  GameVersion = { get = function() return "emerald" end }, Constants = { of = function() return emerald end },
  Pokemon = { displayName = function(mon) return mon.nickname or "MON" .. mon.species end },
}
local specials = KenyaLetter.new(engine):handlers()

local function ask(name)
  local ctx = { stringVars = {} }
  specials[name](ctx)
  return vars[RESULT], ctx.stringVars[1]
end

local function team(...) session = { name = "ETHAN", trainerId = 7, party = { ... } } end
local function letterOf(mon) return Mail.get(session, mon.mail) end

-- As it is given.
local kenya = { species = SPEAROW, nickname = "" }
team({ species = PIDGEY }, kenya)
t.equal(ask("kenyaRoom"), 1, "there is room on a team of two")
specials.kenyaComes({})
t.equal(kenya.nickname, "KENYA", "it has its name")
t.check(Mail.monHasMail(kenya), "and holds MAIL")
t.equal(letterOf(kenya).playerName, "RANDY", "that the officer wrote")
t.equal(#letterOf(kenya).words, Mail.MAIL_WORDS_COUNT, "with all its words")
t.equal(ask("kenyaLetter"), KenyaLetter.CARRIED, "he sees that it is there")
session.mail = Mail.restore(Mail.export(session))
t.equal(ask("kenyaLetter"), KenyaLetter.CARRIED, "also after the game is saved and loaded")
t.equal(ask("kenyaRead"), 1, "his friend takes it")
t.check(not Mail.monHasMail(kenya) and kenya.item == 0, "and KENYA has free hands")
t.equal(ask("kenyaRead"), 0, "once")

-- When it is not there.
local answer, who = ask("kenyaLetter")
t.equal(answer, KenyaLetter.WRITTEN, "he writes it again")
t.equal(who, "KENYA", "for the SPEAROW, though it is not the first")
team({ species = SPEAROW, isEgg = true }, { species = SPEAROW, item = POTION }, { species = PIDGEY })
t.equal(select(2, ask("kenyaLetter")), "MON16", "or for whoever has free hands")
team({ species = PIDGEY, item = POTION }, { species = SPEAROW, isEgg = true })
t.equal(ask("kenyaLetter"), KenyaLetter.NOBODY, "and nobody loses what they hold")
t.equal(session.party[1].item, POTION, "which stays")

-- Another letter is not this one.
local pidgey = { species = PIDGEY }
team(pidgey)
Mail.giveMailToMon(session, pidgey, 125)
t.equal(ask("kenyaRead"), 0, "the player's own MAIL is not taken")
t.check(Mail.monHasMail(pidgey), "and stays where it was")

team({}, {}, {}, {}, {}, {})
t.equal(ask("kenyaRoom"), 0, "a team of six has no room")
t.finish()
