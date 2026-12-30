-- What HIRE sells for a home that is nobody who works there: put in its place
-- as a clerk is (src/ClerkPlacing.lua), on the wall or on the floor, and paid
-- once for all the homes.
local folder = (...):gsub("[^.]+$", "")
local BaseArt = require(folder .. "BaseArt")

local HomeThings = {}

-- Only the SECRET BASES have it: the way to their yard (src/BaseDoor.lua).
-- `ask` has room for the price; `cant` is said where it does not fit.
HomeThings.DOOR = { id = "door", name = "YARD DOOR", title = "YARD DOOR", price = 10000, who = BaseArt.DOOR,
  isThing = true, onWall = true, lowered = BaseArt.LIGHT,
  words = "On a wall of any base. Leads to a yard with a garden and a pen.",
  ask = "Have a door to a yard of your own made for %s?",
  thanks = "Done! Now choose the wall it goes on.", cant = "It goes on a free wall, with\nroom before it." }

-- The two that every home can have.  `needs` is a win at a LEAGUE.
HomeThings.POSTER = { id = "poster", name = "WIN POSTER", title = "WIN POSTER", price = 3000, who = BaseArt.POSTER,
  isThing = true, onWall = true, needsWin = true, talk = { { "await", "homeWins" } },
  words = "Every LEAGUE you win, with the team that did it.",
  ask = "Have a poster of your wins printed for %s?",
  thanks = "Done! Now choose the wall it goes on.", cant = "It goes on a free wall, with\nroom before it." }
HomeThings.JUKEBOX = { id = "jukebox", name = "JUKEBOX", title = "JUKEBOX", price = 10000, who = BaseArt.JUKEBOX,
  isThing = true, talk = { { "await", "homeSongs" } },
  words = "Pick the song of the room. It plays each time you come in.",
  ask = "Have a JUKEBOX brought for %s?",
  thanks = "Done! Now choose where it goes.", cant = "There is no room for it there." }

HomeThings.EVERYWHERE = { HomeThings.POSTER, HomeThings.JUKEBOX }

return HomeThings
