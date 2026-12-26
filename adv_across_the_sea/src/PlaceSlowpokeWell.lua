-- The well of the SLOWPOKE, where TEAM ROCKET cuts off their tails.
local TOWN = "JO_AZALEA_TOWN"

-- The last of them has lost: KURT comes to, and takes the player home.
local OVER = {
  { "say", "TEAM ROCKET broke up in KANTO, yes.\nBut some of us never went home.\\p"
    .. "We'll be back, you'll see.\nAnd not to sell tails!" },
  { "sound", "SE_EXIT" },
  { "leave", "rocket1" }, { "leave", "rocket2" }, { "leave", "rocket3" }, { "leave", "rocket4" },
  { "set", "ROCKETS_GONE" },
  { "clear", "SLOWPOKE_AWAY" },
  { "var", "AZALEA", 1 },
  { "say", "KURT: Well done, {PLAYER}!\nThey ran like RATTATA.\\p"
    .. "My back is better, too.\nLet's get out of this hole." },
  { "var", "WELL", 2 },
  { "set", "KURT_IN_WELL" },
  { "clear", "KURT_OUT" },
  { "go", "JO_KURTS_HOUSE", 4, 5 },
}

return {
  id = "JO_SLOWPOKE_WELL_B1F",
  mapType = 4,
  song = "MUS_RG_ROCKET_HIDEOUT",
  border = "#",
  grid = [[
    ############################
    ############################
    ############################
    ############################
    ############################
    ##############ccccc#########
    ######cccccc##ccccc#########
    ######cc*ccc##ccccc#########
    ######c*cccc###c##c#########
    ######c*cccc###c##c#########
    ######cc*ccccccc*ccc########
    ######*c**********cc########
    ######cc****######cc########
    ######c*****######cc########
    ######c*##########cc########
    ######c*##########*c########
    ######OO######OOOOcccc######
    ######OO######OOOOcccc######
    ######OOOOOO**OOOOcccc######
    ######OOOOOO**OOOOcccc######
    ############################
    ############################
    ############################
    ############################
    ############################
    ############################
  ]],
  things = { { "ladderUp", 21, 19 } },
  doors = { { 21, 19, "ladder", to = TOWN, at = 6 } },
  people = {
    { "kurt", 20, 18, "up", hidden = "KURT_IN_WELL", talk = {
      { "say", "KURT: {PLAYER}! The one up there ran\noff when I shouted at him.\\p"
        .. "Then I fell down the well. My back!\nI can't move.\\p"
        .. "If I could, they'd know who KURT is…\\p"
        .. "You'll have to do it for me.\nShow them what you're made of!" },
    } },
    { "OBJ_EVENT_GFX_ROCKET_M", 19, 11, "down", name = "rocket1", hidden = "ROCKETS_GONE", trainer = "rocket1",
      sight = 4, talk = { { "say", "Of course we sell them.\nTEAM ROCKET does it all for money!" } } },
    { "OBJ_EVENT_GFX_ROCKET_M", 9, 10, "right", name = "rocket2", hidden = "ROCKETS_GONE", trainer = "rocket2",
      sight = 5, talk = { { "say", "Leave the tails alone? And what do we\nlive on, then?" } } },
    { "OBJ_EVENT_GFX_ROCKET_F", 14, 7, "right", name = "rocket3", hidden = "ROCKETS_GONE", trainer = "rocket3",
      sight = 5, talk = { { "say", "They grow back in no time!\nWhat's wrong with that?" } } },
    { "OBJ_EVENT_GFX_ROCKET_M", 9, 6, "down", name = "rocket4", hidden = "ROCKETS_GONE", trainer = "rocket4",
      won = OVER, talk = { { "say", "We'll be back…" } } },
    { "OBJ_EVENT_GFX_SLOWPOKE", 10, 6, "down", name = "slowpoke1", hidden = "ROCKETS_GONE", talk = {
      { "say", "It's a SLOWPOKE without a tail.\nIt doesn't seem to have noticed." },
    } },
    { "OBJ_EVENT_GFX_SLOWPOKE", 11, 8, "left", name = "slowpoke2", hidden = "ROCKETS_GONE", talk = {
      { "say", "A SLOWPOKE without a tail. There's a\nletter tied to it. Read it?\\p"
        .. "“Look after grandpa and the SLOWPOKE.\nI'll write again soon. Dad.”" },
    } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 14, 6, "down", name = "ball1", hidden = "WELL_POTION",
      found = "ITEM_SUPER_POTION" },
  },
  signs = {},
  scenes = {},
}
