-- Who is met under Goldenrod City: the salon of the two brothers and the
-- stalls of the tunnel, Silver at the switches, and the real DIRECTOR among
-- the crates.
local UndergroundStory = {}

local function say(words) return { "say", words } end

-- One of the HAIRCUT BROTHERS, by his number (src/Haircuts.lua).
local function barber(greeting, price, number)
  return {
    { "call", "haircutReady", number, cases = { {
      { "ask", greeting, yes = {
        { "ifMoney", price, yes = {
          { "pay", price },
          say("Then here we go! Look how pretty it's\ngetting!"),
          { "sound", "SE_CONTEST_CONDITION_LOSE" },
          { "call", "haircut", number, cases = {
            { say("There! It looks a little happier.") },
            { say("There! It looks happy.") },
            { say("There! It looks delighted!") },
          } },
        }, no = { say("You're a little short of money.") } },
      }, no = { say("Really? What a pity!") } },
    } }, no = { say("I only do one a day. Come back\ntomorrow!") } },
  }
end

UndergroundStory.OLDER = barber("Welcome to the POKéMON SALON! I'm the\nolder brother, and the better one.\\p"
  .. "The first of your party, as good as\nnew, for ¥500. Shall we?", 500, 1)
UndergroundStory.YOUNGER = barber("Welcome to the POKéMON SALON! I'm the\nyounger brother, and the cheaper one.\\p"
  .. "The first of your party, for ¥300.\nWhat do you say?", 300, 2)

UndergroundStory.BARGAIN = {
  { "ifSet", "BARGAIN_TAKEN", yes = {
    say("I've got nothing left! Business is\nwonderful!"),
  }, no = {
    { "ask", "Psst! It fell off a truck. A BIG\nPEARL, for ¥3000. Do you want it?", yes = {
      { "ifMoney", 3000, yes = {
        { "pay", 3000 },
        { "item", "ITEM_BIG_PEARL" },
        { "set", "BARGAIN_TAKEN" },
      }, no = { say("Come back with money!") } },
    }, no = { say("You'll be sorry!") } },
  } },
}

UndergroundStory.IRON_DOOR = {
  { "ifItem", "ITEM_BASEMENT_KEY", yes = {
    say("The BASEMENT KEY turned in the lock.\nThe door opened!"),
    { "sound", "SE_BREAKABLE_DOOR" },
    { "set", "BASEMENT_OPEN" },
    { "gates" },
  }, no = { say("It's locked…") } },
}

-- `down`: how many rows below the stairs' foot the player stopped.
local function silver(down)
  local come, leave = { "walk", "silver", "down" }, { "walk", "silver", "right", "right", "right" }
  for _ = 1, down do
    come[#come + 1] = "down"
    leave[#leave + 1] = "up"
  end
  for _ = 1, 3 do come[#come + 1] = "left" end
  leave[#leave + 1] = "up"
  return {
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "clear", "SILVER_OFF_UNDERGROUND" },
    { "appear", "silver" },
    { "walk", "player", "!", "wait", "look right" },
    come,
    { "say", "SILVER: Stop right there! I saw you\ncome down, and I followed you.\\p"
      .. "I'm going to finish TEAM ROCKET, and I\ndon't want you in the way.\\p"
      .. "…Wait. You beat me the last time,\ndidn't you? It was a fluke.\\p"
      .. "But I pay what I owe. Now!" },
    { "fight", "silver4", won = {
      { "song", "MUS_RG_RIVAL_EXIT" },
      { "say", "SILVER: …Why do I lose? I've got the\nstrongest ones there are!\\p"
        .. "Was it true, what that LANCE told me?\nThat I don't treat them well?\\p"
        .. "Love… Trust… Is that what I'm missing?\nIs that why I can't win?\\p"
        .. "…I don't get it. But this isn't over.\\p"
        .. "I'll be the best TRAINER in the world,\nwhatever it takes!" },
    } },
    leave,
    { "leave", "silver" },
    { "set", "SILVER_OFF_UNDERGROUND" },
    { "var", "RADIO", 3 },
    { "song" },
  }
end

function UndergroundStory.silverScenes()
  return {
    { cells = { { 20, 4 } }, var = "RADIO", is = 2, steps = silver(0) },
    { cells = { { 20, 5 } }, var = "RADIO", is = 2, steps = silver(1) },
  }
end

UndergroundStory.DIRECTOR = {
  { "ifSet", "CARD_KEY_GIVEN", yes = {
    say("DIRECTOR: Please, save the TOWER! And\nthe POKéMON of the whole country!"),
  }, no = {
    say("DIRECTOR: Who's there? You came to get\nme out? Thank you!\\p"
      .. "And the TOWER? What's going on there?\\p…TEAM ROCKET has it? Oh, no!\\p"
      .. "Here, take this CARD KEY."),
    { "item", "ITEM_CARD_KEY" },
    { "set", "CARD_KEY_GIVEN" },
    { "var", "RADIO", 4 },
    say("DIRECTOR: It opens the shutter of the\nthird floor.\\p"
      .. "With our transmitter they could drive\nPOKéMON mad all over the country!\\p"
      .. "There's nobody else I can ask. Help\nus, please!\\p"
      .. "The crates are out of the way now. The\nstairs up there go to the DEPT. STORE."),
  } },
}

return UndergroundStory
