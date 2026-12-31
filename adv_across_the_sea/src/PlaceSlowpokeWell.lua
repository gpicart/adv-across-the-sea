-- The well of the SLOWPOKE, where TEAM ROCKET cuts off their tails.  Over its
-- water is the way down to src/PlaceWellDeep.lua.
local TOWN = "JO_AZALEA_TOWN"

-- PROTON, who gives the orders here, has lost: KURT comes from the ladder,
-- looks at the two SLOWPOKE, and takes the player home.  Who talked to PROTON
-- from his side leaves KURT his way.
local OVER = {
  { "say", "PROTON: TEAM ROCKET broke up in KANTO,\nyes. But some of us never went home.\\p"
    .. "We'll be back, and not to sell tails!\nI won't forget your face." },
  { "dark", { "sound", "SE_EXIT" },
    { "leave", "rocket1" }, { "leave", "rocket2" }, { "leave", "rocket3" }, { "leave", "protonWell" } },
  { "set", "ROCKETS_GONE" },
  { "clear", "SLOWPOKE_AWAY" },
  { "var", "AZALEA", 1 },
  { "place", "kurt", 18, 8 },
  { "ifFacing", "right", yes = { { "walk", "player", "right", "down" } } },
  { "walk", "player", "look right" },
  { "walk", "kurt", "left", "left", "left", "down", "down", "left", "left", "left", "left", "up", "left", "up", "up",
    "look left" },
  { "say", "KURT: Well done, {PLAYER}! They ran\npast me like RATTATA.\\p"
    .. "But first, let me see the SLOWPOKE." },
  { "walk", "kurt", "look up", "wait" },
  { "cry", "SLOWPOKE" },
  { "say", "KURT: This one is yawning!\nIt hasn't noticed a thing." },
  { "walk", "kurt", "down", "look right", "wait" },
  { "cry", "SLOWPOKE" },
  { "say", "KURT: And you, my friend? Your tail…\\p"
    .. "It's a clean cut. It will grow back.\nThey'll both be fine!" },
  { "walk", "kurt", "up", "look left" },
  { "say", "KURT: It's all thanks to you, {PLAYER}.\\pMy back is better, too.\nLet's get out of this hole." },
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
    ############################
    ######ccccccEuuuuuu#########
    ######cc*cccEuuuuuu#########
    ######c*ccccEuuuuuu#########
    ######c*ccccEEEnEEn#########
    ######cc*ccccccc*ccc########
    ######*c**********cc########
    ######cc****EuuuuEcc########
    ######c*****EuuuuEcc########
    ######c*EuuuuuuuuEcc########
    ######c*EuuuuEEEEE*c########
    ######OOEuuuuEOOOOcccc######
    ######OOEEEnEEOOOOcccc######
    ######OOOOOc**OOOOcccc######
    ######OOOOOO**OOOOcccc######
    ############################
    ############################
    ############################
    ############################
    ############################
    ############################
  ]],
  things = { { "ladderUp", 21, 18 }, { "ladderDown", 11, 15 } },
  doors = {
    { 21, 18, "ladder", to = TOWN, at = 6 },
    { 11, 15, "ladder", to = "JO_SLOWPOKE_WELL_B2F", at = 1 },
  },
  people = {
    { "kurt", 20, 18, "up", hidden = "KURT_IN_WELL", talk = {
      { "say", "KURT: {PLAYER}! The one up there ran\noff when I shouted at him.\\p"
        .. "Then I fell down the well. My back!\nI can't move.\\p"
        .. "If I could, they'd know who KURT is…\\p"
        .. "You'll have to do it for me.\nShow them what you're made of!" },
    } },
    { "OBJ_EVENT_GFX_ROCKET_M", 19, 11, "down", name = "rocket1", hidden = "ROCKETS_GONE", trainer = "rocket1",
      sight = 3, talk = { { "say", "Of course we sell them.\nTEAM ROCKET does it all for money!" } } },
    { "OBJ_EVENT_GFX_ROCKET_M", 9, 10, "right", name = "rocket2", hidden = "ROCKETS_GONE", trainer = "rocket2",
      sight = 2, talk = { { "say", "Leave the tails alone? And what do we\nlive on, then?" } } },
    { "OBJ_EVENT_GFX_ROCKET_F", 14, 8, "right", name = "rocket3", hidden = "ROCKETS_GONE", trainer = "rocket3",
      sight = 1, talk = { { "say", "They grow back in no time!\nWhat's wrong with that?" } } },
    { "proton", 9, 6, "down", name = "protonWell", hidden = "ROCKETS_GONE", trainer = "protonWell",
      won = OVER, talk = { { "say", "PROTON: We'll be back…" } } },
    { "OBJ_EVENT_GFX_SLOWPOKE", 10, 6, "down", name = "slowpoke1", hidden = "ROCKETS_GONE", talk = {
      { "cry", "SLOWPOKE" },
      { "say", "It's a SLOWPOKE without a tail.\nIt doesn't seem to have noticed." },
    } },
    { "OBJ_EVENT_GFX_SLOWPOKE", 11, 8, "left", name = "slowpoke2", hidden = "ROCKETS_GONE", talk = {
      { "cry", "SLOWPOKE" },
      { "say", "A SLOWPOKE without a tail. There's a\nletter tied to it. Read it?\\p"
        .. "“Look after grandpa and the SLOWPOKE.\nI'll write again soon. Dad.”" },
    } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 14, 7, "down", name = "ball1", hidden = "WELL_POTION",
      found = "ITEM_SUPER_POTION" },
    { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", 7, 6, "down", name = "boulder" },
  },
  signs = {},
  scenes = {},
}
