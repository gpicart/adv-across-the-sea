-- Who gives the orders in TEAM ROCKET's hideout, and how it ends: LANCE and
-- Silver on the third floor, PETREL in the boss's office, and ARIANA beside
-- the machine of the second one.
local HideoutBoss = {}

local function row(y, from, to)
  local out = {}
  for x = from, to do out[#out + 1] = { x, y } end
  return out
end

local function with(list, more)
  for _, one in ipairs(more) do list[#list + 1] = one end
  return list
end

-- A shut door, two cells wide.
local function hatch(left, y, flag, talk)
  local out = {}
  for i, name in ipairs({ "hatchLeft", "hatchRight" }) do
    out[i] = { name, left + i - 1, y, "down", name = name, hidden = flag, talk = talk }
  end
  return out
end

-- The last steps of who opens one.
local function opens(flag)
  return { "sound", "SE_BREAKABLE_DOOR" }, { "leave", "hatchLeft" }, { "leave", "hatchRight" }, { "set", flag }
end

-- The third floor.

local ADVICE = {
  { "walk", "lance", "up", "up" },
  { "say", "LANCE: {PLAYER}! Are you all right?\\p"
    .. "The boss's room needs two passwords,\nand only a few of them know them.\\p"
    .. "That man over there told me, very\nkindly.\\p"
    .. "Find them out! I'll keep the others\nbusy." },
  { "walk", "lance", "down", "down", "down", "down", "down", "down", "down", "down" },
  { "leave", "lance" },
  { "set", "LANCE_OFF_B3F" },
  { "var", "ROCKETS", 4 },
}

local RIVAL = {
  { "song", "MUS_RG_ENCOUNTER_RIVAL" },
  { "clear", "SILVER_OFF_B3F" },
  { "appear", "silver" },
  { "walk", "player", "look down", "!", "wait" },
  { "walk", "silver", "left", "left", "left", "left", "up", "up" },
  { "say", "SILVER: …\\pDidn't I tell you I'd finish TEAM\nROCKET?\\p"
    .. "…Tell me. Who's the guy with the cape,\nand the DRAGON POKéMON?\\p"
    .. "Mine couldn't do a thing. That I lost,\nI don't care. I'll get better ones.\\p"
    .. "It's what he said… That I don't love\nmy POKéMON, and don't trust them.\\p"
    .. "And I lost to somebody like that!\\p…Humph! I've no time for you." },
  { "walk", "silver", "down", "down", "down", "down", "down", "down" },
  { "leave", "silver" },
  { "set", "SILVER_OFF_B3F" },
  { "var", "ROCKETS", 5 },
  { "song" },
}

local OFFICE_DOOR = {
  { "ifSet", "FIRST_PASSWORD", yes = {
    { "ifSet", "SECOND_PASSWORD", yes = {
      { "say", "It's closed… {PLAYER} said the two\npasswords, and the door opened!" },
      opens("OFFICE_OPEN"),
    }, no = { { "say", "It's closed… It asks for one more\npassword." } } },
  }, no = { { "say", "It's closed… It asks for two\npasswords." } } },
}

local OUTSIDE = { -- and how he goes away, past the player
  { "walk", "petrel", "down", "down", "down", "down", "down" },
  { "walk", "petrel", "left", "down", "down", "down", "down", "down" },
}

-- `way`: one of those.
local function petrel(way) return {
  { "walk", "petrel", "look down", "!", "wait" },
  { "say", "PETREL: Hm? And who are you? This is\nthe office of our leader, GIOVANNI!\\p"
    .. "He disbanded TEAM ROCKET three years\nago, and went away to train.\\p"
    .. "But he'll come back, I'm sure of it.\nUntil then I look after his chair.\\p"
    .. "And nobody comes in to bother!" },
  { "fight", "petrel", won = {
    { "say", "PETREL: GIOVANNI… Forgive me…\\p"
      .. "No, I can't stay here and cry. I must\ntell the others!" },
  } },
  way,
  { "leave", "petrel" },
  { "set", "PETREL_GONE" },
  { "cry", "MURKROW" },
  { "say", "MURKROW: The password is…\\p…HAIL GIOVANNI!\\p"
    .. "That has to be the one for the door\nupstairs!" },
  { "var", "ROCKETS", 6 },
} end

function HideoutBoss.officePeople(others)
  local out = hatch(17, 8, "OFFICE_OPEN", OFFICE_DOOR)
  return with(with(out, {
    { "OBJ_EVENT_GFX_LANCE", 5, 8, "up", name = "lance", hidden = "LANCE_OFF_B3F" },
    { "silver", 9, 14, "left", name = "silver", hidden = "SILVER_OFF_B3F" },
    { "petrel", 18, 4, "down", name = "petrel", hidden = "PETREL_GONE" },
    { "murkrow", 23, 3, "down", name = "murkrow", hidden = "HIDEOUT_GONE", talk = {
      { "cry", "MURKROW" },
      { "say", "MURKROW: HAIL GIOVANNI! Caw!" },
    } },
  }), others)
end

function HideoutBoss.officeScenes()
  return {
    { cells = row(5, 2, 7), var = "ROCKETS", is = 3, steps = ADVICE },
    { cells = row(11, 2, 7), var = "ROCKETS", is = 4, steps = RIVAL },
    { cells = { { 17, 6 } }, var = "ROCKETS", is = 5, steps = petrel(OUTSIDE[1]) },
    { cells = { { 18, 6 } }, var = "ROCKETS", is = 5, steps = petrel(OUTSIDE[2]) },
  }
end

-- The second floor.

local MACHINE_DOOR = {
  { "ifIs", "ROCKETS", 6, yes = {
    { "say", "It's closed… {PLAYER} said: HAIL\nGIOVANNI. The door opened!" },
    opens("MACHINE_OPEN"),
  }, no = {
    { "say", "It's closed… It asks for a password." },
  } },
}

local AMBUSH = {
  { "song", "MUS_RG_ENCOUNTER_ROCKET" },
  { "walk", "ariana", "look down", "!", "wait" },
  { "say", "ARIANA: Not another step!\\p"
    .. "A kid like you, making fools of us?\nTEAM ROCKET has its pride, you know.\\p"
    .. "However good you are, you can't fight\ntwo of us at once. What a pity!" },
  { "clear", "LANCE_OFF_B2F" },
  { "appear", "lance" },
  { "walk", "lance", "up", "up", "up" },
  { "say", "LANCE: Don't be so selfish! Share the\nfun with me." },
  { "walk", "ariana", "!", "wait" },
  { "say", "ARIANA: What? You weren't alone? And\nyour honor?\\p"
    .. "While GIOVANNI is away, I'm in charge\nhere. I'll show you what that means!" },
  { "fight", "ariana", won = {
    { "say", "ARIANA: Tch… You really are strong.\\p"
      .. "With us you could have been one of the\nEXECUTIVES.\\p"
      .. "…This hideout is finished. But the\ntest was a success, and we have\\lbigger plans.\\p"
      .. "You'll find out what TEAM ROCKET can\ndo. Enjoy yourself while you can!" },
  } },
  { "walk", "helper", "right", "right", "right", "right", "right", "right" },
  { "walk", "ariana", "right", "right", "right", "right", "right", "right" },
  { "leave", "helper" },
  { "leave", "ariana" },
  { "set", "ARIANA_GONE" },
  { "song" },
  { "say", "LANCE: That was the last of them.\\p"
    .. "But this machine… I don't see any\nswitch on it.\\p"
    .. "It takes its power from the ELECTRODE.\nWe'll have to make them faint.\\p"
    .. "It isn't their fault, and I'm sorry\nfor them. You take the left side!" },
  { "var", "ROCKETS", 7 },
}

local REWARD = {
  { "sound", "SE_PC_OFF" },
  { "say", "The machine stopped!" },
  { "say", "LANCE: That signal is gone at last.\nThe LAKE will be calm again.\\p"
    .. "You did it, {PLAYER}! Thank you, in\nthe name of all the POKéMON.\\p"
    .. "This was here, and I don't need it.\nTake it!" },
  { "item", "ITEM_SEA_CHARM" },
  { "say", "LANCE: It calms whirlpools, but only\nfor who has the BADGE of MAHOGANY.\\p"
    .. "…Wait. You're all worn out. Let me\nlook after your POKéMON." },
  { "rest" },
  { "say", "LANCE: {PLAYER}, the way to be a\nMASTER is long and hard.\\p"
    .. "Knowing that, will you go on?\\p…Of course you will. If you gave up\neasily, you wouldn't be here.\\p"
    .. "I hope to see you again!" },
  { "set", "HIDEOUT_GONE" },
  { "set", "GYM_GUARD_GONE" },
  { "clear", "GRANNY_AWAY" },
  { "clear", "TOLL_OFFICER_AWAY" },
  { "var", "TOLL", 1 },
  { "var", "ROCKETS", 8 },
  { "walk", "lance", "right", "right", "down", "down", "down", "down" },
  { "leave", "lance" },
  { "set", "LANCE_OFF_B2F" },
}

local function electrode(number, x, mine)
  local name, flag = "electrode" .. number, "ELECTRODE_" .. number
  return { "electrode", x, 9, "down", name = name, hidden = flag, talk = mine and {
    { "ifIs", "ROCKETS", 7, yes = {
      { "cry", "ELECTRODE" },
      { "wild", "ELECTRODE", 23 },
      { "set", flag },
      { "leave", name },
      { "more", "ELECTRODES" },
      { "ifIs", "ELECTRODES", 3, yes = with({
        { "leave", "electrode4" }, { "leave", "electrode5" }, { "leave", "electrode6" },
        { "set", "ELECTRODE_4" }, { "set", "ELECTRODE_5" }, { "set", "ELECTRODE_6" },
        { "walk", "lance", "up", "left", "left" },
      }, REWARD) },
    } },
  } or { { "say", "LANCE has his eye on this one." } } }
end

function HideoutBoss.machinePeople(others)
  local out = hatch(16, 14, "MACHINE_OPEN", MACHINE_DOOR)
  return with(with(out, {
    { "ariana", 16, 10, "up", name = "ariana", hidden = "ARIANA_GONE" },
    { "OBJ_EVENT_GFX_ROCKET_M", 17, 10, "up", name = "helper", hidden = "ARIANA_GONE" },
    { "OBJ_EVENT_GFX_LANCE", 16, 15, "up", name = "lance", hidden = "LANCE_OFF_B2F" },
    electrode(1, 12, true), electrode(2, 13, true), electrode(3, 14, true),
    electrode(4, 19), electrode(5, 20), electrode(6, 21),
  }), others)
end

local SIGNAL = {
  { "ifSet", "HIDEOUT_GONE", yes = {
    { "say", "The transmitter doesn't make a sound\nanymore." },
  }, no = {
    { "say", "The transmitter sends out its signal\nat full power!" },
  } },
}

function HideoutBoss.machineSigns()
  local out = {}
  for x = 12, 21 do out[#out + 1] = { x, 8, SIGNAL } end
  return out
end

function HideoutBoss.machineScenes()
  return { { cells = row(11, 16, 17), var = "ROCKETS", is = 6, steps = AMBUSH } }
end

return HideoutBoss
