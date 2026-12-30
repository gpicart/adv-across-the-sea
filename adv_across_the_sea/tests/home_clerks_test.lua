-- The clerks of a house of the player's: who is hired and where they stand,
-- what they cost, what SHOP sells, and Emerald's rules for a person.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local ClerkPlacing, ClerkShop = Kit.module("ClerkPlacing"), Kit.module("ClerkShop")
local HomeClerks, Homes = Kit.module("HomeClerks"), Kit.module("Homes")
local HomeLook, LentClerks = Kit.module("HomeLook"), Kit.module("LentClerks")
local home, SHOP = Homes.places[1], HomeClerks.LIST[1]

-- The shop: more with each badge, each thing once.
local ids, before, all = emerald.items.byName, 0, 0
for badges = 0, 8 do
  local items, seen = ClerkShop.items(badges, ids), {}
  t.check(#items > before, badges .. " badges bring something")
  for _, item in ipairs(items) do
    t.check(not seen[item], "each thing once")
    seen[item] = true
  end
  before = #items
  all = all + #ClerkShop.STOCK[badges]
end
t.equal(before, all, "nothing is left out")
local function comes(name)
  for badges = 0, 8 do
    for _, item in ipairs(ClerkShop.items(badges, ids)) do
      if item == ids["ITEM_" .. name] then return badges end
    end
  end
end
t.equal(comes("SUPER_POTION") .. " " .. comes("HYPER_POTION") .. " " .. comes("MAX_POTION"), "1 5 7",
  "no later than in the shops of the towns")
local marts = { ensure = function() end, _byKey = {} }
local key = ClerkShop.add(marts)
ClerkShop.fill(marts, 0, ids)
t.equal(#marts._byKey[key].items, 4, "what the engine sells")

-- Who works where.
local kept, seen, flags = {}, {}, {}
local save = { get = function(_, name) return kept[name] end, set = function(_, name, value) kept[name] = value end }
local none = function() end
local inRoom = {} -- those the engine made on entering, each with a copy of what the map said
local engine = { Map = { current = home.id }, Space = { getStore = none },
  Flags = { setFlag = function(_, _, flag, isOn) flags[flag] = isOn end },
  Objects = { find = function(id) return inRoom[id] end,
    removeObject = function(id) seen[id] = nil end, addObject = none, syncFlagVisibility = none,
    refreshGraphics = none, copyObjectXYToPerm = none, setObjectXY = function(id, x, y) seen[id] = x .. "," .. y end } }
local FLAG = 7
local service = { isOn = function() return true end, missing = function() return 0 end,
  script = function() return "theirs" end }
local mods = { adv_items = { exports = { clerk = service } } }
local objects, bundle = {}, { scripts = {}, text = {} }
for i in ipairs(HomeClerks.listOf(home.id)) do objects[i] = {} end
bundle.events, engine.Space.bundle = { [home.id] = { objects = objects } }, bundle
engine.TextIR = { fromAscii = function(words) return words end }
local lent = LentClerks.new(engine, function(id) return mods[id] end)
local clerks = HomeClerks.new(engine, Homes.places, HomeClerks.addFlags({}, home.id, FLAG, 50), save, lent)
clerks:showAll()
t.check(not clerks:isHired("shop") and flags[FLAG] and not clerks:isAnyHere(), "nobody, until hired")
clerks:hire("shop")
t.check(clerks:isHired("shop") and not clerks:spot("shop"), "hired, and with no place yet")
clerks:put("shop", 4, 5)
t.equal(seen[1] .. tostring(flags[FLAG]), "4,5false", "seen in the room")
t.equal(clerks:at(4, 5) .. tostring((clerks:at(5, 5))), "shopnil", "who is at a cell")
t.equal(kept.homeClerks[home.id].shop.x, 4, "written in the save by name")
engine.Map.current = "FR_CELADON_CITY"
clerks:showAll()
t.check(not clerks:isAnyHere(), "nobody outside of that house")
engine.Map.current = home.id
t.equal(clerks:price(SHOP), 5000, "the price")
clerks.isCheap = function() return true end
t.equal(clerks:price(SHOP), 100, "CHEAP IMPROVEMENTS")

-- Those of other mods.
local function offered()
  local names = {}
  for i, clerk in ipairs(clerks:offered()) do names[i] = clerk.name end
  return table.concat(names, " ")
end
t.equal(offered(), "SHOP ITEMS TMs MOVE TUTOR WIN POSTER JUKEBOX", "ours, and whose mod is in")
clerks:hire("items")
clerks:put("items", 7, 5)
t.equal(objects[2].scriptKey, "theirs", "does what that mod says")
inRoom[2] = { def = { scriptKey = "quiet" } }
clerks:showAll()
t.equal(inRoom[2].def.scriptKey, "theirs", "also who was there on entering")
service.missing = function() return 2 end
clerks:showAll()
t.check(bundle.text[objects[2].scriptKey]:find("2 BADGES more"), "or says what is missing")
service.missing = function() return 1 end
clerks:showAll()
t.check(bundle.text[objects[2].scriptKey]:find("1 BADGE more"), "a single one")
mods.adv_items = nil
clerks:showAll()
t.check(offered() == "SHOP TMs MOVE TUTOR WIN POSTER JUKEBOX" and not clerks:at(7, 5) and not seen[2],
  "without the mod nobody is there")
mods.adv_items = { exports = { clerk = service } }
t.equal(clerks:at(7, 5), "items", "and is back with it")
clerks:sendAway("items")
for i, clerk in ipairs(HomeClerks.LIST) do
  t.check(#clerk.title <= 12 and #clerk.name <= 10, clerk.name .. " fits")
  t.check(clerk.lent or clerk.talk, clerk.name .. " does something")
  t.check(HomeLook.numberOf(clerk.who) or clerk.who:find("^OBJ_EVENT_GFX_"), clerk.name .. " wears something")
  t.equal(HomeClerks.addFlags({}, "X", 16, 50)["X_" .. clerk.id:upper()], 15 + i, "a number each")
end
for _, row in ipairs(HomeLook.ROWS) do t.equal(#row.from, #row.to, row.name .. "'s colours") end

-- Emerald's rules.
local called = {}
local decor = { PERM = { SPRITE = 4 }, CAT = { DOLL = 6 }, info = function(id) return { id = id } end,
  isBeh = function(behavior, name) return behavior == name end, encodePos = function(x, y) return x * 16 + y end,
  canPlace = function() return "decoration" end, record = function() called.record = true end,
  markForRemoval = function() return {} end, clearNonSprites = function() called.clear = true end,
  putAwayIteration = function() return "decoration" end, hasInUse = function() return false end }
local screen = { update = function() called.update = true end }
local placing = ClerkPlacing.new({ Decorations = decor, DecorBox = { info = none }, DecorScreen = screen,
  SecretBase = { setDecoration = function() return "decoration" end },
  RomText = { plain = function(name) return name end } }, clerks, HomeClerks.LIST, function() return 99 end)
placing:install()
local number = placing:number("shop")
t.check(number > 0x200, "no decoration has that number")
t.equal(decor.info(number).tiles[1], 99, "how they look in hand")
local floor, someone = "NORMAL", nil
local grid = { behavior = function() return floor end, objectAt = function() return someone end }
local place = { x = 2, y = 3, initialX = 8, initialY = 3 }
t.check(decor.canPlace(grid, place, number), "on the floor")
t.check(not decor.canPlace(grid, { x = 8, y = 3, initialX = 8, initialY = 3 }, number), "not on the player")
someone = 1
t.check(not decor.canPlace(grid, place, number), "nor on somebody")
floor, someone = "SECRET_BASE_TRAINER_SPOT", nil
t.check(not decor.canPlace(grid, place, number), "nor before the PC")
t.equal(decor.canPlace(grid, place, 4), "decoration", "a decoration has its own rules")
decor.record({}, number, 6, 7)
t.check(not called.record and clerks:at(6, 7) == "shop", "put, and not among the decorations")
t.check(decor.hasInUse({}), "PUT AWAY is there for them alone")
local list = { items = {}, pos = {} }
local marked = decor.markForRemoval(grid, list, 6, 7)
screen.mode, screen._marked = { kind = "putaway" }, marked
t.equal(placing.words("gText_ReturnDecorationToPC"), "Send the SHOP clerk away?", "words for a person")
decor.clearNonSprites(grid, list, marked)
t.check(not called.clear and list.pos[marked[1].idx] == 6 * 16 + 7, "where the screen looks for them")
t.equal(decor.putAwayIteration(list, marked, 0).flagId, 0, "sent away")
t.check(decor.putAwayIteration(list, marked, 1).done and not clerks:isAnyHere() and #list.pos == 0, "nothing is left")
screen._marked = decor.markForRemoval(grid, list, 1, 1)
t.equal(placing.words("gText_ReturnDecorationToPC"), "gText_ReturnDecorationToPC", "the game's, for a decoration")
t.equal(decor.putAwayIteration(list, {}, 0), "decoration", "which goes as always")

t.finish()
