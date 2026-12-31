-- What is said and written inside the RUINS OF ALPH, and what the player does
-- to their panels and their walls (src/PlaceRuinRooms.lua).
local RuinWords = {}

RuinWords.STATUE = "A statue of a POKéMON that nobody\nliving has ever met."

local function say(words) return { "say", words } end

-- The panel of a chamber: its puzzle, and then the way down.  `number`: which
-- one; `solved`: its flag; `land`: the cell of the hall it falls to.
function RuinWords.panel(number, solved, hall, land)
  return { { "ifSet", solved, yes = {
    say("The picture is whole. It's still warm\nto the touch."),
  }, no = {
    { "ask", "A picture in stone, broken in sixteen\npieces. Put it together?", yes = {
      { "screen", "ruinPuzzle", number, cases = { {
        { "set", solved },
        { "sound", "SE_M_EARTHQUAKE" },
        { "walk", "player", "!", "wait", "wait" },
        say("The floor is moving!"),
        { "gates" },
        { "sound", "SE_FALL" },
        { "walk", "player", "look down", "look left", "look up", "look right" },
        { "go", hall, land[1], land[2] },
      } } },
    } },
  } } }
end

local function open(wall)
  return { "set", wall }, { "sound", "SE_M_ROCK_THROW" }, { "gates" },
    say("The bricks slid away!\nThere's a room behind them!")
end

-- The wall behind a panel: what is written on it, and what opens it.
function RuinWords.secret(words, wall)
  return { { "ifSet", wall, yes = {}, no = {
    say("There are letters on these bricks…\\p" .. words.hint),
    words.opens({ open(wall) }),
  } } }
end

RuinWords.Kabuto = {
  hint = "TIE A ROPE TO ME",
  opens = function(steps)
    table.insert(steps, 1, { "take", "ITEM_ESCAPE_ROPE" })
    return { "ifItem", "ITEM_ESCAPE_ROPE", yes = {
      { "ask", "Tie the ESCAPE ROPE to the loose\nbrick, and pull?", yes = steps },
    } }
  end,
  floor = { "WE WROTE THIS", "SO THAT YOU", "REMEMBER US" },
  people = { { "OBJ_EVENT_GFX_SCIENTIST", 5, 6, "left", name = "scholar", talk = {
    { "ifSet", "RUINS_SOLVED_KABUTO", yes = {
      say("You put it together, and the floor\nopened? And I've been here a month!\\p"
        .. "So it was a KABUTO. They lived in the\nsea, before anybody was there to see."),
    }, no = {
      say("There are four chambers like this\none, with a picture in each.\\p"
        .. "Nobody knows who made them, or why\nthey broke them in pieces."),
    } },
  } } },
}

RuinWords.Omanyte = {
  hint = "SHOW ME A STONE OF WATER",
  opens = function(steps)
    table.insert(steps, 1, say("The WATER STONE in the BAG is\nshining!"))
    return { "ifItem", "ITEM_WATER_STONE", yes = steps }
  end,
  floor = { "THEY HEAR WHAT", "WE THINK AND", "TAKE ITS SHAPE" },
}

RuinWords.Aerodactyl = {
  hint = "ONLY LIGHT GOES THROUGH ME",
  opens = function(steps)
    table.insert(steps, 1, say("One of your POKéMON lit up the wall\nwith its FLASH!"))
    return { "call", "flashKnown", 1, cases = { steps } }
  end,
  floor = { "THEY DANCED IN", "THE AIR SO WE", "LET THEM GO" },
}

RuinWords.HoOh = {
  hint = "LET THE RAINBOW COME FIRST",
  opens = function(steps)
    table.insert(steps, 1, { "cry", "HO_OH" })
    return { "call", "hoOhLeads", 1, cases = { steps } }
  end,
  floor = { "OUR STATUES", "KEEP THEM SAFE", "WAKE NOBODY" },
}

local function visitor(who, x, y, facing, words)
  return { who, x, y, facing, hidden = "RUINS_VISITORS_OFF", talk = { say(words) } }
end

RuinWords.HALL = {
  visitor("OBJ_EVENT_GFX_BUG_CATCHER", 2, 9, "down",
    "I caught three, and they're all\ndifferent! Or is it the same one?"),
  visitor("OBJ_EVENT_GFX_LASS", 13, 16, "left",
    "They look like letters. I wonder who\ncopied whom, they or us."),
  visitor("OBJ_EVENT_GFX_BALDING_MAN", 10, 23, "down",
    "There used to be nobody in this hall.\nNow I feel looked at all the time!"),
}

-- Outside, the first time somebody comes out with an UNOWN.
local function met(way)
  return {
    { "sound", "SE_PIN" },
    { "walk", "scholar", way == "down" and "look up" or "look left", "!" },
    { "walk", "player", "look " .. way },
    say("Wait! That thing with you… It's one of\nthe letters on the walls!\\p"
      .. "They're POKéMON? All of them? You\nhave to see our center, right now!"),
    { "song", "MUS_RG_FOLLOW_ME" },
    { "follow", "scholar", way, "right", "right", "right", "up", "up", "up", "right", "right", "right" },
    { "sound", "SE_DOOR" },
    { "walk", "scholar", "up" },
    { "leave", "scholar" },
    { "set", "RUINS_SCHOLAR_OFF" },
    { "var", "RUINS", 1 },
    { "walk", "player", "right", "up" },
    { "go", "JO_RUINS_RESEARCH_CENTER", 3, 6 },
  }
end

-- `way`: where he is from the player.
function RuinWords.met(way)
  local steps = met(way)
  return { { "call", "unownKinds", 1, cases = { steps, steps } } }
end

-- And in the center, where he took the player.
RuinWords.CENTER = {
  { "walk", "player", "look right" },
  { "walk", "counter", "left" },
  say("Everybody, look! This is an UNOWN!\\p"
    .. "There's one for each letter, and it\nseems there are twenty-eight."),
  { "walk", "reader", "!", "left", "left", "left", "down", "down" },
  { "walk", "digger", "look right", "!", "down", "look right" },
  say("If the pictures of the chambers wake\nthem up, each one must wake others.\\p"
    .. "Come and see me when you've more of\nthem. I'll keep the count!"),
  { "walk", "digger", "up", "look down" },
  { "walk", "reader", "up", "up", "right", "right", "right", "look up" },
  { "walk", "counter", "right", "look left" },
  { "clear", "RUINS_VISITORS_OFF" },
  { "var", "RUINS", 2 },
}

RuinWords.COUNT = { { "call", "unownKinds", 1, no = {
  say("The panels of the chambers are the\nkey, I'm sure of it."),
}, cases = {
  { say("You've got {STR_VAR_1} of the\ntwenty-eight letters of the UNOWN.\\p"
    .. "Each picture that's put together\nwakes up others. Keep on looking!") },
  { { "ifSet", "RUINS_PRIZE", yes = {
    say("All of the letters, in one BOX!\nWe could write a book with them."),
  }, no = {
    say("Twenty-eight. That's all of them!\nNobody has ever read them together.\\p"
      .. "Please take these. It's what we eat\nwhen we work through the night."),
    { "item", "ITEM_RARE_CANDY", 3 },
    { "set", "RUINS_PRIZE" },
  } } },
} } }

return RuinWords
