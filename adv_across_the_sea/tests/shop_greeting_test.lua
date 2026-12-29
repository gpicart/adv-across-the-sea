-- The clerk's words over BUY, SELL and QUIT, without the game.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local ShopGreeting = Kit.module("ShopGreeting")

local ITS_OWN = "How may I serve you?"
local message, page = { ticks = 0 }, nil
function message.isOpen() return page ~= nil end
function message.currentPage() return page or "" end
function message.close() page = nil end
function message.tick() message.ticks = message.ticks + 1 end
local skin = {}
function skin.show(shop) shop.state, shop._status = "root", ITS_OWN end
ShopGreeting.new({ Message = message, ShopSkin = skin }):install()

-- As the engine opens it: the box is closed twice, and then the shop comes.
local function open()
  local shop = {}
  message.close()
  message.close()
  skin.show(shop)
  t.equal(shop.state, "root", "the shop opens")
  return shop._status
end

page = "Welcome! What can I get for you?"
t.equal(open(), "Welcome! What can I get for you?", "the greeting stays")
t.equal(open(), ITS_OWN, "and is not said again by who says nothing")
page = "Our MILK is the pride of this\nhouse."
message.close()
t.equal(page, nil, "the box is closed")
message.tick()
t.equal(open(), ITS_OWN, "what was closed before is not a greeting")
page = ""
t.equal(open(), ITS_OWN, "nor is an empty box")
t.equal(message.ticks, 1, "the box goes on as before")
t.finish()
