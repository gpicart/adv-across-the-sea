-- The battles of MT. MORTAR, as those of src/HillFights.lua: what a row is, is
-- written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat)
  return { id = id, name = id:upper(), like = like, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("miller", "POKéMANIAC", { { "NIDOKING", 28 }, { "NIDOQUEEN", 28 } },
    "Bow down! You're before a KING and a\nQUEEN, and before me, who feeds them!",
    "The crown fell off!"),
  fight("markus", "POKéMANIAC", { { "SLOWPOKE", 30 } },
    "My SLOWPOKE pushes boulders! It has\nbeen thinking about this one since\\lMONDAY. Will you wait with us?",
    "It has just noticed\nthat you are here."),
  fight("hugh", "POKéMANIAC", { { "SEADRA", 43 } },
    "You came up the waterfall, too! Then\nlet's see who swims better!", "All washed up!"),
  -- His gift comes after it (src/PlaceMtMortar.lua).
  { id = "kiyo", name = "KIYO", like = "BLACK BELT", title = "KARATE KING", clever = true,
    party = { { "HITMONLEE", 40 }, { "HITMONCHAN", 40 } },
    texts = { intro = "Hwaaah!", defeat = "Waaargh! I'm\nbeaten!",
      victory = "Your POKéMON swim better than they\nfight. Come back when they do both!" } },
}
