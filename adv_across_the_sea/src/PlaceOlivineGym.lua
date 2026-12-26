-- The GYM of Olivine City, all of steel (src/SteelFloor.lua).  JASMINE is only
-- in it once AMPHY is well.
local RadioNews = require((...):gsub("[^.]+$", "") .. "RadioNews")

local GIVES = {
  { "say", "JASMINE: …Um… Please take this,\ntoo…" },
  { "item", "ITEM_TM23" },
  { "set", "JASMINE_TM" },
  { "say", "JASMINE: …It teaches IRON TAIL." },
}

local WON = {
  { "say", "JASMINE: …By the rules of the LEAGUE,\nthis BADGE is yours now." },
  { "got", "{PLAYER} received the\nMINERALBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "MINERAL_BADGE" },
  { "say", "JASMINE: With it, everybody will know\nhow well your POKéMON resist." },
}
for _, step in ipairs(GIVES) do WON[#WON + 1] = step end
WON[#WON + 1] = RadioNews.after("JASMINE: …The RADIO TOWER? That's in\nGOLDENROD CITY…\\p"
  .. "…Please, be careful.")

return {
  id = "JO_OLIVINE_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { walls = "laboratory", width = 13, height = 17 },
  things = { { "steelRoom", 0, 0 }, { "steelColumn", 1, 4 }, { "steelColumn", 11, 4 }, { "steelColumn", 2, 9 },
    { "steelColumn", 10, 9 }, { "mat", 5, 16 } },
  doors = { { 6, 16, "down", to = "JO_OLIVINE_CITY", at = 3 } },
  people = {
    { "jasmine", 6, 4, "down", hidden = "JASMINE_OFF_GYM", trainer = "jasmine", won = WON, talk = {
      { "ifSet", "JASMINE_TM", yes = {
        { "say", "JASMINE: Um… I'm not good at saying\nthis, but…\\p…Good luck." },
      }, no = GIVES },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 8, 14, "left", name = "guide", talk = {
      { "ifSet", "MINERAL_BADGE", yes = {
        { "say", "What a battle! So that's the STEEL\ntype. I'd never seen it up close!" },
      }, no = { { "ifIs", "AMPHY", 2, yes = {
        { "say", "JASMINE uses the STEEL type, which is\nquite new.\\p"
          .. "Fire, fists and earth, I'd say. But I\nhardly know it myself!" },
      }, no = {
        { "say", "JASMINE, the LEADER, isn't here.\\p"
          .. "She's at the LIGHTHOUSE, looking after\na sick POKéMON.\\p"
          .. "A good TRAINER has a heart, too." },
      } } } },
    } },
  },
  signs = {},
}
