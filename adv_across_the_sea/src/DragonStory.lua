-- What the clan of the dragons wants to know of who beat CLAIR, and how she
-- has to give the badge after all.
local folder = (...):gsub("[^.]+$", "")
local DragonGift = require(folder .. "DragonGift")

local DragonStory = {}

-- Whoever talks to the MASTER from one of his sides goes in front of his table.
local IN_FRONT = { "ifFacing", "right", yes = {
  { "walk", "player", "left", "left", "down", "down", "right", "right", "right", "look up" },
}, no = { { "ifFacing", "left", yes = {
  { "walk", "player", "right", "down", "down", "left", "left", "look up" },
} } } }

local PASSED = {
  { "say", "Hm… I see…\\pYou care about POKéMON with all your\nheart. That's worth a lot!\\p"
    .. "{PLAYER}, don't ever lose that. It will\ntake you through the LEAGUE." },
  IN_FRONT,
  { "walk", "player", "!", "look down" },
  { "sound", "SE_EXIT" },
  { "clear", "CLAIR_OFF_SHRINE" },
  { "appear", "clair" },
  { "walk", "clair", "up", "up", "up", "up", "up", "look right" },
  { "walk", "player", "look left" },
  { "say", "CLAIR: So how did it go? There's no\npoint in asking, is there?\\pYou failed." },
  { "walk", "clair", "wait", "wait" },
  { "say", "CLAIR: …What? You passed?" },
  { "walk", "clair", "!", "left", "look right" },
  { "say", "CLAIR: That's not true!\\pNot even I have been approved yet!" },
  { "walk", "master", "left", "left", "look down" },
  { "walk", "clair", "look up" },
  { "say", "MASTER: CLAIR!\\p"
    .. "This child has skill, and heart, too.\nThere's nothing to object to!\\p"
    .. "Admit that you lost, and hand over the\nRISINGBADGE!\\p"
    .. "…Or shall I tell LANCE about this?" },
  { "walk", "clair", "!", "wait", "right" },
  { "say", "CLAIR: I… I understand…\\pHere. This is the RISINGBADGE…\\pCome on! Take it!" },
  { "got", "{PLAYER} received the\nRISINGBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "RISING_BADGE" },
  { "say", "CLAIR: With it your POKéMON can climb\na WATERFALL.\\p"
    .. "And all of them will know what kind of\nTRAINER you are, and obey you." },
  { "walk", "master", "right", "right", "look down" },
  { "walk", "player", "look up" },
  { "walk", "clair", "look up" },
  { "say", "MASTER: CLAIR… Think about what this\nchild has, and you don't." },
  { "walk", "clair", "wait", "down", "down", "down", "down", "down" },
  { "sound", "SE_EXIT" },
  { "leave", "clair" },
  { "set", "CLAIR_OFF_SHRINE" },
  { "set", "CLAIR_OFF_GYM" },
  { "var", "DRAGONS", 2 },
}

-- Each with the answer the MASTER hopes for.
local QUESTIONS = {
  { "Are POKéMON tools for you?", "no" },
  { "Does trust between you and your\nPOKéMON help you to win?", "yes" },
  { "Would you rather battle only those who\nare weaker than you?", "no" },
  { "Is love what matters most in raising\nthem?", "yes" },
  { "There are strong ones and weak ones.\nAre the strong worth more?", "no" },
}

-- He remembers it when he chooses the DRATINI.
local WRONG = {
  { "set", "MASTER_DOUBTED" },
  { "say", "Hah? I didn't quite catch that…\\pThink about it calmly, and then come\nand tell me again." },
}

-- One after the other: a wrong answer ends the talk.
local function test()
  local steps = PASSED
  for i = #QUESTIONS, 1, -1 do
    local ask = { "ask", QUESTIONS[i][1], yes = WRONG, no = WRONG }
    ask[QUESTIONS[i][2]] = steps
    steps = { ask }
  end
  table.insert(steps, 1, { "say", "Hm… Welcome. There's no need to tell\nme why you've come.\\p"
    .. "CLAIR sent you, didn't she? That girl\nis a handful…\\p"
    .. "I'm sorry, but I have to test you.\nDon't worry: a few questions. Ready?" })
  return steps
end

local GIFT = {
  { "say", "Hm… You come at just the right time.\nI have something for you.\\p"
    .. "Take this DRATINI, as a proof that I\nsee your worth." },
  { "ifSet", "MASTER_DOUBTED", yes = { { "call", "dragonGift", DragonGift.PLAIN } },
    no = { { "call", "dragonGift", DragonGift.SWIFT } } },
  { "mon", "DRATINI", 15, yes = {
    { "got", "{PLAYER} received a\nDRATINI!" },
    { "var", "DRAGONS", 4 },
    { "say", "DRAGON POKéMON are the sign of our\nclan.\\pYou've shown that you can be trusted\nwith one." },
  }, no = {
    { "say", "Hm? You have no room for it. I'll keep\nit for you." },
  } },
}

DragonStory.MASTER = {
  { "ifIs", "DRAGONS", 1, yes = test(), no = {
    { "ifIs", "DRAGONS", 3, yes = GIFT, no = {
      { "ifIs", "DRAGONS", 4, yes = {
        { "say", "CLAIR learned something important\nthanks to you.\\pAs her grandfather, I thank you." },
      }, no = {
        { "say", "Come back whenever you like." },
      } },
    } },
  } },
}

-- Outside, when the player comes out with the badge: she waits there, and
-- stays by the water until the player is gone.
DragonStory.WAITS = { { "ifIs", "DRAGONS", 2, yes = { { "clear", "CLAIR_OFF_DEN" } }, no = {} } }
DragonStory.SORRY = {
  { "walk", "clair", "right", "right", "right", "right" },
  { "walk", "player", "look left" },
  { "say", "CLAIR: I'm sorry about before.\\pTake this. Let it be my apology." },
  { "item", "ITEM_TM02" },
  { "say", "CLAIR: It's DRAGON CLAW. And no, it's\ngot nothing to do with my nails!\\p"
    .. "If you don't want it, don't take it." },
  { "say", "CLAIR: What are you waiting for?\nAren't you going to the LEAGUE?\\p"
    .. "Go back to NEW BARK TOWN. The way is\nto the east of it, over the sea.\\p"
    .. "And don't you dare lose there! I'd\nfeel even worse about losing to you.\\p"
    .. "Give it all you've got." },
  { "walk", "clair", "left", "left", "left", "left" },
  { "set", "CLAIR_OFF_DEN" },
  { "clear", "CLAIR_OFF_GYM" },
  { "var", "DRAGONS", 3 },
}

return DragonStory
