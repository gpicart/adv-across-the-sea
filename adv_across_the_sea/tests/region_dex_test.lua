-- One Pokedex with a book for each region, on stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionDex, Tabs, Area = Kit.module("RegionDex"), Kit.module("RegionDexTabs"), Kit.module("RegionDexArea")
local row = { region = Kit.kanto(), import = { game = "firered" },
  owns = function(map) return map:sub(1, 3) == "FR_" end }
local here, been = row, {}
local travel = { here = function() return here end, beenIn = function(_, where) return been[where or "hoenn"] end }
local screen = { travel = travel, host = { name = "HOENN" }, load = function() end }

local PIDGEY, TREECKO = 16, 277
local HOENN = { [TREECKO] = 1, [25] = 156 }
local dex = {}
function dex.regionalNumber(species) return HOENN[species] end
function dex.regionalMax() return 202 end
function dex.summaryCount(save)
  local count = 0
  for species in pairs(save.caught) do
    if dex.regionalNumber(species) then count = count + 1 end
  end
  return count
end
local pages = {
  PAGE = { MAIN = 0 }, tasks = { mainInput = function() return "own" end }, active = function() end,
  hoennNumber = function() return "hoenn" end, show = function() end, showCaughtMon = function() end,
  context = function() return { orders = { numerical_hoenn = { 252 }, atoz = "all" }, hoennNumber = "own" } end,
}
local turned = {}
local session = { dex = { seen = {}, caught = {} } }
local engine = {
  Runtime = { getSession = function() return session end },
  GameVersion = { get = function() return "emerald" end },
  Pokedex = pages, Dex = dex, RomText = { plain = function(key) return key .. " HOENN" end },
  MainMenu = { continueInfoFromSave = function() return { dexCount = 0 } end },
  Kit = { playSe = function() end }, DexGfx = { bgPalette = function() return {} end }, PalFade = {},
  DexList = {
    DEX_MODE_HOENN = 0, DEX_MODE_NATIONAL = 1, ORDER_NUMERICAL = 0,
    counts = function(context) return { hoennSeen = #context.orders.numerical_hoenn, nationalSeen = 386 } end,
  },
}
local books = RegionDex.new(engine, screen, { row })
books:install()

local function names(national)
  local out = {}
  for i, book in ipairs(books:shelf(national)) do out[i] = book.name end
  return table.concat(out, " ")
end
t.equal(names(false), "KANTO", "only the region the player knows")
session.dex.seen[TREECKO] = true
t.equal(names(false), "KANTO HOENN", "one of Hoenn's own is seen: its book is there")
session.dex.seen = { [25] = true }
t.equal(names(false), "KANTO", "PIKACHU is in the two")
been.hoenn = true
t.equal(names(true), "KANTO HOENN NATIONAL", "then the others, and the national one last")
t.equal(#pages.context({}).orders.numerical_hoenn, 151, "Kanto's list")
t.equal(pages.context({}).orders.atoz, "all", "and the other orders are Emerald's")
t.equal(pages.hoennNumber(PIDGEY), PIDGEY, "Kanto's numbers")
t.equal(pages.hoennNumber(252), nil, "TREECKO has none there")
t.equal(engine.RomText.plain("gText_DexHoennTitle"), "gText_DexHoennTitle KANTO", "the search names the open book")

local state = { dexMode = 0, menuY = 0, scrollTimer = 0, nationalEnabled = false,
  pal = { beginFade = function() turned.faded = true end } }
pages.tasks.mainInput(state, { new = { r = true } })
t.check(turned.faded and state.fn == "openMain" and state.seenCount == 1, "R turns to Hoenn's")
t.equal(pages.hoennNumber(PIDGEY), "hoenn", "with Hoenn's numbers")
t.equal(pages.tasks.mainInput(state, { new = { a = true } }), "own", "other buttons are the screen's")
pages.lastSelected = 30
pages.show()
t.check(books:book().name == "KANTO" and pages.lastSelected == 0, "it opens again on the player's region")

t.equal(dex.summaryCount({ caught = { [PIDGEY] = 1, [TREECKO] = 1, [25] = 1, [300] = 1 } }), 3, "either region counts")
t.equal(engine.MainMenu.continueInfoFromSave({ caught = { [PIDGEY] = 1 } }).dexCount, 1, "in CONTINUE too")
t.equal(dex.regionalNumber(25), 25, "PIKACHU's number in Kanto")
here = nil
t.equal(dex.regionalNumber(25), 156, "and in Hoenn")

local GREEN, NAVY = 4 + 20 * 32 + 6 * 1024, 2 + 4 * 32 + 9 * 1024
local cover = Tabs.cover({ GREEN, NAVY })
t.check(cover[1] == 20 + 4 * 32 + 6 * 1024 and cover[2] == NAVY, "Kanto's cover: red for green, the rest the same")

-- What Advance Pokedex is given, and the passport's stars.
here = row
local given = books:exported(true)
t.equal(given[1].id .. " " .. given[1].game .. " " .. given[2].id .. " " .. given[2].game,
  "kanto firered hoenn emerald", "the two books")
t.check(given[1].owns("FR_ROUTE1") and given[2].owns("ROUTE101") and not given[2].owns("FR_ROUTE1"), "whose map it is")
t.equal(given[1].numberOf(25) .. " " .. given[2].numberOf(25), "25 156", "PIKACHU's number in each")
given[2].open()
t.equal(books:book().name, "HOENN", "the game's own opens on that book")
local all = { caught = {} }
for species = 1, 149 do all.caught[species] = true end
t.check(not books:isComplete(row, all), "one is missing")
all.caught[150] = true
t.check(books:isComplete(row, all), "Kanto's is complete without MEW")
t.check(not books:isComplete(nil, all), "and Hoenn's is not")

-- Johto's, which has an order of its own and is read from no game.
local Johto = Kit.module("Johto")
local TOGEPI, CHIKORITA, CELEBI = 175, 152, 251
local johto = { region = Johto, owns = function(map) return map:sub(1, 3) == "JO_" end }
local three = RegionDex.new(engine, screen, { row, johto })
three.hostNumber = function(species) return HOENN[species] end
local listed, isTwice = {}, false
for _, species in ipairs(Johto.dexOrder) do isTwice, listed[species] = isTwice or listed[species], true end
t.check(#Johto.dexOrder == Johto.dex and #listed == 251 and not isTwice, "each of the 251, once")
local book = three.books[johto]
t.equal(three:numberOf(book, CHIKORITA) .. " " .. three:numberOf(book, PIDGEY) .. " " .. three:numberOf(book, CELEBI),
  "1 10 251", "by its own numbers")
t.equal(three:numberOf(book, TREECKO), nil, "and nobody from Hoenn")
session.dex.seen = { [25] = true, [150] = true }
been.hoenn, been[johto] = nil, nil
t.equal(#three:shelf(false), 1, "one of Kanto's does not tell of Johto")
session.dex.seen[TOGEPI] = true
t.equal(three:shelf(false)[2].name, "JOHTO", "one of its own does")
three.open = book
t.equal(three:context(function() return { orders = {} } end, {}).orders.numerical_hoenn[1], CHIKORITA, "its list")
three.open = nil
t.check(not three:isComplete(johto, all), "Kanto's 150 are not enough")
for species = 1, 250 do all.caught[species] = species ~= 151 or nil end
t.check(three:isComplete(johto, all), "all but MEW and CELEBI are")
local own = three:exported(true)[3]
t.equal(own.id .. " " .. own.game .. " " .. own.family, "johto emerald rse", "for Advance Pokedex it is as Emerald's")
t.check(own.owns("JO_ROUTE_29"), "with its maps")
local gold = Tabs.cover({ GREEN, NAVY }, "gold")
t.check(gold[1] == 20 + 17 * 32 + 2 * 1024 and gold[2] == NAVY, "and a cover of gold")

-- Where they live.
local wilds = {
  FR_ROUTE1 = { land = { slots = { { species = PIDGEY } } } }, FR_CAVE = { fishing = { slots = { { species = 41 } } } },
  ["3:19"] = { land = { slots = { { species = PIDGEY } } } }, format = 2,
}
local places = { FR_ROUTE1 = 101, FR_CAVE = 127 }
local found = Area.sections(wilds, PIDGEY, function(map) return places[map] end)
t.check(found[101] and not found[127], "the places that have it")
found = Area.sections(wilds, PIDGEY, function(map) return places[map] end, { "FR_CAVE", "EM_ROUTE101" })
t.check(found[101] and found[127], "and the ones where another mod puts it")
local grounds, caves = Area.places({ cells = { { sec = 101, x = 6, y = 13 } } }, function() return 127 end)
t.check(grounds[101] and caves[127].x == 5 and caves[127].y == 11, "a cave is marked over its square")
t.finish()
