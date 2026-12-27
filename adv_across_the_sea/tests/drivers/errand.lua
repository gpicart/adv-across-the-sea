-- Elm's errand, played by the buttons from the edge of New Bark Town: the walk
-- with Cherrygrove's guide, MR. POKéMON's EGG and the POKéDEX, Silver on the
-- way back, and Elm.  Then the first trainers, a fruit tree, a shop, the
-- CENTER, and what comes out of the grass.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/errand.lua
--
-- SHOT_DIR gets a picture of each scene.  LOSE=1 loses to Silver;
-- PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
Kit.onlyJohto()
local U, M = Kit.U, Kit.M
local Story, Wild = require("tests.drivers.em_story_util"), require("src.core.game3.encounters")
local CITY, ROAD, LAB, HOUSE = "JO_CHERRYGROVE_CITY", "JO_ROUTE_30", "JO_ELMS_LAB", "JO_MR_POKEMONS_HOUSE"
local FLAGS, VARS = 0x3000, 0x30000
local CYNDAQUIL, TOTODILE, RATTATA = 155, 158, 19
local FIRE = 1
local GROWL = 45
local STILL = 30 -- frames for a picture to settle

local function source(name) return require("mods.adv_across_the_sea.src." .. name) end
local function flag(name) return Kit.flag(FLAGS + source("JohtoStory").flags[name]) end
local function var(name) return M.Flags.getVar(M.Space.store, nil, VARS + source("JohtoStory").vars[name]) end
local function put(name, value)
  M.Flags.setVar(M.Space.store, nil, VARS + source("JohtoStory").vars[name], value)
end
local function item(name) return M.Constants.of("emerald").items.byName[name] end
local function has(name) return M.Bag.get(Kit.session().bag, item(name)) end

local function talk(way)
  Kit.step(way)
  Kit.said = {}
  Kit.tap("a", 20)
end

-- Goes on with a scene, with a picture each time somebody says one of `texts`.
local function watch(name, texts)
  local taken = 0
  for _ = 1, 700 do
    if not Kit.busy() then break end
    if texts[taken + 1] and Kit.wasSaid(texts[taken + 1]) then
      taken = taken + 1
      M.Message.skipReveal()
      U.wait(STILL)
      Kit.shot(name .. "-" .. taken)
    end
    Kit.tap("a")
  end
  Kit.equal(taken, #texts, name .. ": what had to be said")
end

-- Where newbark.lua leaves the player.
local function setUp()
  M.Session = Kit.session()
  M.Session.party = {}
  Kit.go("JO_NEW_BARK_TOWN", 14, 15, "left")
  put("ELM", 2)
  put("STARTER", FIRE)
  M.Party.giveMonToPlayer(M.Session, CYNDAQUIL, 5)
  Kit.setFlag(FLAGS + source("JohtoStory").flags.FIRE_TAKEN)
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_POKEMON_GET)
  Kit.equal(#M.Session.party, 1, "with a POKéMON")
end

local function guide()
  Kit.go("JO_ROUTE_29", 1, 10, "left")
  for _ = 1, 8 do
    if not Kit.busy() then Kit.step("left") end
  end
  Kit.check(Kit.waitFor(function() return M.Message.isOpen() end, 600), "the guide comes up to who arrives")
  watch("guide", { "You're new at this",
    "is a POKéMON CENTER", "is a POKéMON MART", "ROUTE 30", "is the sea", "my home" })
  Kit.equal(var("GUIDE"), 2, "the walk is over")
  Kit.check(flag("GUIDE_INSIDE") and not flag("GUIDE_OUTSIDE"), "and he went home")
  Kit.check(Kit.flag(M.Constants.of("emerald").flags.byName.FLAG_SYS_B_DASH), "and gave his RUNNING SHOES")
end

local function egg()
  Kit.go(ROAD, 7, 25, "up")
  Kit.shot("road-busy")
  Kit.go(ROAD, 7, 24, "up")
  Kit.check(not Kit.step("up"), "two boys fight in the middle of the road")
  Kit.go(ROAD, 19, 6, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == HOUSE and M.Message.isOpen() end, 900)
  M.Session.party[1].hp = 3
  watch("egg", { "You must be", "MYSTERY EGG", "So you're", "POKéDEX", "GOLDENROD", "It's terrible" })
  Kit.equal(var("ELM"), 3, "the EGG is on its way")
  Kit.check(Kit.flag(M.Constants.of("emerald").flags.byName.FLAG_SYS_POKEDEX_GET), "and there is a POKéDEX")
  Kit.check(M.Session.party[1].hp > 3, "the POKéMON has rested")
  Kit.check(flag("OAK_LEFT"), "OAK has left")
  Kit.shot("egg-after")
end

local function strengthen()
  local isLosing = os.getenv("LOSE")
  local mon = M.Session.party[1]
  Story.setLevel(mon, isLosing and 2 or 30)
  if isLosing then mon.hp = 1 end
end

local function silver()
  strengthen()
  put("ELM", 3)
  put("GUIDE", 2)
  Kit.go(CITY, 40, 11, "right")
  Kit.step("right")
  Kit.step("right")
  Kit.waitFor(function() return M.Message.isOpen() end, 900)
  M.Message.skipReveal()
  U.wait(STILL)
  Kit.shot("silver")
  Kit.press("a", M.Battle.isActive, 200)
  local foe
  Story.settle(Kit.game, { limit = 20000, onBattleStart = function(state) foe = state.enemy.mon end })
  Kit.finish("a")
  Kit.equal(foe and foe.species, TOTODILE, "against the one that beats Cyndaquil")
  Kit.equal(var("ELM"), 4, "Silver has been met")
  Kit.check(flag("WATER_TAKEN") and flag("SILVER_OFF_ROAD"), "he is gone, and so is what he took")
  Kit.equal(M.Map.current, CITY, "the player is still in the city")
  Kit.shot("silver-after")
end

local function back()
  Kit.go("JO_NEW_BARK_TOWN", 20, 12, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == LAB and M.Message.isOpen() end, 900)
  watch("back", { "OFFICER", "SILVER, you say", "What a day", "Is it an EGG", "VIOLET CITY" })
  Kit.equal(var("ELM"), 5, "Elm has the EGG")
  Kit.equal(has("ITEM_POKE_BALL"), 5, "and gave POKé BALLS")
  Kit.shot("back-after")
end

local function trainer()
  Kit.go(ROAD, 7, 30, "up")
  Kit.shot("joey")
  Kit.step("up")
  Kit.step("up")
  Kit.press("a", M.Battle.isActive, 300)
  local foe
  Story.settle(Kit.game, { limit = 20000, onBattleStart = function(state) foe = state.enemy.mon end })
  Kit.finish("b")
  Kit.equal(foe and foe.species, RATTATA, "JOEY and his RATTATA")
  Kit.check(M.Map.current == ROAD, "are beaten")
end

-- How the engine sees the tree at a cell: 5 is full of berries, 3 without any.
local function stageAt(x, y)
  return require("src.core.game3.rse.berry_trees").peek(nil, M.Objects.at(x, y).berryTree.id).stage
end

local function tree()
  Kit.go(ROAD, 7, 40, "up")
  Kit.shot("tree")
  Kit.equal(stageAt(7, 39), 5, "a tree full of berries")
  talk("up")
  Kit.finish("a")
  Kit.equal(has("ITEM_CHERI_BERRY"), 1, "a fruit tree gives something")
  Kit.equal(stageAt(7, 39), 3, "and is left without them")
  Kit.shot("tree-picked")
  talk("up")
  Kit.finish("a")
  Kit.equal(has("ITEM_CHERI_BERRY"), 1, "once a day")
end

local function shop()
  Kit.go("JO_CHERRYGROVE_MART", 4, 3, "left")
  Kit.shot("mart")
  talk("left")
  local opened = Kit.press("a", function() return M.Stack.top and M.Stack.top() ~= nil end, 40)
  U.wait(STILL)
  Kit.shot("mart-open")
  print("shop", opened)
  Kit.finish("b")
end

local CALL = "rse_match_call_window"
-- Up and down in the tall grass of Route 29 until something comes out;
-- somebody may call.
local function intoGrass()
  require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", 0) -- the kit's REPEL
  Kit.go("JO_ROUTE_29", 14, 10, "up")
  Kit.equal(Wild.terrainAt(14, 10), "land", "tall grass")
  for i = 1, 400 do
    if M.Battle.isActive() then break end
    if (M.Stack.top() or {}).id == CALL then Kit.finish("a") end
    Kit.step(i % 2 == 0 and "up" or "down")
  end
  Kit.check(Kit.waitFor(M.Battle.isActive, 300), "something comes out of the grass")
end

-- After losing, in front of the nurse.
local function center()
  Kit.go("JO_CHERRYGROVE_CENTER", 7, 7, "up")
  Kit.shot("center")
  M.Session.party[1].hp = 1
  Kit.go("JO_CHERRYGROVE_CENTER", 7, 4, "up")
  talk("up")
  Kit.finish("a")
  Kit.check(M.Session.party[1].hp > 1, "the nurse heals")
  Story.setLevel(M.Session.party[1], 2)
  M.Session.party[1].moves = { { id = GROWL, pp = 40, ppUps = 0 } } -- with another one it may win
  intoGrass()
  M.Session.party[1].hp = 1
  Kit.press("a", function() return M.Map.current == "JO_CHERRYGROVE_CENTER" and not Kit.busy() end, 900)
  Kit.equal(Kit.where(), "JO_CHERRYGROVE_CENTER 7,4", "after losing, in front of her")
  U.wait(120)
  Kit.shot("woke")
  for _ = 1, 20 do Kit.tap("a", 30) end
end

local function grass()
  for _, id in ipairs({ "JO_ROUTE_29", ROAD }) do
    local wild = Wild._tables[id]
    Kit.check(wild and wild.land and wild.land.slots[1].species, id .. " has its POKéMON")
  end
  intoGrass()
  U.wait(400)
  Kit.shot("wild")
end

local PARTS = { guide = guide, egg = egg, silver = silver, back = back, trainer = trainer, tree = tree, shop = shop,
  center = center, grass = grass }
local only = PARTS[os.getenv("PART") or ""] -- one part alone, to look at it again
return Kit.run("errand", only and { setUp, only }
  or { setUp, guide, egg, silver, back, trainer, tree, shop, center, grass })
