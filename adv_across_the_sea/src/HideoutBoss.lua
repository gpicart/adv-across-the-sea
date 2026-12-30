-- Who gives the orders in TEAM ROCKET's hideout, and how it ends: LANCE and
-- Silver on the third floor, PETREL in the boss's office, and ARIANA beside
-- the machine of the second one.
local HideoutBoss = {}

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

-- The third floor.

local ADVICE = {
  { "walk", "lance", "look right", "!", "wait" },
  { "walk", "player", "look left" },
  { "say", "LANCE: {PLAYER}! Are you all right?\\p"
    .. "The boss's room needs two passwords,\nand only a few of them know them.\\p"
    .. "That man over there told me, very\nkindly.\\p"
    .. "Find them out! I'll keep the others\nbusy." },
  { "walk", "lance", "left", "left", "left", "left", "left", "left", "left", "left" },
  { "leave", "lance" },
  { "set", "LANCE_OFF_B3F" },
  { "var", "ROCKETS", 4 },
}

local RIVAL = {
  { "song", "MUS_RG_ENCOUNTER_RIVAL" },
  { "clear", "SILVER_OFF_B3F" },
  { "appear", "silver" },
  { "walk", "player", "look left", "!", "wait" },
  { "walk", "silver", "down", "down", "down", "down", "down", "down", "down", "down", "right", "right", "right" },
  { "say", "SILVER: …\\pDidn't I tell you I'd finish TEAM\nROCKET?\\p"
    .. "…Tell me. Who's the guy with the cape,\nand the DRAGON POKéMON?\\p"
    .. "Mine couldn't do a thing. That I lost,\nI don't care. I'll get better ones.\\p"
    .. "It's what he said… That I don't love\nmy POKéMON, and don't trust them.\\p"
    .. "And I lost to somebody like that!\\p…Humph! I've no time for you." },
  { "walk", "silver", "left", "left", "left", "up", "up", "up", "up", "up", "up", "up", "up" },
  { "leave", "silver" },
  { "set", "SILVER_OFF_B3F" },
  { "var", "ROCKETS", 5 },
  { "song" },
}

local OFFICE_DOOR = {
  { "ifSet", "FIRST_PASSWORD", yes = {
    { "ifSet", "SECOND_PASSWORD", yes = {
      { "say", "It's closed… {PLAYER} said the two\npasswords, and the door opened!" },
      { "sound", "SE_BREAKABLE_DOOR" },
      { "leave", "hatchLeft" },
      { "leave", "hatchRight" },
      { "set", "OFFICE_OPEN" },
    }, no = { { "say", "It's closed… It asks for one more\npassword." } } },
  }, no = { { "say", "It's closed… It asks for two\npasswords." } } },
}

-- From one of the two cells inside the door, `aside` cells from the way up
-- to his desk.
local function petrel(aside)
  local come = { "walk", "player" }
  for _ = 1, aside do come[#come + 1] = "left" end
  for _ = 1, 5 do come[#come + 1] = "up" end
  come[#come + 1] = "left"
  return {
  come,
  { "song", "MUS_RG_ENCOUNTER_ROCKET" },
  { "walk", "petrel", "look right", "!", "wait" },
  { "say", "PETREL: Hm? And who are you? This is\nthe office of our leader, GIOVANNI!\\p"
    .. "He disbanded TEAM ROCKET three years\nago, and went away to train.\\p"
    .. "But he'll come back, I'm sure of it.\nUntil then I look after his chair.\\p"
    .. "And nobody comes in to bother!" },
  { "fight", "petrel", won = {
    { "say", "PETREL: GIOVANNI… Forgive me…\\p"
      .. "No, I can't stay here and cry. I must\ntell the others!" },
  } },
  { "walk", "petrel", "down", "right", "right", "down", "down", "down", "down", "down" },
  { "leave", "petrel" },
  { "set", "PETREL_GONE" },
  { "song" },
  { "cry", "MURKROW" },
  { "say", "MURKROW: The password is…\\p…HAIL GIOVANNI!\\p"
    .. "It said it in GIOVANNI's own voice!" },
  { "walk", "murkrow", "down", "down", "right", "right", "right", "down", "down", "down", "down", "down" },
  { "leave", "murkrow" },
  { "say", "MURKROW flew out of the room!" },
  { "var", "ROCKETS", 6 },
  }
end

function HideoutBoss.officePeople(others)
  local out = hatch(10, 10, "OFFICE_OPEN", OFFICE_DOOR)
  return with(with(out, {
    { "lance", 25, 15, "right", name = "lance", hidden = "LANCE_OFF_B3F" },
    { "silver", 4, 3, "down", name = "silver", hidden = "SILVER_OFF_B3F" },
    { "petrel", 8, 4, "down", name = "petrel", hidden = "PETREL_GONE" },
    { "murkrow", 7, 3, "down", name = "murkrow", hidden = "PETREL_GONE" },
  }), others)
end

function HideoutBoss.officeScenes()
  return {
    { cells = { { 26, 15 }, { 27, 16 }, { 28, 15 } }, var = "ROCKETS", is = 3, steps = ADVICE },
    { cells = { { 8, 11 } }, var = "ROCKETS", is = 4, steps = RIVAL },
    { cells = { { 10, 9 } }, var = "ROCKETS", is = 5, steps = petrel(0) },
    { cells = { { 11, 9 } }, var = "ROCKETS", is = 5, steps = petrel(1) },
  }
end

-- The second floor.

-- LANCE beside the stairs, the first time; `looks`: how he and the player see
-- each other.
local function healer(looks, back)
  return {
    { "walk", "healer", looks, "!", "wait" },
    { "walk", "player", back },
    { "say", "LANCE: {PLAYER}! There you are.\\p"
      .. "Those alarms and TRAPS wore out your\nPOKéMON. Let me take care of them." },
    { "rest" },
    { "say", "LANCE: There. The more they're loved,\nthe harder they try.\\p"
      .. "I'll go ahead with DRAGONITE. Look for\nthe way down on the other side!" },
    { "together", "healer", "dragonite", "right", "right", "right", "right", "right", "right", "right", "right" },
    { "leave", "healer" },
    { "leave", "dragonite" },
    { "set", "LANCE_OFF_STAIRS" },
    { "var", "STAIRS_REST", 1 },
  }
end

-- What hides MURKROW from this floor: the flag of a guard of the first one,
-- set but in his own scene, so a save from before it came here has it too.
local MURKROW_AWAY = "GUARD_1_AWAY"

-- The door only knows GIOVANNI's voice, which MURKROW can do.
local MACHINE_DOOR = {
  { "ifIs", "ROCKETS", 6, yes = {
    { "say", "It's closed… {PLAYER} said: HAIL\nGIOVANNI.\\p…The voice is not the right one." },
    { "cry", "MURKROW" },
    { "clear", MURKROW_AWAY },
    { "appear", "murkrow" },
    { "walk", "murkrow", "right", "right", "right", "right", "right", "right", "right" },
    { "say", "MURKROW: …HAIL GIOVANNI!\\pThe door knew the voice, and it\nopened!" },
    { "sound", "SE_BREAKABLE_DOOR" },
    { "leave", "hatchLeft" },
    { "leave", "hatchRight" },
    { "set", "MACHINE_OPEN" },
    { "walk", "murkrow", "left", "left", "left", "left", "left", "left", "left" },
    { "leave", "murkrow" },
    { "set", MURKROW_AWAY },
  }, no = {
    { "say", "It's closed… It waits for a password,\nsaid by a voice that it knows." },
  } },
}

local AMBUSH = {
  { "song", "MUS_RG_ENCOUNTER_ROCKET" },
  { "clear", "ARIANA_GONE" },
  { "appear", "ariana" },
  { "appear", "helper" },
  { "walk", "player", "!", "up", "look down" },
  { "together", "ariana", "helper", "right", "right", "right", "right", "right", "right", "right", "right" },
  { "walk", "ariana", "up", "up" },
  { "walk", "helper", "right", "right", "up", "up" },
  { "say", "ARIANA: Not another step!\\p"
    .. "A kid like you, making fools of us?\nTEAM ROCKET has its pride, you know.\\p"
    .. "However good you are, you can't fight\ntwo of us at once. What a pity!" },
  { "clear", "LANCE_OFF_B2F" },
  { "appear", "lance" },
  { "walk", "lance", "right", "right", "right", "right", "right", "right", "right", "right", "up" },
  { "say", "LANCE: Don't be so selfish! Share the\nfun with me." },
  { "walk", "ariana", "look down", "!", "wait" },
  { "say", "ARIANA: What? You weren't alone? And\nyour honor?\\p"
    .. "While GIOVANNI is away, I'm in charge\nhere. I'll show you what that means!" },
  { "fight", "ariana", won = {
    { "say", "ARIANA: Tch… You really are strong.\\p"
      .. "With us you could have been one of the\nEXECUTIVES.\\p"
      .. "…This hideout is finished. But the\ntest was a success, and we have\\lbigger plans.\\p"
      .. "You'll find out what TEAM ROCKET can\ndo. Enjoy yourself while you can!" },
  } },
  { "walk", "helper", "down", "down", "right", "right", "right", "right", "right", "down", "down", "down",
    "right", "right" },
  { "leave", "helper" },
  { "walk", "ariana", "right", "down", "down", "right", "right", "right", "right", "right", "down", "down", "down",
    "right", "right" },
  { "leave", "ariana" },
  { "set", "ARIANA_GONE" },
  { "song" },
  { "walk", "lance", "up" },
  { "say", "LANCE: That was the last of them.\\p"
    .. "But this machine… I don't see any\nswitch on it.\\p"
    .. "It takes its power from the ELECTRODE.\nWe'll have to make them faint.\\p"
    .. "It isn't their fault, and I'm sorry\nfor them. You take the left side!" },
  { "walk", "lance", "right", "right", "right", "right", "right", "right" },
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
}

-- Where he went after the battle, also for whoever left the room since then.
local LANCES_SIDE = { 20, 12 }

-- The way of LANCE from his side up to the player's, who is `up` rows above
-- him, and out of the room.
local function rewarded(up)
  local come, leave = { "walk", "lance" }, { "walk", "lance", "right", "right" }
  for _ = 1, 9 do come[#come + 1] = "left" end
  for _ = 1, up do come[#come + 1], leave[#leave + 1] = "up", "down" end
  come[#come + 1], come[#come + 2] = "left", "left"
  for _ = 1, 6 do leave[#leave + 1] = "right" end
  local out = { { "leave", "electrode4" }, { "leave", "electrode5" }, { "leave", "electrode6" },
    { "set", "ELECTRODE_4" }, { "set", "ELECTRODE_5" }, { "set", "ELECTRODE_6" },
    { "place", "lance", LANCES_SIDE[1], LANCES_SIDE[2] }, come, { "walk", "player", "look right" } }
  return with(with(out, REWARD), { leave, { "leave", "lance" }, { "set", "LANCE_OFF_B2F" } })
end

local function electrode(number, x, y, isMine)
  local name, flag = "electrode" .. number, "ELECTRODE_" .. number
  return { "electrode", x, y, "down", name = name, hidden = flag, talk = isMine and {
    { "ifIs", "ROCKETS", 7, yes = {
      { "cry", "ELECTRODE" },
      { "wild", "ELECTRODE", 32 },
      { "set", flag },
      { "leave", name },
      { "more", "ELECTRODES" },
      { "ifIs", "ELECTRODES", 3, yes = rewarded(12 - y) },
    } },
  } or { { "cry", "ELECTRODE" }, { "say", "LANCE has his eye on this one." } } }
end

function HideoutBoss.machinePeople(others)
  local out = hatch(14, 13, "MACHINE_OPEN", MACHINE_DOOR)
  return with(with(out, {
    { "ariana", 6, 14, "right", name = "ariana", hidden = "ARIANA_GONE" },
    { "OBJ_EVENT_GFX_ROCKET_M", 5, 14, "right", name = "helper", hidden = "ARIANA_GONE" },
    { "murkrow", 6, 14, "right", name = "murkrow", hidden = MURKROW_AWAY },
    { "lance", 6, 14, "right", name = "lance", hidden = "LANCE_OFF_B2F" },
    { "lance", 5, 14, "down", name = "healer", hidden = "LANCE_OFF_STAIRS" },
    { "dragonite", 9, 14, "left", name = "dragonite", hidden = "LANCE_OFF_STAIRS" },
    electrode(1, 7, 6, true), electrode(2, 7, 8, true), electrode(3, 7, 10, true),
    electrode(4, 22, 6), electrode(5, 22, 8), electrode(6, 22, 10),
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
  for x = 12, 17 do
    for y = 5, 10 do
      if x == 12 or x == 17 or y == 5 or y == 10 then out[#out + 1] = { x, y, SIGNAL } end
    end
  end
  return out
end

function HideoutBoss.machineScenes()
  return {
    { cells = { { 5, 15 } }, var = "STAIRS_REST", is = 0, steps = healer("look down", "look up") },
    { cells = { { 4, 14 } }, var = "STAIRS_REST", is = 0, steps = healer("look left", "look right") },
    { cells = { { 14, 12 }, { 15, 12 } }, var = "ROCKETS", is = 6, steps = AMBUSH },
  }
end

return HideoutBoss
