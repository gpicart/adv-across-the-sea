-- What the trainers of src/PhoneTrainers.lua have in common to say, by their
-- voice.  All of it is written for this mod.
--
--   gives   they lost for the first time and give their number
--   asks    they want a battle from now on
--   waits   they still do
--   sees    they do, and the player is on the same road
--   talks   nothing in particular
--
-- {MON} is one of the POKéMON of their last team, {PLACE} where they are.
local PhoneVoices = {}

PhoneVoices.kid = {
  gives = "You're so strong! Wait, wait!\nGive me your number!\\pI'll call you when I'm stronger!",
  asks = { "{PLAYER}! I trained all week! My\n{MON} is super strong!\\pBattle me at {PLACE}!\nRight now! Please!",
    "I figured out why I lost! I wasn't\nready! Now I'm ready!\\pI'm at {PLACE}. Hurry!" },
  waits = "Where are you? I've been standing at\n{PLACE} forever!\\pMy {MON} fell asleep!",
  sees = "Hey! I can see you! Over here!\\pI'm the one who's waving!",
  talks = { "My {MON} is in the top\npercentage of all POKéMON!\\pI don't know which percentage.",
    "I almost caught a new one today!\\pIt looked at me, I looked at it, and\nit had to go home." },
}

PhoneVoices.bug = {
  gives = "Your team scared all my bugs!\\pLet's swap numbers. I'll call you\nwhen they come back out.",
  asks = { "My {MON} has new moves,\n{PLAYER}! Bug ones!\\pI'm at {PLACE}.\nCome and see them up close!",
    "The bugs held a meeting, and they\nwant a rematch!\\pWe wait at {PLACE}!" },
  waits = "We're still at {PLACE}!\\pMy {MON} is getting\nbored and it's eating my net.",
  sees = "Stop! Don't step on the grass!\\pI'm right here, {PLAYER}. Come and\nbattle, but walk carefully!",
  talks = { "Did you know that bugs have six\nlegs?\\pMy {MON} doesn't, but\nit's still my favorite!",
    "I woke up at five to look for bugs.\\pThe bugs were asleep. I waited." },
}

PhoneVoices.lass = {
  gives = "That was fun, even if I lost!\\pWe should swap numbers. I'll call\nyou. A lot!",
  asks = { "Hi, {PLAYER}! My {MON}\nand I have a surprise for you.\\p"
      .. "Come to {PLACE}!\nThe surprise is that you'll lose.",
    "I told all my friends that I'll beat\nyou today. Don't make me wait!\\pI'm at {PLACE}." },
  waits = "You said you'd come to\n{PLACE}, {PLAYER}!\\pWell, I said it. It's the same!",
  sees = "Is that you over there? You look\ntired, {PLAYER}!\\pGood. Come here and battle me!",
  talks = { "I brushed my {MON} for an\nhour. It shines!\\pThen it rolled in the mud.",
    "I'm only calling to talk. What did\nyou have for lunch?\\pMe too! We're so alike!" },
}

PhoneVoices.camper = {
  gives = "Good battle! That's how I like to\nspend a day outdoors.\\pTake my number, for the next one.",
  asks = { "The weather's perfect for a battle,\n{PLAYER}!\\pMy {MON} and I set up\nat {PLACE}. Come over!",
    "Fresh air made us stronger! Do you\nwant to see how much?\\pLook for us at {PLACE}!" },
  waits = "The campfire's still lit at\n{PLACE}, {PLAYER}!\\pCome before we run out of snacks.",
  sees = "I can see you from my blanket!\\pLeave your bag on the grass, and\nlet's battle!",
  talks = { "My {MON} found berries!\\pIt didn't leave any for me. But it\ntold me all about them.",
    "I slept under the stars last night.\\pAnd under the rain, from three in\nthe morning on." },
}

PhoneVoices.hiker = {
  gives = "HO HO! You hit like a landslide!\\pLet me put my number in that\nthing of yours.",
  asks = { "HO HO! My {MON} and I\nclimbed up and down all week!\\pMeet us at {PLACE}!\nWe're solid as rock!",
    "There's one mountain left for me to\nclimb, and it's you, {PLAYER}!\\pCome to {PLACE}!" },
  waits = "I'm still at {PLACE}!\\pI don't mind waiting. Rocks taught\nme how.",
  sees = "HO HO! Is that you down there, or is\nit a very small rock?\\pCome over and battle!",
  talks = { "My backpack weighs more than my\n{MON}!\\pIt's mostly food. And one sock.",
    "Always tie your boots twice.\\pI learned that on the way down." },
}

PhoneVoices.nerd = {
  gives = "I didn't see that coming. I need\nmore data!\\pGive me your number, for science.",
  asks = { "By my numbers, my {MON}\nwins this time. I checked twice!\\pBring your team to {PLACE}\nand we'll test it.",
    "I have a new theory, {PLAYER}, and\nyou're the experiment.\\pI'm at {PLACE}." },
  waits = "You are late by my numbers. I'm\nstill at {PLACE}.\\pMy numbers are never wrong. Mostly.",
  sees = "My calculations say that you're very\nclose, {PLAYER}!\\pAlso, I can see you.",
  talks = { "I wrote ninety pages about my\n{MON}.\\pIt ate the last ten. That's going\ninto the next book.",
    "I haven't left the house… no, wait.\nI'm outside. I'm always outside!" },
}

PhoneVoices.biker = {
  gives = "Not bad, kid. Not bad at all.\\pHere's my number. Don't go giving\nit around.",
  asks = { "Hey! My {MON} is\nlooking for trouble!\\pBe at {PLACE},\nor I'll tell everyone you ran!",
    "Nobody beats me and rides away!\\pI'm at {PLACE}.\nBring your best!" },
  waits = "Still at {PLACE}, and\nthe engine's getting cold!\\pAre you scared, {PLAYER}?",
  sees = "I see you! Yeah, you with the BAG!\\pGet over here and battle!",
  talks = { "My {MON} got a tattoo.\\pIt's a sticker. Don't tell it that\nI told you.",
    "What? Can't a tough guy call to say\nhello?\\pHello. That was it." },
}

PhoneVoices.fisher = {
  gives = "You reeled me in, fair and square.\\pTake my number. I'll call when\nthey're biting.",
  asks = { "Something big is biting today! My\n{MON} can feel it!\\pCome to {PLACE},\nand I'll reel you in!",
    "I changed my bait and my team!\\pI'm sitting at {PLACE}.\nTake a seat and battle me!" },
  waits = "Shhh… I'm still at\n{PLACE}, waiting for you.\\pA fisherman never leaves first.",
  sees = "Don't run, you'll scare the fish!\nI can see you, {PLAYER}.\\pWalk here slowly, and we'll battle!",
  talks = { "It was THIS big! …Oh, right. You\ncan't see my hands.",
    "I caught a boot this morning.\\pMy {MON} caught the other\none! Now I have new boots." },
}

PhoneVoices.swimmer = {
  gives = "Phew! You left me out of breath!\\pTake my number. It's waterproof,\nI think.",
  asks = { "The water's great, and so is my\n{MON}!\\pSwim over to {PLACE},\n{PLAYER}! We're ready!",
    "I did a hundred laps thinking of our\nbattle!\\pI'm at {PLACE}.\nJump in!" },
  waits = "I'm still floating at\n{PLACE}!\\pMy fingers look like raisins. Hurry!",
  sees = "I can see you from the water! It's\nlovely in here!\\pCome closer and battle me!",
  talks = { "Don't worry, this phone floats.\\pMy {MON} tried it out\nfor an hour.",
    "I drank half of the sea today.\\pBy accident. I don't recommend it." },
}

PhoneVoices.bird = {
  gives = "My birds want to see you again.\nThey told me so!\\pLet's swap numbers.",
  asks = { "The wind changed, {PLAYER}! My\n{MON} feels it too!\\pLook up when you get to\n{PLACE}!",
    "We learned to dive from much higher!\\pWe're flying over {PLACE}.\nCome and be amazed!" },
  waits = "My {MON} is still\ncircling over {PLACE}.\\pI'm getting dizzy just looking!",
  sees = "My {MON} saw you\nbefore I did!\\pHold on to your hat and come here!",
  talks = { "I found a feather in my soup today.\\pIt's a good day when it's only one.",
    "My {MON} woke up the\nwhole town at dawn.\\pThey asked me to move. Nicely!" },
}

PhoneVoices.pair = {
  gives = "We lost together! Now we'll write\ndown your number together!\\pHere's ours.",
  asks = { "We trained together! Our\n{MON} did, too!\\pThe two of us are at\n{PLACE}. Come and lose!",
    "One of us wants a rematch! And the\nother one does, too!\\pMeet us at {PLACE}!" },
  waits = "We're both waiting at\n{PLACE}!\\pThat's twice as much waiting!",
  sees = "We can see you! Both of us can!\\pBring two POKéMON over here!",
  talks = { "We were just talking about you.\\pOne of us said nice things.",
    "Our {MON} likes one of us\nmore than the other.\\pWe don't talk about it." },
}

PhoneVoices.fighter = {
  gives = "A strong blow! I felt it from here!\\pGive me your number. We'll train\nand call you.",
  asks = { "HIYAAA! That was my\n{MON} saying hello!\\pOur fists are ready at\n{PLACE}!",
    "I have trained my body and my mind.\\pFace me at {PLACE},\n{PLAYER}! It will be an honor!" },
  waits = "I have not moved from\n{PLACE}, {PLAYER}!\\pMy legs hurt. That is also training!",
  sees = "I feel a strong spirit nearby! It\nhas your face!\\pCome! Let us bow, and then battle!",
  talks = { "My {MON} broke a board\nwith one finger!\\pIt was the kitchen table.",
    "A hundred push-ups! I did them while\nthis was ringing!" },
}

PhoneVoices.psychic = {
  gives = "I knew you'd win. I also know your\nnumber now.\\pHere is mine, to be fair.",
  asks = { "You were about to call me. I know.\\pMy {MON} saw our battle\nat {PLACE}. Come!",
    "I dreamed of you, {PLAYER}. You\nlost. It was beautiful.\\pLet's do it again at\n{PLACE}." },
  waits = "I know that you will come to\n{PLACE}.\\pI just can't see WHEN.",
  sees = "Turn around. No, the other way.\nThere! I'm here.\\pI knew you'd come. Let's battle!",
  talks = { "I'm not moving my lips right now.\\pIt's more impressive in person.",
    "Think of a number, {PLAYER}!\\p…Seven? No? My {MON}\nsaid seven." },
}

PhoneVoices.sailor = {
  gives = "You sail a tight ship, matey!\\pHere's my number. Call from any\nport!",
  asks = { "AHOY! My {MON} and I have\nour sea legs back!\\pDrop anchor at {PLACE},\nand let's battle!",
    "There's a storm coming, {PLAYER}!\nIt's me! I'm the storm!\\pMeet me at {PLACE}!" },
  waits = "I'm still on watch at\n{PLACE}!\\pNo sign of you on the horizon.",
  sees = "Land ahoy! I mean, {PLAYER} ahoy!\\pCome aboard and battle me!",
  talks = { "My {MON} ties better\nknots than I do.\\pIt tied my boots together, too.",
    "I sang on deck all night.\\pThe captain asked me to sing under\nit. In the engine room." },
}

PhoneVoices.rich = {
  gives = "Well played, my dear! One so rarely\nloses in style.\\pDo take my number.",
  asks = { "My dear {PLAYER}! My\n{MON} has a new coach.\\pDo come to {PLACE}.\nWe insist on a battle!",
    "I've put on my best for a rematch!\\pI'm at {PLACE}.\nDo wipe your shoes." },
  waits = "One does not keep people waiting at\n{PLACE}, my dear!\\pI've had three cups of tea.",
  sees = "Oh! Is that you, {PLAYER}?\\pStand up straight, come over here,\nand battle me!",
  talks = { "My {MON} eats from a\nsilver plate.\\pIt ate a corner of the plate.",
    "Shall we have tea one day? You can\nbring the cake.\\pAnd the tea. And the cups." },
}

PhoneVoices.ace = {
  gives = "A clean win. I respect that.\\pLet's swap numbers. I'll want\nanother try.",
  asks = { "I've studied how you battle,\n{PLAYER}.\\pMy {MON} is ready at\n{PLACE}. Are you?",
    "A good TRAINER learns from a loss. I\nlearned plenty!\\pI'm waiting at {PLACE}." },
  waits = "My team is still warm at\n{PLACE}.\\pTake your time. You'll need it.",
  sees = "You're in my sight, {PLAYER}.\\pHeal your team first, if you want. I\nplay fair.",
  talks = { "My {MON} is in top form.\\pWe go over the basics each morning.\nSo should you!",
    "The strong ones are easy to find.\\pThey're the ones who are still\ntraining when it rains." },
}

return PhoneVoices
