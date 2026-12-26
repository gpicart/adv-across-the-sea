-- What Professor Elm says before a story that begins in Johto, by the name of
-- what Professor Birch says at that moment in Emerald.
local POKEMON = "And this is MARILL. A POKéMON!"
local PAUSE = 96 -- frames, while it comes out of its BALL

local ElmWords = {
  gText_Birch_Welcome = "Hello! Sorry, I was miles away!\\pI come down to the shore when I need\nto think. I'm ELM.\\p"
    .. "People call me the POKéMON\nPROFESSOR of JOHTO.\\p",
  gText_Birch_MainSpeech = "They live with us all over the world:\nin the grass, in caves, in the sea.\\p"
    .. "Some people play with them, and some\ntrain them for battle.\\p"
    .. "I want to know what they learn from\nus… and what we learn from them.\\p",
  gText_Birch_AndYouAre = "But I do go on. And you are?\\p",
  gText_Birch_BoyOrGirl = "Let me see…",
  gText_Birch_WhatsYourName = "What was your name again?\nI'm terrible with names.",
  gText_Birch_SoItsPlayer = "{PLAYER}. Did I get it right?",
  gText_Birch_YourePlayer = "Of course! You're {PLAYER}, from\nnext door!\\pMARILL remembered. I didn't.\\p",
  gText_Birch_AreYouReady = "{PLAYER}, your story begins in\nNEW BARK TOWN.\\p"
    .. "The wind there always brings\nsomething new. Today it's your turn!\\p"
    .. "Come and see me in my laboratory.\nThere's something I want to ask you.\\p",
}

-- As the engine keeps a text; nil for one that he does not say.
function ElmWords.of(name, textIR)
  if name == "gText_ThisIsAPokemon" then
    return { { t = "text", s = POKEMON }, { t = "ext", cmd = 8, args = { PAUSE } }, { t = "para" }, { t = "eos" } }
  end
  return type(ElmWords[name]) == "string" and textIR.fromAscii(ElmWords[name]) or nil
end

return ElmWords
