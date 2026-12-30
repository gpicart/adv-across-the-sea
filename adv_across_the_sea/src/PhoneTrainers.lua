-- The trainers whose numbers the player gets by beating them, by region, in
-- the order of the road.  Johto's are in src/PhoneJohto.lua.  Kanto's are one
-- or two of each place, among those who come back stronger in its game (the
-- VS. SEEKER's list): the others only do it with the VS. SEEKER.  All that
-- they say is written for this mod.
--
--   trainer  their number in the region's game
--   map      where they stand
--   voice    how they talk (src/PhoneVoices.lua)
--   says     what only they would say, when they want nothing.  {MON} is one
--            of the POKéMON of their last team
local PhoneTrainers = { johto = require((...):gsub("[^.]+$", "") .. "PhoneJohto") }

PhoneTrainers.kanto = {
  { trainer = 105, map = "FR_ROUTE_3", voice = "bug",
    says = "I made a box with holes in it for my\nPOKéMON. Then it evolved.\\pNow I need a box with a door." },
  { trainer = 89, map = "FR_ROUTE_3", voice = "kid",
    says = "I still wear shorts, {PLAYER}!\\pMOM says that caves are cold. That's\nwhy I'm not in a cave." },
  { trainer = 92, map = "FR_ROUTE_24", voice = "kid",
    says = "I'm the second-best on this bridge!\\pI was the best until you came. And\nbefore that I was the third." },
  { trainer = 153, map = "FR_ROUTE_25", voice = "camper",
    says = "I packed lunch for two and I'm here\non my own again.\\pMy POKéMON don't mind at all." },
  { trainer = 95, map = "FR_ROUTE_25", voice = "kid",
    says = "BILL's house is right there, and he\nnever comes out to battle!\\pWhat does he do in there all day?" },
  { trainer = 145, map = "FR_ROUTE_6", voice = "camper",
    says = "My tent is up! It took me four hours\nand there are two poles left.\\pDo you think that's bad?" },
  { trainer = 152, map = "FR_ROUTE_6", voice = "camper",
    says = "The birds here eat out of my hand.\nAnd out of my bag. And my hat.\\pI need more bread, {PLAYER}." },
  { trainer = 99, map = "FR_ROUTE_11", voice = "kid",
    says = "I can run from here to VERMILION\nwithout stopping!\\pI stopped to call you. That one\ndoesn't count." },
  { trainer = 222, map = "FR_ROUTE_11", voice = "nerd",
    says = "I put up the cables on this road.\nIf you can hear me, they work!\\pIf you can't, please tell me." },
  { trainer = 465, map = "FR_ROUTE_9", voice = "hiker",
    says = "ROCK TUNNEL is right around the\ncorner, and it's dark in there.\\pI go in to nap. Best bed in KANTO!" },
  { trainer = 148, map = "FR_ROUTE_9", voice = "camper",
    says = "With my POKéMON I never have to\nlight the campfire myself.\\pPutting it out is another story." },
  { trainer = 163, map = "FR_ROUTE_10", voice = "nerd",
    says = "I drew my {MON}\nforty times this week.\\pIn thirty of them it's asleep. It\nknows how to pose." },
  { trainer = 162, map = "FR_ROUTE_10", voice = "nerd",
    says = "Do you hear the POWER PLANT from\nthere? It hums at night.\\pMy costume and I hum with it." },
  { trainer = 130, map = "FR_ROUTE_8", voice = "lass",
    says = "I can't choose who goes first in my\nteam. They're all so cute!\\pSo I let them race. My\n{MON} cheats." },
  { trainer = 484, map = "FR_ROUTE_8", voice = "pair",
    says = "ELI: Hello! ANNE: Hello!\nELI: I said it first!\\pANNE: You always do!" },
  { trainer = 228, map = "FR_ROUTE_12", voice = "fisher",
    says = "The big one was SNORLAX, sleeping\non the pier!\\p"
      .. "I told my friends that I caught it.\nDon't say anything." },
  { trainer = 486, map = "FR_ROUTE_12", voice = "pair",
    says = "GIA: We had our first date here!\nJES: It was a battle.\\pGIA: And I won! JES: I let you win." },
  { trainer = 467, map = "FR_ROUTE_13", voice = "camper",
    says = "This fence is a maze! I've been out\nof bread since Tuesday.\\pI'm joking! But send bread." },
  { trainer = 302, map = "FR_ROUTE_13", voice = "bird",
    says = "All my birds fly south in winter.\\pI live in the south, so they stay on\nthe sofa." },
  { trainer = 316, map = "FR_ROUTE_14", voice = "bird",
    says = "One of my birds has more than one\nhead. All of them want the window!\\pWe don't take the bus anymore." },
  { trainer = 207, map = "FR_ROUTE_14", voice = "biker",
    says = "The boys and I cleaned up the road.\nWith brooms and all!\\pTell anyone and I'll deny it." },
  { trainer = 480, map = "FR_ROUTE_15", voice = "camper",
    says = "My {MON} charged my\nflashlight! It's seen from space.\\pI can't turn it off, {PLAYER}." },
  { trainer = 488, map = "FR_ROUTE_15", voice = "pair",
    says = "RON: I trained kicks all day!\nMYA: And I trained punches!\\pRON: Dinner's on the floor. Again." },
  { trainer = 202, map = "FR_ROUTE_16", voice = "biker",
    says = "They won't let me on CYCLING ROAD\nwithout a helmet.\\pI told them my hair IS a helmet." },
  { trainer = 251, map = "FR_ROUTE_16", voice = "biker",
    says = "I polish my head every morning.\\pIn the sun they can see me from\nCELADON. It's safer that way." },
  { trainer = 256, map = "FR_ROUTE_17", voice = "biker",
    says = "My POKéMON can lift my bike with\none hand!\\pI wish it would put it down." },
  { trainer = 205, map = "FR_ROUTE_17", voice = "biker",
    says = "WEEZING rides behind me. Nobody\never drives too close!\\pNobody ever drives with me, too." },
  { trainer = 309, map = "FR_ROUTE_18", voice = "bird",
    says = "I teach the wild SPEAROW to say\nhello, {PLAYER}.\\pThey only learned to complain." },
  { trainer = 237, map = "FR_ROUTE_19", voice = "swimmer",
    says = "POLIWHIRL showed me its spiral up\nclose. I swam in circles all day.\\pI saw the same rock forty times!" },
  { trainer = 277, map = "FR_ROUTE_19", voice = "swimmer",
    says = "SEAKING is the queen of this beach!\\pThe tourists clap for it, and it\nsplashes them. It's in love." },
  { trainer = 472, map = "FR_ROUTE_20", voice = "camper",
    says = "A picnic on a rock in the sea! No\nants anywhere!\\pA KRABBY took the sandwiches." },
  { trainer = 244, map = "FR_ROUTE_20", voice = "swimmer",
    says = "All my POKéMON look the same, so I\ngave them colored ribbons.\\pThey trade them. I'm lost." },
  { trainer = 231, map = "FR_ROUTE_21_NORTH", voice = "fisher",
    says = "Six MAGIKARP, {PLAYER}! Six!\\pOne day all of them will evolve, and\nI want to be far away." },
  { trainer = 491, map = "FR_ROUTE_21_NORTH", voice = "pair",
    says = "LIL: I can swim faster than IAN!\nIAN: Only because I let you!\\pLIL: He can't hear me. He's far!" },
  { trainer = 552, map = "SEVII_ONE_ISLAND_KINDLE_ROAD", voice = "fighter",
    says = "Kick, punch, kick, punch…\\pSorry, I was counting out loud. I\nhave to begin again now." },
  { trainer = 557, map = "SEVII_ONE_ISLAND_KINDLE_ROAD", voice = "pair",
    says = "MIK: We break rocks for the town!\nKIA: Nobody asked us to.\\pMIK: They'll thank us one day!" },
  { trainer = 519, map = "FR_THREE_ISLAND_BOND_BRIDGE", voice = "kid",
    says = "I'm not allowed in the deep water\nwithout my float.\\p"
      .. "It has a POLIWAG on it! It's the\nbest one on the island." },
  { trainer = 560, map = "FR_THREE_ISLAND_BOND_BRIDGE", voice = "pair",
    says = "JOY: We dance with our CLEFAIRY!\nMEG: I step on their feet.\\pJOY: She steps on mine, too!" },
  { trainer = 563, map = "FR_FIVE_ISLAND_RESORT_GORGEOUS", voice = "camper",
    says = "SMEARGLE and I painted the sea.\\pI mean on a canvas! But we got some\non the sea, too." },
  { trainer = 565, map = "FR_FIVE_ISLAND_RESORT_GORGEOUS", voice = "kid",
    says = "A rich lady lives here, {PLAYER}!\\pShe asks to see POKéMON all day. I\nshowed her mine. She yawned!" },
  { trainer = 520, map = "FR_FIVE_ISLAND_WATER_LABYRINTH", voice = "camper",
    says = "My three babies ate a whole cake,\nand then they looked at me.\\pSo I baked another. I'm weak!" },
  { trainer = 571, map = "FR_FIVE_ISLAND_MEMORIAL_PILLAR", voice = "bird",
    says = "My FEAROW steals hats from the\nferry. I have eleven!\\pAre you missing one, {PLAYER}?" },
  { trainer = 572, map = "FR_FIVE_ISLAND_MEMORIAL_PILLAR", voice = "bird",
    says = "NOCTOWL and I are awake all night.\\pI say goodnight at breakfast. MOM\nstopped asking." },
  { trainer = 575, map = "FR_SIX_ISLAND_OUTCAST_ISLAND", voice = "swimmer",
    says = "MARILL's tail floats, so I hold it\nwhen I'm tired.\\pIt goes where it wants. I'm lost!" },
  { trainer = 517, map = "FR_SIX_ISLAND_GREEN_PATH", voice = "psychic",
    says = "NATU looks at the sun all day, and\nit sees tomorrow.\\pI asked about tomorrow's lunch. It\nwalked away." },
  { trainer = 578, map = "FR_SIX_ISLAND_WATER_PATH", voice = "swimmer",
    says = "People see GYARADOS and swim away.\\pIt only wants to play! It cries a\nlittle. The tide goes up." },
  { trainer = 581, map = "FR_SIX_ISLAND_WATER_PATH", voice = "hiker",
    says = "HA HA HA! I was going to tell you a\njoke about a mountain.\\pI never got to the top of it!" },
  { trainer = 583, map = "FR_SIX_ISLAND_RUIN_VALLEY", voice = "hiker",
    says = "I dug for a week, and I found a\nshovel. An old one!\\pI think it was mine." },
  { trainer = 585, map = "FR_SIX_ISLAND_RUIN_VALLEY", voice = "nerd",
    says = "KANGASKHAN put me in its pouch!\\pIt didn't let me out until dinner.\nIt was the best day of my life." },
  { trainer = 586, map = "FR_SEVEN_ISLAND_TRAINER_TOWER", voice = "psychic",
    says = "GIRAFARIG's tail thinks for itself.\\pTonight it wants noodles, and the\nhead wants soup. I hear both." },
  { trainer = 587, map = "FR_SEVEN_ISLAND_TRAINER_TOWER", voice = "psychic",
    says = "HYPNO and I had the same dream. You\nwere in it, {PLAYER}!\\pYou were a very large potato." },
  { trainer = 599, map = "FR_SEVEN_ISLAND_SEVAULT_CANYON", voice = "ace",
    says = "I went through my notes about our\nbattle. Eleven pages!\\pPage one says \"Don't lose\"." },
  { trainer = 601, map = "FR_SEVEN_ISLAND_SEVAULT_CANYON", voice = "pair",
    says = "LEX: We never fight with each other.\nNYA: We do, every morning!\\pLEX: That's training, my love." },
}

-- The end of a map's name that says only which piece of the place it is.
local PIECES = { "_ENTRANCE$", "_NORTH$", "_SOUTH$" }

-- "FR_SEVEN_ISLAND_SEVAULT_CANYON_ENTRANCE" is "SEVAULT CANYON".
function PhoneTrainers.place(map)
  local name = map:gsub("^%u+_", ""):gsub("^%u+_ISLAND_", "")
  for _, piece in ipairs(PIECES) do name = name:gsub(piece, "") end
  return (name:gsub("_", " "))
end

return PhoneTrainers
