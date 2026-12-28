-- The battles of Johto from Route 38 to Cianwood City, which go on after those
-- of src/JohtoStory.lua: what a row is, is written there.
local function fight(id, like, party, intro, defeat, title)
  return { id = id, name = id:upper(), like = like, title = title, party = party,
    texts = { intro = intro, defeat = defeat } }
end

local MAN, WOMAN = "SWIMMER♂", "SWIMMER♀"

local CHUCK = {
  id = "chuck", name = "CHUCK", like = "LEADER", front = "chuck", clever = true,
  party = { { "PRIMEAPE", 31, moves = { "LEER", "RAGE", "KARATE_CHOP", "FURY_SWIPES" } },
    { "POLIWRATH", 33, moves = { "HYPNOSIS", "BODY_SLAM", "SURF", "DYNAMIC_PUNCH" } } },
  texts = { intro = "WAHAHA! So you made it this far!\\p"
      .. "I'm tough, I warn you. My POKéMON\nbreak rocks with their bare hands!\\p"
      .. "Now watch this!\\pHnnnng… RAAAAAH!\\p"
      .. "Scared, eh? What do you mean, it has\nnothing to do with POKéMON?\\p"
      .. "…You're right. Let's battle!",
    defeat = "What? How?\nI lost?" },
}

local JASMINE = {
  id = "jasmine", name = "JASMINE", like = "LEADER", front = "jasmine", clever = true,
  party = { { "MAGNEMITE", 34, moves = { "THUNDERBOLT", "SUPERSONIC", "SONIC_BOOM", "THUNDER_WAVE" } },
    { "MAGNEMITE", 34, moves = { "THUNDERBOLT", "SUPERSONIC", "SONIC_BOOM", "THUNDER_WAVE" } },
    { "STEELIX", 37, moves = { "SCREECH", "SUNNY_DAY", "ROCK_THROW", "IRON_TAIL" } } },
  texts = { intro = "…Thank you for what you did at the\nLIGHTHOUSE…\\p"
      .. "But this is something else. Let me\nintroduce myself properly.\\p"
      .. "I'm JASMINE, the LEADER of this GYM.\nI use the STEEL type.\\p"
      .. "…Do you know it? It was discovered\nnot long ago.\\p…Um… May I begin?",
    defeat = "…You're better than I\nam. And kinder, too." },
}

local EUSINE = {
  id = "eusine", name = "EUSINE", like = "PSYCHIC", title = "MYSTIC", front = "eusine", clever = true,
  party = { { "HYPNO", 28 }, { "HAUNTER", 28 }, { "ELECTRODE", 30 } },
  texts = { defeat = "I hate to say it,\nbut you win.", victory = "SUICUNE must have\nseen that!" },
}

return {
  -- Route 38.
  fight("toby", "BIRD KEEPER", { { "DODUO", 25 }, { "DODUO", 26 }, { "DODUO", 26 } },
    "Fly up high, my dear birds!\nUp, up!", "I'd like to fly away\nfrom here right now."),
  fight("harry", "SAILOR", { { "QUAGSIRE", 27 } },
    "I've sailed all the seas, so I know\nPOKéMON of every kind!", "You could fight\nanywhere in the world!"),
  fight("dana", "LASS", { { "FLAAFFY", 27 }, { "PSYDUCK", 27 } },
    "You look good at this. If you are,\ngive me a lesson!", "Oh! So that's how\nit's done."),
  fight("chad", "YOUNGSTER", { { "MR_MIME", 27 } },
    "I learned something new today.\nLet me try it on you!", "I should have\nstudied more…", "SCHOOLBOY"),
  fight("valerie", "BEAUTY", { { "SKIPLOOM", 26 }, { "SKIPLOOM", 26 } },
    "Oh, what a cute TRAINER! Will you let\nme see your POKéMON?", "I'm glad I saw them!"),
  fight("olivia", "BEAUTY", { { "CORSOLA", 27 } },
    "Aren't we beautiful, my POKéMON\nand I?", "We drink MOOMOO MILK\nevery single day."),
  -- Route 39.
  fight("eugene", "SAILOR", { { "POLIWHIRL", 26 }, { "RATICATE", 26 }, { "KRABBY", 27 } },
    "I've just got back to OLIVINE.\nHow about a battle to celebrate?", "Aaaargh!"),
  fight("derek", "GENTLEMAN", { { "PIKACHU", 26 } },
    "Now's my chance to show somebody\nmy PIKACHU!", "And I didn't even\nshow you its tail…", "POKéFAN"),
  fight("ruth", "BEAUTY", { { "PIKACHU", 26 } },
    "Such darlings you have there!\nLet me show you mine!", "I don't mind.\nMine is still cuter.", "POKéFAN"),
  fight("norman", "PSYCHIC", { { "SLOWPOKE", 26 }, { "SLOWPOKE", 28 } },
    "Let me see what your POKéMON have\nin them.", "Ooh. They have a lot\nin them."),
  fight("jaime", "BEAUTY", { { "MEOWTH", 26 } },
    "Hee hee hee… You came just when the\nsun was going down. Let's battle!", "Oh, how sad…", "POKéFAN"),
  -- The lighthouse of Olivine City.
  fight("huey", "SAILOR", { { "POLIWHIRL", 28 }, { "POLIWHIRL", 28 } },
    "Men of the sea never say no to a\ngood fight!", "Glub! I went under!"),
  fight("alfred", "GENTLEMAN", { { "NOCTOWL", 28 } },
    "Hm? This is no place to play, young\nfriend.", "Ah. I see that\nyou weren't playing."),
  fight("theo", "BIRD KEEPER",
    { { "PIDGEOTTO", 27 }, { "PIDGEOTTO", 26 }, { "PIDGEY", 28 }, { "PIDGEOTTO", 26 }, { "PIDGEOTTO", 26 } },
    "What are you here for? If you only\ncame to look, then leave!", "You really are\nworried about it…"),
  fight("preston", "GENTLEMAN", { { "GROWLITHE", 28 }, { "GROWLITHE", 28 } },
    "I travel the world to make my POKéMON\nbetter. Would you help me?", "…Sigh… More training\nfor us, then."),
  fight("terrell", "SAILOR", { { "POLIWHIRL", 28 } },
    "Sailors are kind, and strong. What\nabout you?", "You're both, too!"),
  fight("kent", "SAILOR", { { "KINGLER", 28 }, { "KINGLER", 28 } },
    "JASMINE doesn't even smile these\ndays. She must be so worried.", "Now I can't smile\neither…"),
  fight("connie", "LASS", { { "MARILL", 29 } },
    "I've come to take JASMINE back to her\nGYM. Don't get in my way!", "Aaah! My POKéMON!"),
  fight("ernest", "SAILOR", { { "MACHOKE", 28 }, { "MACHOKE", 28 }, { "POLIWHIRL", 28 } },
    "I came to battle JASMINE, and she\ncan't. You'll have to do!", "Easy, easy!\nYou're too much!"),
  fight("denis", "BIRD KEEPER", { { "FEAROW", 28 }, { "FEAROW", 28 }, { "FEAROW", 28 } },
    "We're high up here. For my birds\nthere's no better place!", "Oops…\nThey came down."),
  -- Routes 40 and 41.
  fight("simon", MAN, { { "TENTACOOL", 29 }, { "TENTACOOL", 29 } },
    "Stretch before you get in the water!\nOne, two! One, two!", "All right, all right!\nI give up!"),
  fight("randall", MAN, { { "SHELLDER", 28 }, { "WARTORTLE", 29 }, { "SHELLDER", 28 } },
    "Young, healthy, and riding on your\nPOKéMON? Swim!", "Glub… I lost."),
  fight("elaine", WOMAN, { { "STARYU", 29 } },
    "To CIANWOOD? A quick battle first,\nthen!", "I lost that one!"),
  fight("paula", WOMAN, { { "STARYU", 28 }, { "SHELLDER", 28 } },
    "Who needs a float? I hold on to my\nPOKéMON!", "Oooh, my head\nis spinning!"),
  fight("charlie", MAN, { { "SHELLDER", 29 }, { "TENTACOOL", 28 }, { "TENTACRUEL", 28 } },
    "The water's warm, and so am I.\nLet's go!", "Yikes! My fingers\nare all wrinkled!"),
  fight("george", MAN, { { "TENTACOOL", 27 }, { "TENTACOOL", 27 }, { "TENTACOOL", 27 }, { "STARYU", 28 },
    { "TENTACOOL", 27 }, { "OCTILLERY", 28 } },
    "I'm a bit tired. If I win, will you\nlend me your POKéMON?", "Pant… pant…"),
  fight("berke", MAN, { { "QWILFISH", 30 } },
    "See the islands behind the\nwhirlpools? They hide something!", "And how did you get\nto be so strong?"),
  fight("kirk", MAN, { { "GYARADOS", 29 }, { "GYARADOS", 29 } },
    "The waves here are wild. They wear\nyou out!", "Now I'm worn out!"),
  fight("mathew", MAN, { { "KINGLER", 30 } },
    "Are you after the secrets of the\nWHIRL ISLANDS?", "You don't get tired!"),
  fight("kaylee", WOMAN, { { "GOLDEEN", 28 }, { "GOLDEEN", 29 }, { "SEAKING", 29 } },
    "I'm off to the WHIRL ISLANDS with my\nfriends, to explore them!", "Oh! That's how?"),
  fight("susie", WOMAN, { { "PSYDUCK", 29 }, { "GOLDEEN", 30 } },
    "You look so elegant, sitting on your\nPOKéMON.", "What a blow…"),
  fight("denise", WOMAN, { { "SEEL", 30 } },
    "Such lovely weather… I was almost\nasleep!", "Now I'm awake!"),
  fight("kara", WOMAN, { { "STARYU", 29 }, { "STARMIE", 29 } },
    "Rest a little on your back, and then\nyou can go on and on.", "You have more breath\nleft than I do."),
  fight("wendy", WOMAN, { { "HORSEA", 29 }, { "HORSEA", 29 } },
    "At night the STARYU come up here, and\nall of them shine.", "Oh, dear…"),
  -- Cianwood City.
  EUSINE,
  fight("yoshi", "BLACK BELT", { { "HITMONLEE", 31 } },
    "My POKéMON and I are friends for\nlife. Nothing can part us!", "This isn't happening!"),
  fight("lao", "BLACK BELT", { { "HITMONCHAN", 31 } },
    "We who train here are afraid of\nnothing!", "Now that\nfrightened me!"),
  fight("nob", "BLACK BELT", { { "MACHOKE", 30 }, { "MACHOKE", 30 } },
    "Enough words. Our fists will do the\ntalking!", "I have no words."),
  fight("lung", "BLACK BELT", { { "PRIMEAPE", 28 }, { "PRIMEAPE", 28 }, { "PRIMEAPE", 30 } },
    "My fists will leave your POKéMON in\npieces!", "I'm the one\nin pieces!"),
  CHUCK,
  JASMINE,
}
