-- What the RADIO TOWER gives to who listens: the LUCKY NUMBER's gentleman on
-- the first floor, BUENA on the second, and the desk of her prizes
-- (src/LuckyNumber.lua, src/BuenaShow.lua).
local folder = (...):gsub("[^.]+$", "")
local BuenaShow = require(folder .. "BuenaShow")
local RadioStory = require(folder .. "RadioStory")

local RadioPrizes = {}

local function say(words) return { "say", words } end

-- The LUCKY NUMBER.  A prize there is no room for is kept until Friday.
local function prize(digits, item, words)
  return {
    say("Look! {STR_VAR_1}, {STR_VAR_2}!\\p" .. digits),
    { "item", item, yes = { { "call", "luckyDone" }, say(words) },
      no = { say("But you have no room for the prize!\nCome back before Friday.") } },
  }
end

local SOME = prize("Three digits or more! That's a lot of\nluck!", "ITEM_EXP_SHARE",
  "Your POKéMON can learn together with\nit. Until next Friday!")

local LOOKED = { "call", "luckyLook", cases = {
  prize("The last digit is the same!", "ITEM_RARE_CANDY", "A small prize, but a sweet one! Until\nnext Friday!"),
  prize("The last two digits are the same!", "ITEM_PP_UP", "Two of five! Not bad at all! Until\nnext Friday!"),
  SOME, SOME,
  prize("The five digits! All five of them! I\ncan't believe my eyes!", "ITEM_MASTER_BALL",
    "Nobody ever won it! They'll talk about\nyou on the air for years!"),
}, no = {
  { "call", "luckyDone" },
  say("Hmm… None of them, this time.\\pThere's a new number every Friday. Try\nagain then!"),
} }

local SHOW = {
  { "call", "luckyOpen", cases = { {
    { "ask", "This week's LUCKY NUMBER is {STR_VAR_1}!\\p"
      .. "The more of its last digits are in the\nID No. of a POKéMON, the better.\\p"
      .. "Shall I look at yours, those in the\nBOXES too?", yes = { LOOKED },
      no = { say("It's good until Thursday!") } },
  } }, no = {
    say("I've looked at yours this week. A new\nnumber comes out on Friday!\\p"
      .. "They say it on 8.5, on your RADIO."),
  } },
}

RadioPrizes.LUCKY = RadioStory.byDay(SHOW,
  { say("The LUCKY NUMBER? I don't feel very\nlucky today…") }, SHOW)

-- BUENA.
local TOLD = {
  { say("BUENA: That's it! One point more!\\pYou have {STR_VAR_1} of 30.") },
  { say("BUENA: That's it! And that makes 30!\nYour BLUE CARD is full!\\p"
      .. "You're my best listener. I want you\nto have my number!"),
    { "ifSet", "BUENA_NUMBER", no = {
      { "got", "BUENA is in the PHONE now!" }, { "set", "BUENA_NUMBER" } } },
    say("BUENA: Now go and spend those points!") },
  { say("BUENA: Take your time. It's good until\n18!") },
}

local ASKS = {
  { "ask", "BUENA: Hi, {PLAYER}! Did you hear the\nPASSWORD?", yes = {
    say("BUENA: Then tell me. Which one is it?"),
    { "menu", "buenaWords" },
    { "call", "buenaTold", cases = TOLD, no = {
      say("BUENA: Oh, no, that's not it…\\pListen to me tonight, from 18 to 24!"),
    } },
  }, no = { say("BUENA: Then turn your RADIO to 10.5,\nfrom 18 to 24!") } },
}

local WELCOME = {
  say("BUENA: Hi! I'm BUENA! Every evening I\nsay a PASSWORD on the air.\\p"
    .. "I'm on 10.5, from 18 to 24. Tell me\nthe word here, and you get a point!"),
  { "item", BuenaShow.CARD, yes = {
    say("BUENA: That's for the points. They're\nworth prizes at the desk over there!"),
  }, no = {} },
}

local BUENAS = {
  { "ifItem", BuenaShow.CARD, yes = {
    { "call", "buenaOpen", cases = { ASKS, {
      say("BUENA: Your BLUE CARD is full! Spend\nsome of those points first."),
    } }, no = { say("BUENA: One PASSWORD a day! There's a\nnew one at 18.") } },
  }, no = WELCOME },
}

RadioPrizes.BUENA = RadioStory.byDay(BUENAS, { say("BUENA: Today's PASSWORD?\nHELP, of course!") }, BUENAS)

-- The desk.
local GOODBYE = { say("Listen to BUENA, and come again!") }

local stepsOf

local function give(row)
  return { { "item", row.item, yes = { { "call", "buenaPay", row.price },
    say("Here you go! Points left on your\nBLUE CARD: {STR_VAR_1}.") }, no = { say("But you have no room for it!") } } }
end

-- The list `name`, and what follows from each of its lines.
local function choose(name)
  local rows, rest = BuenaShow.LISTS[name], GOODBYE
  for i = #rows, 1, -1 do rest = { { "ifAnswer", i - 1, yes = stepsOf(rows[i]), no = rest } } end
  return { { "menu", name }, unpack(rest) }
end

function stepsOf(row)
  local steps = row.list and { say("Which one would you like?"), unpack(choose(row.list)) } or give(row)
  return { { "call", "buenaCan", row.price, cases = { steps },
    no = { say("You need more points for that. BUENA\nhas a new PASSWORD every evening!") } } }
end

local OPEN_DESK = {
  { "ifItem", BuenaShow.CARD, yes = {
    { "call", "buenaPoints" }, say("BUENA's prizes are here!\nPoints on your BLUE CARD: {STR_VAR_1}."),
    unpack(choose("buenaPrizes")),
  }, no = { say("These are the prizes of BUENA's show.\nShe gives the card for the points.") } },
}
RadioPrizes.DESK = RadioStory.byDay(OPEN_DESK, { say("No prizes today… Please, go before\nthey see you!") }, OPEN_DESK)

return RadioPrizes
