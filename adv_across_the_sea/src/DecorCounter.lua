-- The counters of decorations of the DEPT. STOREs of Celadon City and
-- Goldenrod City, on 4F, whose floors are the same: what
-- Hoenn's shops sell, at the same prices, for the houses, the bedroom or a
-- SECRET BASE.  The shop is the engine's (src/PadShop.lua draws it); it asks
-- first for a kind, and goes straight to its list.
local DecorCounter = { CELADON = "FR_CELADON_CITY_DEPARTMENT_STORE_4F", GOLDENROD = "JO_GOLDENROD_STORE_4F" }

local MENU, SOLD_IN, KEY = "decorKinds", "decorations", "homes:mart:"
local ON_GLASS = 7
local UNDER_ALL = 255
local HOME = "DECOR2" -- of the engine's two ways to say it, "I'll send it home"

-- The lists, each of some of Emerald's kinds of decoration, in its order.
DecorCounter.LISTS = {
  { name = "decorFurniture", label = "FURNITURE", kinds = { "DESK", "CHAIR", "PLANT" } },
  { name = "decorOrnaments", label = "ORNAMENTS", kinds = { "ORNAMENT" } },
  { name = "decorFlat", label = "POSTERS AND MATS", kinds = { "POSTER", "MAT" } },
  { name = "decorDolls", label = "DOLLS AND CUSHIONS", kinds = { "DOLL", "CUSHION" } },
}
local LEAVE = "NOTHING, THANKS"

-- What Hoenn's shops sell; what is only won or given is not among it.
function DecorCounter.stock(marts)
  local out = {}
  for _, mart in pairs(marts) do
    if mart.kind == SOLD_IN then
      for _, id in ipairs(mart.items) do out[id] = true end
    end
  end
  return out
end

-- Those of a list, kind by kind; `box`: the engine's decorations.
function DecorCounter.items(list, stock, box)
  local out, data = {}, box.data()
  for _, kind in ipairs(list.kinds) do
    for id in ipairs(data.decorations) do
      if stock[id] and data.categoryNames[data.decorations[id].category] == kind then out[#out + 1] = id end
    end
  end
  return out
end

-- Gives the engine the lists; `number`: the one of the list of kinds.  What a
-- step can name of them (src/OwnScripts.lua): `marts` and `lists`.
function DecorCounter.add(engine, number)
  engine.Marts.ensure()
  local byKey, marts, labels = engine.Marts._byKey, {}, {}
  local stock = DecorCounter.stock(byKey)
  for i, list in ipairs(DecorCounter.LISTS) do
    local key = KEY .. list.name
    byKey[key] = { key = key, items = DecorCounter.items(list, stock, engine.DecorBox), martType = HOME,
      isStraight = true }
    marts[list.name], labels[i] = key, list.label
  end
  labels[#labels + 1] = LEAVE
  engine.Multichoice.LISTS[number] = { labels = labels }
  return { marts = marts, lists = { [MENU] = number } }
end

-- A list that `isStraight` has no BUY and QUIT before it: who sells asked
-- already.  Before src/PadShop.lua, which opens its page when a list comes up.
function DecorCounter.install(skin)
  local show, draw, handle = skin.show, skin.draw, skin.handleInput
  local isStraight, isListed
  function skin.show(shop, opts, ...)
    isStraight, isListed = opts.mart and opts.mart.isStraight, false
    return show(shop, opts, ...)
  end
  function skin.draw(shop, ...)
    if not (isStraight and shop.state == "root") then return draw(shop, ...) end
  end
  function skin.handleInput(shop, ...)
    if isStraight and not isListed and shop.state == "root" then
      isListed, shop.mode, shop.state, shop._status = true, "buy", "list", nil
      return
    end
    handle(shop, ...)
    if isStraight and shop.state == "root" then shop.close() end
  end
end

-- What a map has on some furniture is drawn over the floor of its cell, and
-- what `isFlat` is under everybody and walked on.
function DecorCounter.raise(objects)
  local forDraw = objects.forDraw
  function objects.forDraw(...)
    local all = forDraw(...)
    for _, one in ipairs(all) do
      local raised = one.def and one.def.raised
      if raised then one.raiseY = -raised end
      if one.def and one.def.isFlat then
        one.passable, one.fixedPriority, one.subpriority = true, true, UNDER_ALL
      end
    end
    return all
  end
end

local function sells()
  local cases = {}
  for i, list in ipairs(DecorCounter.LISTS) do
    cases[i] = { { "sell", list.name }, { "tell", "Would you like to see anything else?" }, { "again" } }
  end
  return { { "tell", "Welcome! A house is only walls until\nyou fill it. What would you like?" },
    { "loop", { "choose", MENU, cases = cases, no = { { "say", "Come again any time!" } } } } }
end

-- On the glass, not at the edge of it.
local function shown(who, x, y) return { who, x, y, "down", raised = ON_GLASS } end

-- Who and what there is of it in the store of `mapId` (src/OwnVisits.lua).
function DecorCounter.visit(mapId)
  return {
    id = mapId,
    people = {
      { "OBJ_EVENT_GFX_CLERK", 10, 6, "down", talk = sells() },
      shown("OBJ_EVENT_GFX_PIKACHU_DOLL", 9, 7), shown("OBJ_EVENT_GFX_JIGGLYPUFF_DOLL", 11, 7),
      shown("OBJ_EVENT_GFX_BALL_CUSHION", 9, 9), shown("OBJ_EVENT_GFX_MARILL_DOLL", 11, 9),
    },
    -- The cases have words of their own, also for who asks over one.
    signs = {
      { 10, 7, sells() },
      { 9, 7, "It's a PIKACHU DOLL. It smiles at\neverybody who goes by." },
      { 11, 7, "It's a JIGGLYPUFF DOLL. This one\ndoesn't sing." },
      { 9, 9, "A cushion like a POKé BALL.\nIt looks soft!" },
      { 11, 9, "It's a MARILL DOLL. It would look\nnice on a table." },
    },
  }
end

return DecorCounter
