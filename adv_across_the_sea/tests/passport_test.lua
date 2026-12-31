-- The passport: what it remembers, what it says, and which card it takes the
-- place of.  On stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PassLog, Passport = Kit.module("PassLog"), Kit.module("Passport")

local kept, inKanto = {}, true
local save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
local row = { region = Kit.kanto(), here = function() return inKanto end }
local session = { playTimeHours = 24, playTimeMinutes = 5, dex = {}, party = { "MEW" } }
local other = { name = "FRIEND" }
local shown, started, landed = 0, 0, 0
local card = {
  show = function(opts) shown = shown + 1; opts.card.open = true end,
  update = function() end, draw = function() return "Emerald's" end, close = function() return "closed" end,
}
local gathered = {
  playerName = "BRENDAN", trainerId = 77, money = 3000, playTimeHours = 24, playTimeMinutes = 5, hasPokedex = true,
  caughtMonsCount = 12, pokemonTrades = 3, linkBattleWins = 2, linkBattleLosses = 1, badges = { true },
}
card._card = gathered
local engine = {
  HallOfFame = { start = function() started = started + 1 end }, TrainerCard = card, Space = { store = {} },
  Runtime = { getSession = function() return session end },
  Kit = { manifest = function() return { pics = { male = 71, female = 74 } } end,
    rgbaImage = function(path) return path end },
}

-- What it remembers.
local function here() return inKanto and "kanto" or "hoenn" end
local log, voyage = PassLog.new(engine, here, save), { land = function() landed = landed + 1 end }
log:install(voyage)
t.check(log:league("kanto") == nil and log:crossings() == 0, "nothing in a new game")
engine.HallOfFame.start({ session = session, dontSave = true })
t.equal(log:league("kanto"), nil, "looking at the Hall of Fame is not winning")
engine.HallOfFame.start({ session = session })
t.equal(log:league("kanto"), "24:05", "when Kanto's League was won")
session.playTimeHours = 60
engine.HallOfFame.start({ session = session })
t.equal(log:league("kanto"), "24:05", "the first time stays")
inKanto = false
engine.HallOfFame.start({ session = session })
t.check(log:league("hoenn") == "60:05" and log:league("kanto") == "24:05", "and Hoenn's beside it")
t.equal(started, 4, "the Hall of Fame goes on")
voyage:land()
voyage:land()
t.check(log:crossings() == 2 and landed == 2, "each crossing counts")

-- What it says.
local drawn
local pages = { new = function() return { draw = function(_, side) drawn = side end } end }
local own = { log = log, badges = { held = function() return { true, true } end },
  dex = { isComplete = function(_, of) return of == row end } }
local passport = Passport.new(engine, { row }, own, pages)
passport.shown, passport.pages = { { id = "kanto", name = "KANTO", row = row }, { id = "hoenn", name = "HOENN" } },
  pages.new()
passport:install()
local facts = passport:gather(gathered, session)
t.equal(facts.id, "00077", "the ID has five figures")
t.equal(facts.time, "24:05", "the time")
t.equal(facts.picture, "data/generated/gba/trainers/front/71.rgba", "the picture")
t.check(facts.regions[1].badges[2] and facts.regions[1].league == "24:05" and facts.regions[1].dex, "Kanto's page")
t.check(facts.regions[2].badges[1] and not facts.regions[2].badges[2] and not facts.regions[2].dex, "Hoenn's page")
t.equal(facts.journey[1][2] .. facts.journey[2][2] .. facts.journey[3][2] .. facts.journey[4][2], "23W2 L10",
  "crossings, trades, link and Battle Points")

-- Johto, once it is open: read from no game, with a story of its own.
local JohtoBadges = Kit.module("JohtoBadges")
passport.shown[3] = { id = "johto", name = "JOHTO", chart = row,
  own = { dex = 251, hasBadge = function(number) return number == 8 end } }
kept.leagues.johto = "80:00"
local third = passport:gather(gathered, session).regions[3]
t.check(third.badges[8] and not third.badges[1] and third.league == "80:00" and third.dex, "Johto's page")
passport.shown[3] = nil
t.equal(#JohtoBadges.LIST, 8, "its badges")
for _, badge in ipairs(JohtoBadges.LIST) do
  t.equal(#badge.rows, JohtoBadges.SIZE, badge.name .. " is whole")
  for y, line in ipairs(badge.rows) do
    t.equal(#line, JohtoBadges.SIZE, badge.name .. " " .. y)
    for letter in line:gmatch("[^.k]") do t.check(badge.colors[letter], badge.name .. " has its colour " .. letter) end
  end
end

-- Kanto's and Hoenn's: the games' greys, each part in its paint.
local BadgePaints = Kit.module("BadgePaints")
local GREYS = { 123 / 255, 181 / 255, 214 / 255, 1 }
for region, list in pairs(BadgePaints.LISTS) do
  t.equal(#list, 8, region .. "'s badges")
  for _, badge in ipairs(list) do
    local colors, count = {}, 0
    for y = 0, BadgePaints.SIZE - 1 do
      for x = 0, BadgePaints.SIZE - 1 do
        for _, grey in ipairs(GREYS) do
          local hex = BadgePaints.at(badge, x, y, grey)
          t.check(type(hex) == "string" and hex:match("^%x%x%x%x%x%x$"), ("%s at %d, %d"):format(badge.name, x, y))
          if not colors[hex] then colors[hex], count = true, count + 1 end
        end
      end
    end
    t.check(count >= 4, badge.name .. " has several colours")
  end
end
local mind = BadgePaints.LISTS.hoenn[7]
t.equal(BadgePaints.at(mind, 0, 0, nil), nil, "what is clear stays so")
t.check(BadgePaints.at(mind, 8, 6, nil), "but for the MIND BADGE's gem")
t.check(BadgePaints.at(mind, 4, 3, 1) ~= BadgePaints.at(mind, 4, 11, 1), "pink above and yellow below")
t.equal(BadgePaints.at(mind, 4, 3, 0), BadgePaints.at(mind, 4, 11, 0), "with the same line around")

gathered.hasPokedex = false
t.equal(passport:gather(gathered, session).caught, "-", "no Pokedex yet")

-- Which card it is.
card.side = "front"
card.show({ session = other, card = card })
t.equal(card.draw(), "Emerald's", "a friend's card is Emerald's")
card.show({ session = session, card = card })
card.draw()
t.equal(drawn, "front", "the player's is the passport")
t.check(card.close() == "closed" and passport.facts == nil, "and it closes")

-- The page that turns: from 0 to 1, whichever way it goes.
local function turning(side, phase, top)
  local along, back = Passport.turning(side, { phase = phase, top = top })
  return ("%.2f%s"):format(along, back and " back" or "")
end
t.equal(turning("front", "down", 0), "0.00", "it starts")
t.equal(turning("front", "down", 77), "0.50", "half way")
t.equal(turning("back", "up", 77), "0.50", "the other face, at the same place")
t.equal(turning("back", "up", 0), "1.00", "it lands")
t.equal(turning("back", "down", 0), "0.00 back", "and back again")
t.finish()
