-- What the contacts of Kanto and Johto say when they are called.  All of it
-- is written for this mod.
--
--   mother     by how many badges of her region the player has, and
--              `champion`: where to go next
--   otherMother
--              the same, when she is not the player's (src/Mothers.lua): only
--              what she says in another way
--   professor  `count`, and then by how much of the region's POKéDEX is
--              caught: the last row whose `from` (a share) is reached
--   mapmaker   by the meeting he waits at (src/MapmakerRoad.lua), or by how
--              far his map is; `battle` is where he can be fought
--   buena      whether her PASSWORD of the day was told
--   dayCare    whoever has the player's POKéMON: how each has grown, how two of
--              them get along (the last row whose `from`, a score of the
--              game's, is reached), and `gives`, with their number
local PhoneWords = {}

PhoneWords.mother = {
  kanto = {
    [0] = "Hello, {PLAYER}! Are you eating well?\\pPEWTER CITY is north of VIRIDIAN\nFOREST. It has the first GYM!",
    "Your first BADGE! I told all PALLET!\\pCERULEAN CITY is on the other side\nof MT. MOON. Take a jacket!",
    "Two BADGES! You're so grown up.\\pThere's a GYM by the sea, too, in\nVERMILION CITY. Look at the ships!",
    "Three already? My, my!\\pThey say CELADON CITY has a GYM full\nof flowers. It's past LAVENDER TOWN.",
    "I saw you on TV, {PLAYER}!\\pFUCHSIA CITY has a GYM, and so does\nSAFFRON CITY. Which one is next?",
    "Five BADGES! Is your bag heavy?\\pDon't leave SAFFRON CITY or FUCHSIA\nCITY without seeing their GYMS.",
    "Six! I'm running out of wall.\\pThere's a GYM on CINNABAR ISLAND.\nIt's south of here, over the sea!",
    "Only one is left, {PLAYER}!\\pThe GYM of VIRIDIAN CITY was always\nclosed. I hear that it's open now.",
    "Eight BADGES! I knew it!\\pThe LEAGUE is past ROUTE 22 and\nVICTORY ROAD. Sleep well first!",
    champion = "Is this the CHAMPION of KANTO?\\pThe CHAMPION still has to tidy\ntheir room. Come home soon, dear!",
  },
  johto = {
    [0] = "{PLAYER}! Did you take a towel?\\pVIOLET CITY has the first GYM. Go\nup ROUTE 30 and then ROUTE 31.",
    "A BADGE! PROF. ELM must be so proud.\\pThe next GYM is in AZALEA TOWN, on\nthe other side of UNION CAVE.",
    "Two BADGES! That was quick.\\pGoing through ILEX FOREST? GOLDENROD\nCITY is behind it. Don't spend much!",
    "Three! How was the big city?\\pECRUTEAK CITY is to the north. They\nsay that its GYM has no lights…",
    "Four BADGES! That's half of them!\\pOLIVINE CITY has a GYM, and there's\none over the sea, in CIANWOOD CITY.",
    "Five! Have you seen the LIGHTHOUSE?\\pOLIVINE and CIANWOOD have a GYM\neach. Did you go to both of them?",
    "Six BADGES! Wrap up warm, dear.\\pThe next GYM is in MAHOGANY TOWN,\nand it's all ice inside!",
    "Seven! The neighbors ask about you.\\pI heard that the road to the east of\nMAHOGANY TOWN is closed. Be careful!",
    "Eight BADGES! I can't believe it!\\pCome and see me before you go on.\nI'll make your favorite!",
    champion = "Is this the CHAMPION of JOHTO?\\pI'm so proud that I told the whole\ntown. Twice!",
  },
}

PhoneWords.otherMother = {
  kanto = {
    [0] = "{PLAYER}! It's {MOM}.\nMy {KID} is on a journey, too!\\p"
      .. "PEWTER CITY is north of VIRIDIAN\nFOREST. It has the first GYM!",
    "A BADGE! Wait until {KID} hears!\\pCERULEAN CITY is on the other side\nof MT. MOON. Take a jacket!",
    "Two BADGES! You remind me of my\n{KID}.\\p"
      .. "There's a GYM by the sea, too, in\nVERMILION CITY. Look at the ships!",
    [6] = "Six! I put your photo on the wall,\nbeside {KID}'s.\\p"
      .. "There's a GYM on CINNABAR ISLAND.\nIt's south of here, over the sea!",
    champion = "The CHAMPION of KANTO, on my phone!\\p"
      .. "If you meet {KID} out there, say\nthat dinner is ready. Any day!",
  },
  johto = {
    [0] = "{PLAYER}! It's {MOM}.\nHow do you like JOHTO?\\p"
      .. "VIOLET CITY has the first GYM. Go\nup ROUTE 30 and then ROUTE 31.",
    [8] = "Eight BADGES! I can't believe it!\\p"
      .. "Come and see me before you go on.\nI'll make what {KID} likes best!",
    champion = "Is this the CHAMPION of JOHTO?\\p"
      .. "I told the whole town that you eat\nat my house. Twice!",
  },
}

PhoneWords.professor = {
  count = "Hello, {PLAYER}! Let me see…\\pYour {REGION} POKéDEX has %d seen\nand %d caught, out of %d.",
  { from = 0, says = "It's a start! Look in tall grass,\nin caves and in the water." },
  { from = 0.1, says = "Good! Some POKéMON only come out\nin one place. Take your time." },
  { from = 0.25, says = "Very good! Have you tried fishing?\nA better ROD finds other POKéMON." },
  { from = 0.5, says = "More than half! Now think of those\nthat evolve with a STONE." },
  { from = 0.75, says = "Wonderful! The ones that are left\nare the hardest to find." },
  { from = 0.9, says = "You're almost there! I tell everyone\nabout you and your POKéDEX." },
  { from = 1, says = "It's complete! I have waited all my\nlife to see this. Thank you!" },
}

-- BUENA: whether the PASSWORD was told already; {FIRST} is its first letter.
PhoneWords.buena = {
  open = "BUENA: {PLAYER}! I was just thinking\nof you!\\pI can't tell you the PASSWORD, but…\n"
    .. "It begins with {FIRST}. Shh!",
  done = "BUENA: You got it again today! Do you\never sleep?\\p"
    .. "I'm writing tonight's show. Tune in\nat 18, all right?",
}

PhoneWords.mapmaker = {
  route12 = { battle = "ROUTE 12", says = "I'm on ROUTE 12, {PLAYER}!\nI'm counting the planks.\\p"
    .. "Come and lose with me. I mean…\nCome and lose TO me!" },
  route119 = { battle = "ROUTE 119", says = "I'm on ROUTE 119, {PLAYER}!\nIt's raining on my map.\\p"
    .. "Come and see me. My POKéMON want\nto show you their weather!" },
  route23 = { battle = "ROUTE 23", says = "I'm on ROUTE 23, {PLAYER},\non the way to the LEAGUE.\\p"
    .. "Don't go in without a battle!\nI have to measure you first." },
  evergrande = { battle = "EVER GRANDE", says = "I'm in EVER GRANDE CITY, {PLAYER}!\nWhat a waterfall!\\p"
    .. "Don't go in without a battle!\nI have to measure you first." },
  drawing = { says = "{PLAYER}! Wait, let me put down\nmy pen… Now I have ink on my ear.\\p"
    .. "I'm still drawing. Win more BADGES,\nand we'll meet on the road!" },
  pier = { battle = "the boat", says = "Two LEAGUES, {PLAYER}! Two!\\p"
    .. "I'm by the boat. There's one spot\nleft on my map. Will you help me?" },
  route39 = { battle = "ROUTE 39", says = "I'm on ROUTE 39, {PLAYER}!\nI'm counting the MILTANK.\\p"
    .. "Come and see me. My POKéMON want\nto show you their weather!" },
  route26 = { battle = "ROUTE 26", says = "I'm on ROUTE 26, {PLAYER},\non the way to the LEAGUE.\\p"
    .. "Don't go in without a battle!\nI have to measure you first." },
  threeLeagues = { battle = "the boat", says = "Three LEAGUES, {PLAYER}! Three!\\p"
    .. "I'm by the boat. There's one spot\nleft on my map. Will you help me?" },
  more = { says = "{PLAYER}! CHAMPION of JOHTO, too!\\p"
    .. "Come and see me by the boat. I have\nsomething new to show you!" },
  finished = { battle = "the boat", says = "{PLAYER}! I look at our map\nevery morning.\\p"
    .. "I'm by the boat, if you want a\nbattle. Any day, any weather!" },
}

-- What JESSIE says, by RocketRematch:news().
PhoneWords.rocket = {
  waits = { battle = "VIRIDIAN GYM", says = "JESSIE: TEAM ROCKET, at your…\nOh. It's you, {PLAYER}.\\p"
    .. "No, we are NOT waiting for the BOSS\nby the door of VIRIDIAN's GYM!\\p"
    .. "JAMES: We are! We made sandwiches!" },
  rests = { says = "MEOWTH: Hello? They can't come to\nthe PHONE. They're up in a tree.\\p"
    .. "Come to VIRIDIAN next week, kid.\nWe'll be down by then." },
}

PhoneWords.dayCare = {
  gives = "Take our number, too! Call us, and\nwe'll tell you how they are doing.",
  hello = "Hello, {PLAYER}! This is the\nDAY-CARE.",
  empty = "Hello, {PLAYER}! This is the\nDAY-CARE.\\pNobody of yours is here now. Bring\nus somebody to raise!",
  same = "%s is doing fine!\nIt hasn't grown a level yet.",
  one = "%s is doing fine!\nIt has grown by 1 level.",
  many = "%s is doing fine!\nIt has grown by %d levels.",
  together = {
    { from = 0, says = "They'd rather play with others than\nwith each other." },
    { from = 1, says = "They don't seem to like each other\nmuch." },
    { from = 50, says = "The two of them get along." },
    { from = 70, says = "The two of them get along very well!" },
  },
  egg = "{PLAYER}! It's the DAY-CARE!\nYour POKéMON had an EGG!\\p"
    .. "We don't know how it got there.\\pCome and pick it up!\nWe are at %s.",
}

return PhoneWords
