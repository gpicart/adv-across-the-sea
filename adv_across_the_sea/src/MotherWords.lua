-- What is said in the first house of Kanto and of Hoenn, and by Emerald's
-- Match Call, to a player who is not from there (src/Mothers.lua): by the
-- first line of the game's own text.  All of it is written for this mod.
local MotherWords = {}

MotherWords.kanto = {
  ["MOM: {PLAYER}!"] = "{MOM}: {PLAYER}!\nCome in, come in!\\pYou must be tired. Sit down and\nrest for a while.",
  ["MOM: Oh, good! You and your"] = "{MOM}: There! You and\nyour POKéMON look much better.\\p"
    .. "Come again any time!",
  ["{PLAYER}'s house"] = "{KID}'s house",
}

MotherWords.hoenn = {
  ["MOM: How are you doing, {PLAYER}?"] = "{MOM}: Is that you,\n{PLAYER}? Come in!\\p"
    .. "You look a little tired. Why don't\nyou rest here?",
  ["MOM: Take care, honey!"] = "{MOM}: Take care!\nAnd come again any time!",
  ["MOM: Oh? Did DAD give you that BADGE?"] = "{MOM}: Oh! So you won\nthe BADGE of PETALBURG CITY!\\p"
    .. "Then I have something for you, too!",
  ["MOM: What is that, honey? A POKéNAV?"] = "{MOM}: A POKéNAV? And\nDEVON gave it to you?\\p"
    .. "Then take my number! It's good to\nknow somebody in every town.\\p… … …",
  ["Registered MOM"] = "Registered {MOM}\nin the POKéNAV.",
  ["I'd better get back to PETALBURG GYM."] = "I have to go back to my GYM.\nThanks for looking after the house.",
  ["MOM: That DAD of yours…"] = "{MOM}: Did you see\nthat?\\p"
    .. "He's home for once, and all he talks\nabout is POKéMON.\\pHe could have stayed for dinner!",
  ["MOM: Is that a breaking news story?"] = "{MOM}: Oh? They have\nnews on TV.",
  ["MOM: {PLAYER}, did you catch that?"] = "{MOM}: {PLAYER}, did\nyou hear it?\\p"
    .. "What color did they say that the\nPOKéMON was?",
  ["MOM: Well, isn't that something!"] = "{MOM}: Imagine that!\nA POKéMON that nobody knows!",
  ["{PLAYER}'s HOUSE"] = "{KID}'s HOUSE",
  -- Her calls.  The last is what Match Call and the television call her.
  ["MOM: Your father and you…"] = "{MOM}: Hi, {PLAYER}!\nHow is your journey?\\p"
    .. "You and {KID} would talk about\nPOKéMON all day long.\\p"
    .. "I like the ones that help me carry\nthe shopping!",
  ["MOM: Hi, {PLAYER}!"] = "{MOM}: Hi, {PLAYER}!\\p"
    .. "NORMAN has shut himself up in his\nGYM. He only comes home to eat!\\p"
    .. "I think he can't forget that he lost\nto you.",
  ["MOM: {PLAYER}…"] = "{MOM}: {PLAYER}! How\nnice of you to call!\\p"
    .. "All is well here, and the house is\nvery quiet.\\pIf you meet {KID}, say hello!",
  ["MOM"] = "{MOM}",
}

return MotherWords
