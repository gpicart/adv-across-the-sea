-- What the houses that the player can buy (docs/dev/house-plan.md) have in
-- common: a door that is shut until then, who sells it beside it, and the
-- street that its room and its yard belong to.  A house is:
--
--   MAP, INSIDE, YARD  its three maps, and DOOR the cell of its door on the
--                      first one
--   PRICE, SOLD        what it costs, and the flag that says it is bought
--   seller             { who, x, y, words, leaves }: `words` are what they say,
--                      `leaves` the steps they go away with
local HouseSale = {}

HouseSale.SELLER = "owner"

-- In a script, `NAME` is who sells and `words` has:
--
--   offer    what it is and what it costs, and the question
--   later    to who does not want it
--   poor     to who has not the money
--   thanks   once it is paid, and `farewell` with the key in the hand
local function sells(house)
  local words, price = house.seller.words, house.PRICE
  return {
    { "wallet", { "ask", words.offer,
      no = { { "say", words.later } },
      yes = { { "ifMoney", price,
        no = { { "say", words.poor } },
        yes = { { "pay", price }, { "set", house.SOLD } },
      } },
    } },
    { "ifSet", house.SOLD, yes = {
      { "say", words.thanks },
      { "got", "{PLAYER} got the key of the house!" },
      { "say", words.farewell },
      unpack(house.seller.leaves),
    } },
  }
end

-- What there is of it on its street (src/OwnVisits.lua).
function HouseSale.visit(house)
  local seller, door = house.seller, house.DOOR
  return {
    id = house.MAP,
    people = { { seller.who, seller.x, seller.y, "down", name = HouseSale.SELLER, hidden = house.SOLD,
      talk = sells(house) } },
    signs = { { door.x, door.y, { { "ifSet", house.SOLD,
      yes = { { "say", "It's {PLAYER}'s house." } },
      no = { { "say", "It's locked. There's a note:\n“For sale! Ask outside.”" } },
    } } } },
  }
end

-- Its room and its yard are in the place of the street, and sound as it does.
function HouseSale.join(maps, house)
  local street = maps[house.MAP]
  for _, id in ipairs({ house.INSIDE, house.YARD }) do
    maps[id].regionMapSectionId, maps[id].music = street.regionMapSectionId, street.music
  end
end

-- Until one is bought its door leads nowhere, and nobody stands in it.
function HouseSale.lock(collision, houses, isSold)
  local warpAt, canEnter = collision.warpAt, collision.canEnter
  local function isShut(x, y)
    for _, house in ipairs(houses) do
      if collision._mapId == house.MAP and x == house.DOOR.x and y == house.DOOR.y then return not isSold(house) end
    end
    return false
  end
  function collision.warpAt(x, y)
    if isShut(x, y) then return nil end
    return warpAt(x, y)
  end
  function collision.canEnter(game, x, y, ...)
    if isShut(x, y) then return false end
    return canEnter(game, x, y, ...)
  end
end

return HouseSale
