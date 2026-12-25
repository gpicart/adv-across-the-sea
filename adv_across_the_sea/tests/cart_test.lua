-- The cartridge's template (carts/README.md).  The built one is checked by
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

local cart = read("carts/across_the_sea/cart-template.json")
local meta = read("carts/across_the_sea/meta.json")
local manifest = read("adv_across_the_sea/manifest.json")

t.equal(cart.id, "across_the_sea", "its id names its saves: it never changes")
t.equal(cart.base, manifest.games[1], "it plays the mod's game")
t.equal(cart.seal, "open", "other mods can be played on it")
t.check(#cart.mods == 1 and cart.mods[1].id == manifest.id, "it pins this mod")
t.equal(cart.repo, manifest.github, "from this repository")
for _, field in ipairs({ "version", "engine", "load_order" }) do
  t.equal(cart[field], nil, field .. " is written by the release")
end
local label = bytes("carts/across_the_sea/" .. cart.label)
t.equal(label:sub(1, 8), "\137PNG\r\n\26\n", "its label is a PNG")
local width, height = size(label)
t.check(math.abs(width / height - 512 / 260) < 0.01, "with the shape of a GBA label")
t.equal(meta.id, cart.id, "the mod index's entry is this cartridge's")
t.finish()
