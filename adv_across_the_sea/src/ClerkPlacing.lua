-- A clerk of a house (src/HomeClerks.lua) is put where the player wants as a
-- decoration is, on Emerald's own screen: moved over the room, put down, or
-- taken away with PUT AWAY.  For its rules a clerk is a doll that stands on
-- the open floor, with a number no decoration has.
local folder = (...):gsub("[^.]+$", "")
local WallThings = require(folder .. "WallThings")

local ClerkPlacing = {}
ClerkPlacing.__index = ClerkPlacing

local FIRST = 1000
local MARKED = 0 -- before the places of the decorations
local BLACK, CLEAR = "TO_BLACK", "FROM_BLACK"
-- What Emerald's screen says of a decoration, of a person; %s is their title.
local WORDS = {
  gText_PlaceItHere = "Should the %s work here?",
  gText_CantBePlacedHere = "Nobody can work there.",
  gText_CancelDecorating = "Leave the %s as before?",
  gText_ReturnDecorationToPC = "Send the %s away?",
  gText_DecorationReturnedToPC = "The %s is off.\nHIRE calls them back.",
}
-- And of a thing (src/HomeThings.lua), which says itself where it goes.
local OF_THING = {
  gText_PlaceItHere = "Put the %s here?",
  gText_CancelDecorating = "Leave the %s as before?",
  gText_ReturnDecorationToPC = "Put the %s away?",
  gText_DecorationReturnedToPC = "The %s was put away.\nHIRE brings it back.",
}

local function wordsOf(clerk)
  if not clerk.isThing then return WORDS end
  local out = { gText_CantBePlacedHere = clerk.cant }
  for key, text in pairs(OF_THING) do out[key] = text end
  return out
end

-- `engine`: Collision, Decorations, DecorBox, DecorScreen, Fade, Player, RomText and
-- SecretBase; `clerks`: src/HomeClerks.lua; `list`: its LIST; `sprite(who)`:
-- the number of a picture.
function ClerkPlacing.new(engine, clerks, list, sprite)
  local self = setmetatable({ engine = engine, clerks = clerks, pieces = {} }, ClerkPlacing)
  for i, clerk in ipairs(list) do
    self.pieces[FIRST + i] = { id = clerk.id, sprite = sprite(clerk.who), name = clerk.name,
      title = clerk.title, onWall = clerk.onWall, words = wordsOf(clerk) }
  end
  function self.words(...) return self:text(...) end
  return self
end

function ClerkPlacing:number(id)
  for number, piece in pairs(self.pieces) do
    if piece.id == id then return number end
  end
end

-- What the screen says, for its `text`: of a clerk in hand or under PUT AWAY's
-- cursor, or as the game has it.
function ClerkPlacing:text(key, vars)
  local screen = self.engine.DecorScreen
  local piece = screen.mode and self.pieces[screen.mode.decor]
  if screen._marked then self.marked = screen._marked.clerk end
  local id = piece and piece.id or screen.mode and screen.mode.kind == "putaway" and self.marked
  local own = id and self.pieces[self:number(id)]
  if own and own.words[key] then return own.words[key]:format(own.title) end
  return self.engine.RomText.plain(key, vars and { stringVars = vars } or nil)
end

function ClerkPlacing:wrapInfo()
  local decor, box = self.engine.Decorations, self.engine.DecorBox
  local boxInfo, info = box.info, decor.info
  function box.info(id, ...)
    local piece = self.pieces[id]
    if not piece then return boxInfo(id, ...) end
    return { id = id, name = piece.name, permission = decor.PERM.SPRITE, shape = 0, category = decor.CAT.DOLL,
      price = 0, description = "" }
  end
  function decor.info(id, ...)
    local piece, out = self.pieces[id], info(id, ...)
    if piece then out.tiles = { piece.sprite } end
    return out
  end
end

-- On the floor, where nobody is, and not on the player.
function ClerkPlacing:canStand(grid, place)
  return self.engine.Decorations.isBeh(grid.behavior(place.x, place.y), "NORMAL")
    and grid.objectAt(place.x, place.y) == nil
    and not (place.x == place.initialX and place.y == place.initialY)
end

function ClerkPlacing:canGo(piece, grid, place)
  if piece.onWall then return WallThings.fits(self.engine, grid, place.x, place.y) end
  return self:canStand(grid, place)
end

-- Whether a decoration put there would hide what hangs on the wall.
function ClerkPlacing:hides(place, id)
  for _, piece in pairs(self.pieces) do
    local x, y
    if piece.onWall then x, y = self.clerks:spot(piece.id) end
    if x and WallThings.isOver(self.engine.Decorations, place, id, x, y) then return true end
  end
  return false
end

function ClerkPlacing:wrapPutting()
  local decor, base = self.engine.Decorations, self.engine.SecretBase
  local canPlace, record, setDecoration = decor.canPlace, decor.record, base.setDecoration
  function decor.canPlace(grid, place, id)
    if self.pieces[id] then return self:canGo(self.pieces[id], grid, place) end
    return not self:hides(place, id) and canPlace(grid, place, id)
  end
  function decor.record(list, id, x, y)
    local piece = self.pieces[id]
    if not piece then return record(list, id, x, y) end
    self.clerks:put(piece.id, x, y)
  end
  function base.setDecoration(id, ...)
    if self.pieces[id] then return nil end
    return setDecoration(id, ...)
  end
end

-- PUT AWAY, with the cursor on one.
function ClerkPlacing:wrapPutAway()
  local decor = self.engine.Decorations
  local mark, clear, iterate = decor.markForRemoval, decor.clearNonSprites, decor.putAwayIteration
  function decor.markForRemoval(grid, list, x, y)
    local id = self.clerks:at(x, y)
    list.pos[MARKED] = id and decor.encodePos(x, y) or nil
    if not id then return mark(grid, list, x, y) end
    return { { idx = MARKED, width = 1, height = 1 }, clerk = id }
  end
  function decor.clearNonSprites(grid, list, marked)
    if not marked.clerk then return clear(grid, list, marked) end
  end
  function decor.putAwayIteration(list, marked, i)
    if not marked.clerk then return iterate(list, marked, i) end
    if i > 0 then return { done = true } end
    list.pos[MARKED] = nil
    self.clerks:sendAway(marked.clerk)
    return { flagId = 0 }
  end
  -- PUT AWAY is there also with nobody else in the room.
  local hasInUse = decor.hasInUse
  function decor.hasInUse(list) return hasInUse(list) or self.clerks:isAnyHere() end
end

-- Emerald's screen would go on with its list of decorations.
function ClerkPlacing:wrapScreen()
  local screen = self.engine.DecorScreen
  local update = screen.update
  function screen.update(...)
    if self.done and screen.view == "items" then return self:finish() end
    return update(...)
  end
end

function ClerkPlacing:finish()
  local done = self.done
  self.done = nil
  self.engine.DecorScreen.reset()
  self.clerks:showAll()
  done()
end

-- The clerk in hand, from where the player stands.
function ClerkPlacing:take(id)
  local screen, player = self.engine.DecorScreen, self.engine.Player
  self.clerks:hide(id)
  screen.mode = { kind = "place", decor = self:number(id), w = 1, h = 1, initialX = player.cellX,
    initialY = player.cellY, x = player.cellX, y = player.cellY, panX = 0, panY = 0, dx = 0, dy = 0, step = 0,
    blink = 0, solid = false }
end

-- `done()`: when they are in their place, or it is left.
function ClerkPlacing:start(id, session, done)
  local screen, fade = self.engine.DecorScreen, self.engine.Fade
  self.done = done
  screen.open({ session = session, recordSecretBaseVisit = false, text = self.words })
  screen.msg, screen.view, screen.state = nil, nil, "fading"
  screen.scroll, screen.row = 0, 0
  fade.begin(fade.MODE[BLACK], 1, function()
    self:take(id)
    fade.begin(fade.MODE[CLEAR], 1, function() screen.state = "place" end)
  end)
end

function ClerkPlacing:install()
  self:wrapInfo()
  self:wrapPutting()
  self:wrapPutAway()
  self:wrapScreen()
end

return ClerkPlacing
