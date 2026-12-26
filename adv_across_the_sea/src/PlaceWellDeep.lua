-- Under the SLOWPOKE WELL: a lake, and someone who waits by it for a SLOWPOKE
-- to evolve, with a KING'S ROCK to spare.
local WAITS = {
  { "ifSet", "KINGS_ROCK_GIVEN", yes = {
    { "say", "SLOWPOKE yawned on MONDAY.\\pI wrote it down. It could be the\nfirst sign!" },
  }, no = {
    { "say", "Shhh! I'm watching the SLOWPOKE.\nAny day now, one will evolve.\\p"
      .. "I found out why it takes so long! With\na KING'S ROCK on its head, it's a\\l"
      .. "SHELLDER that bites, and not only its\\ltail.\\p"
      .. "Trade it away with the rock, and see\nwhat comes out. I have two. Here!" },
    { "item", "ITEM_KINGS_ROCK" },
    { "set", "KINGS_ROCK_GIVEN" },
  } },
}

return {
  id = "JO_SLOWPOKE_WELL_B2F",
  mapType = 4,
  song = "MUS_RG_MT_MOON",
  border = "#",
  grid = [[
    ####################
    ####################
    ##EuuuuEOOOOOO######
    ##EuuuuEOOOOOO######
    ##EuuuuEEuuuuuuuuE##
    ##EuuuuEEuuuuuuuuE##
    ##EuuuuEEuuuuuuuuE##
    ##EEEnEEEEEnEEEEEE##
    ##OOOc****ccOOOOOO##
    ##OOOO****OOOOOOOO##
    ##OOOOEuuuuEOOOOOO##
    ##OOOOEuuuuEOOOOOO##
    ##OOOOEuuuuEOOOO**##
    ##OOOOEEEnEEOOOO**##
    ##OOOOOOOcOOOOOO####
    ##OOOOOOOOOOOOOO####
    ####################
    ####################
  ]],
  things = { { "ladderUp", 8, 11 } },
  doors = { { 8, 12, "ladder", to = "JO_SLOWPOKE_WELL_B1F", at = 2 } },
  people = {
    { "OBJ_EVENT_GFX_GYM_GUY", 5, 4, "down", name = "waiter", talk = WAITS },
    { "OBJ_EVENT_GFX_ITEM_BALL", 15, 5, "down", name = "ball1", hidden = "WELL_TM", found = "ITEM_TM18" },
  },
  signs = {},
  scenes = {},
}
