-- The cartridges' templates (carts/README.md).  The built ones are checked by
-- the engine's cartkit in tools/release.sh and played by drivers/cart.lua.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- the engine's modules
local Json = require("src.link.Json")

local function bytes(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("*a")
  file:close()
  return text
end

local function read(path) return Json.decode(bytes(path)) end

-- A PNG's width and height, from its header.
local function size(png)
  local function number(at)
    local a, b, c, d = png:byte(at, at + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
  end
  return number(17), number(21)
end

local manifest = read("adv_across_the_sea/manifest.json")

local function checkLabel(cart)
  local label = bytes("carts/" .. cart.id .. "/" .. cart.label)
  t.equal(label:sub(1, 8), "\137PNG\r\n\26\n", cart.id .. ": its label is a PNG")
  local width, height = size(label)
  t.check(math.abs(width / height - 512 / 260) < 0.01, cart.id .. ": with the shape of a GBA label")
end

-- What every cartridge here keeps; the id is its folder's, and names its
-- saves: it never changes.
local function checkCart(id)
  local cart = read("carts/" .. id .. "/cart-template.json")
  t.equal(cart.id, id, id .. ": its id is its folder's")
  t.equal(cart.base, manifest.games[1], id .. ": it plays the mod's game")
  t.equal(cart.seal, "open", id .. ": other mods can be played on it")
  t.equal(cart.repo, manifest.github, id .. ": from this repository")
  t.check(#cart.summary <= 120, id .. ": a summary the launcher takes")
  for _, field in ipairs({ "version", "engine", "load_order" }) do
    t.equal(cart[field], nil, id .. ": " .. field .. " is written by the release")
  end
  t.equal(cart.mods[#cart.mods].id, manifest.id, id .. ": it pins this mod, after the others")
  t.equal(read("carts/" .. id .. "/meta.json").id, id, id .. ": the mod index's entry is this cartridge's")
  checkLabel(cart)
  return cart
end

-- The template's pins of other repositories, by mod.
local function otherPins(cart)
  local pins = {}
  for i = 1, #cart.mods - 1 do
    local pin = cart.mods[i]
    t.equal(pins[pin.id], nil, pin.id .. " is pinned once")
    t.check(pin.source == "github" and pin.version:match("^%d+%.%d+%.%d+$") and #pin.sha256 == 64,
      pin.id .. "'s pin says which zip it is")
    pins[pin.id] = pin.repo
  end
  return pins
end

t.equal(#checkCart("across_the_sea").mods, 1, "across_the_sea has this mod alone")

-- The mods of the four repositories; the packs themselves have no code.
local PACKS = {
  ["gpicart/adv-dex"] = { "adv_wild", "adv_dexnav", "adv_pokedex", "adv_shiny", "adv_evos" },
  ["gpicart/adv-challenge"] = { "adv_difficulty", "adv_scaling", "adv_exp", "adv_battle" },
  ["gpicart/adv-moves"] = { "adv_fairy", "adv_movesets", "adv_items", "adv_split", "adv_learn" },
  ["gpicart/adv-day"] = { "adv_day" },
}
local complete = checkCart("across_the_sea_complete")
local pins, count = otherPins(complete), 0
for repo, mods in pairs(PACKS) do
  for _, id in ipairs(mods) do
    t.equal(pins[id], repo, "the complete one pins " .. id)
    count = count + 1
  end
end
t.equal(#complete.mods, count + 1, "and nothing else")
t.finish()
