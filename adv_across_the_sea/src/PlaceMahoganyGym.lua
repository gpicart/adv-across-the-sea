-- The GYM of Mahogany Town: a frozen lake (src/IceFloor.lua).  The
-- trainers stop the player as the rocks do, so they never leave their cell.
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local RadioNews = require(folder .. "RadioNews")

local GIVES = {
  { "say", "PRYCE: And this is a present from me." },
  { "item", "ITEM_TM07" },
  { "set", "PRYCE_TM" },
  { "say", "PRYCE: It holds HAIL. Ice falls from\nthe sky and hurts whoever isn't used\\lto it.\\p"
    .. "That's how hard winter is." },
}

local WON = {
  { "say", "PRYCE: Your will is strong. With it\nyou'll get over whatever comes.\\p"
    .. "You're worthy of this BADGE." },
  { "got", "{PLAYER} received the\nGLACIERBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "GLACIER_BADGE" },
  { "say", "PRYCE: With it, whirlpools won't stop\nwho carries the SEA CHARM." },
}
for _, step in ipairs(GIVES) do WON[#WON + 1] = step end
WON[#WON + 1] = RadioNews.after("PRYCE: What was that? The RADIO TOWER\nof GOLDENROD CITY?\\p"
  .. "…You're thinking of going, aren't you?\nThen don't waste any time.")

local function skater(who, name, x, y, facing, says)
  return { who, x, y, facing, name = name, trainer = name, sight = 1, talk = says }
end

local SECRET = {
  { "ask", "I know PRYCE's secret. Do you want\nto know it?", yes = {
    { "say", "Every day he sits under a waterfall\nto train his mind.\\pAt his age! In winter, too!" },
  }, no = {
    { "say", "No? Your loss. Brrr!" },
  } },
}

return {
  id = "JO_MAHOGANY_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { open = HoleFloor.COLOR, width = 26, height = 20 },
  things = { { "iceRoom", 0, 0 }, { "snowFir", 10, 14 }, { "snowFir", 13, 14 }, { "gymMat", 12, 18 } },
  doors = {
    { 12, 18, "down", to = "JO_MAHOGANY_TOWN", at = 4 },
    { 13, 18, "down", to = "JO_MAHOGANY_TOWN", at = 4, aside = true },
  },
  people = {
    { "pryce", 13, 4, "down", trainer = "pryce", won = WON, talk = {
      { "ifSet", "PRYCE_TM", yes = {
        { "say", "PRYCE: When the snow melts, spring\ncomes.\\p"
          .. "You and your POKéMON have many years\nahead. Look after that time!" },
      }, no = GIVES },
    } },
    skater("OBJ_EVENT_GFX_COOLTRAINER_F", "roxanne", 12, 7, "down", {
      { "say", "If you want to get to PRYCE, think\nfirst, and slide later." },
    }),
    skater("OBJ_EVENT_GFX_COOLTRAINER_F", "clarissa", 17, 18, "up", {
      { "say", "I shouldn't have shown off how well\nI ski…" },
    }),
    skater("OBJ_EVENT_GFX_COOLTRAINER_M", "ronald", 8, 18, "up", {
      { "say", "There's a move that POKéMON can use\nwhile they're frozen, I think." },
    }),
    skater("OBJ_EVENT_GFX_COOLTRAINER_M", "brad", 13, 10, "down", {
      { "say", "This GYM is the best. I love sliding\naround with my POKéMON!" },
    }),
    skater("OBJ_EVENT_GFX_COOLTRAINER_M", "douglas", 10, 5, "right", SECRET),
    { "OBJ_EVENT_GFX_GYM_GUY", 15, 16, "down", name = "guide", talk = {
      { "ifSet", "GLACIER_BADGE", yes = {
        { "say", "PRYCE is something else, but you…!\\p"
          .. "That battle was so hot that I forgot\nthe cold!" },
      }, no = {
        { "say", "PRYCE has been a TRAINER for fifty\nyears, and he uses the ICE type.\\p"
          .. "Fire, rock, steel and fists will do.\nMelt him!" },
      } },
    } },
  },
  signs = {},
}
