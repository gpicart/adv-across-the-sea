-- The three sisters of Route 34's beach, which is only got to over the water:
-- what a row is, is written in src/JohtoStory.lua.
local function sister(id, party, intro, defeat)
  return { id = id, name = id:upper(), like = "COOLTRAINER", woman = true, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  sister("irene", { { "GOLDEEN", 22 }, { "SEAKING", 24 } }, "Eek! Somebody found our beach!",
    "Oh, no!\nYou're so strong!"),
  sister("jenn", { { "STARYU", 24 }, { "STARMIE", 26 } }, "You'll pay for what you did to IRENE!",
    "I'm sorry, IRENE.\nI tried!"),
  sister("kate", { { "SHELLDER", 26 }, { "CLOYSTER", 28 } }, "Those are my little sisters that you\nmade cry!",
    "I lost? Me?"),
}
