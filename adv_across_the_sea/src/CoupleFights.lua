-- The battles of Johto against two who are one trainer, after all the others:
-- people its own games don't have, of the kinds that Kanto has.  What a row
-- is, is written in src/JohtoStory.lua.
return {
  { id = "tializ", name = "TIA & LIZ", like = "TWINS", party = { { "PARAS", 13 }, { "ODDISH", 13 } },
    few = "TIA: Where's your other POKéMON?\\pLIZ: There are two of us, you know!",
    texts = { intro = "TIA: We found the way out!\\pLIZ: I found it. You can go if you\nbeat us!",
      defeat = "TIA & LIZ: Now we're\nlost again!" } },
  { id = "leofay", name = "LEO & FAY", like = "YOUNG COUPLE", party = { { "YANMA", 15 }, { "SUNFLORA", 15 } },
    few = "LEO: One POKéMON? This is a walk for\ntwo.\\pFAY: Come back with a friend for it!",
    texts = { intro = "LEO: Our first walk in the park!\\pFAY: And our first battle together.\nHere we go!",
      defeat = "LEO & FAY: It was\nlovely anyway!" } },
  { id = "nelsam", name = "NEL & SAM", like = "SIS AND BRO", party = { { "CHINCHOU", 20 }, { "STARYU", 20 } },
    few = "NEL: We go two at a time.\\pSAM: So you need two POKéMON!",
    texts = { intro = "NEL: Stay close to me, SAM!\\pSAM: You stay close! There's somebody\nto battle!",
      defeat = "NEL & SAM: We're\ntelling Mom!" } },
  { id = "umagus", name = "UMA & GUS", like = "CRUSH KIN", party = { { "HITMONTOP", 20 }, { "MACHOP", 19 } },
    few = "UMA: One against two isn't fair.\\pGUS: And we fight fair. Bring two!",
    texts = { intro = "UMA: The KARATE KING trains down\nthere, so we train up here!\\pGUS: Hwaaah!",
      defeat = "UMA & GUS: One more\nthousand squats!" } },
  { id = "maxzoe", name = "MAX & ZOE", like = "COOL COUPLE", party = { { "HOUNDOOM", 38 }, { "LANTURN", 38 } },
    few = "MAX: Two POKéMON at least.\\pZOE: The LEAGUE is no place for fewer!",
    texts = { intro = "MAX: Eight BADGES, and so close to\nthe LEAGUE!\\pZOE: Let's see if you belong here.",
      defeat = "MAX & ZOE: Go on.\nYou belong there." } },
}
