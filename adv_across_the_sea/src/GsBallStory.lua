-- What is said and done with the GS BALL (src/GsBall.lua), as steps of
-- src/OwnScripts.lua.
local GsBall = require((...):gsub("[^.]+$", "") .. "GsBall")

local GsBallStory = {}

local OAKS_LAB, OAK = "FR_OAKS_LAB", 4 -- and his number there
local ILEX_SHRINE = "ILEX FOREST SHRINE\\pFor the one who protects the forest."
local CAUGHT = 7 -- what GetBattleOutcome says

local function say(words) return { "say", words } end

local OAK_GIVES = {
  say("OAK: {PLAYER}, the CHAMPION!\nCome in! I have a riddle for you.\\p"
    .. "Somebody sent me this through a PC.\nIt looks like a BALL.\\p"
    .. "Half gold, half silver, with two\nletters: G and S. And it won't open!"),
  { "item", "ITEM_GS_BALL", yes = {
    { "var", "GS_BALL", GsBall.OAK_GAVE },
    say("OAK: I've tried everything. Even a\ncan opener. I'm not proud of that.\\p"
      .. "But in JOHTO somebody still makes\nBALLS by hand: KURT.\\p"
      .. "Take it to him, in AZALEA TOWN. If\nhe doesn't know, nobody does."),
  }, no = { say("OAK: You've no room for it? I'll keep\nit here. It isn't going to open.") } },
}

GsBallStory.VISIT = {
  id = OAKS_LAB,
  instead = { [OAK] = { { "call", "gsOak", cases = { OAK_GIVES }, no = { { "theirs", OAKS_LAB, OAK } } } } },
}

local KURT_TAKES = {
  say("KURT: {PLAYER}, what's that shining\nin your bag? Let me see it!\\p"
    .. "Gold and silver… I've made BALLS all\nmy life, and I never saw this one.\\p"
    .. "Leave it with me until tomorrow. I\nwon't sleep tonight anyway!"),
  { "take", "ITEM_GS_BALL" },
  { "var", "GS_BALL", GsBall.KURT_HAS },
  { "call", "gsToday" },
}

local KURT_WORKS = say("KURT: No hinge, no seam, no button.\nThat BALL of yours laughs at me!\\p"
  .. "Come back for it tomorrow.")

local KURT_GIVES = {
  say("KURT: {PLAYER}! I couldn't open it.\nBut last night it began to shake.\\p"
    .. "And every SLOWPOKE in town turned to\nILEX FOREST. Not one of them blinked.\\p"
    .. "There's an old shrine there, with a\nhollow as round as this."),
  { "item", "ITEM_GS_BALL", yes = {
    { "var", "GS_BALL", GsBall.KURT_GAVE },
    say("KURT: Somebody made it for that place.\nAnd I'd give ten years to know who!"),
  }, no = { say("KURT: Make some room for it first!") } },
}

-- What KURT does with it, before the `work` he does every day.
function GsBallStory.kurt(work)
  local meanwhile = { KURT_WORKS }
  for _, step in ipairs(work) do meanwhile[#meanwhile + 1] = step end
  return { { "call", "gsKurt", cases = { KURT_TAKES, meanwhile, KURT_GIVES }, no = work } }
end

local function fights()
  local cases = {}
  for i, row in ipairs(GsBall.LEVELS) do cases[i] = { { "wild", "CELEBI", row.level } } end
  return { "call", "gsLevel", cases = cases }
end

-- What is kept is kept before the battle: who loses it wakes up elsewhere.
local MEETS = {
  { "var", "GS_BALL", GsBall.IN_SHRINE },
  { "call", "gsToday" },
  { "watch", "celebiComes" },
  { "cry", "CELEBI" },
  say("CELEBI: Biii!"),
  fights(),
  { "outcome" },
  { "ifAnswer", CAUGHT, yes = {
    { "var", "GS_BALL", GsBall.CAUGHT },
    { "call", "celebiEnds" },
    say("The leaves stop. The forest looks\nyounger than before."),
  }, no = {
    { "watch", "celebiGoes" },
    say("CELEBI went back to its own time.\\p"
      .. "The GS BALL still shines. Tomorrow is\nnot so far for who can travel to it."),
  } },
}

local function meets(words)
  local out = { say(words) }
  for _, step in ipairs(MEETS) do out[#out + 1] = step end
  return out
end

local PUTS = meets("It fits. All at once, the whole\nforest is silent…")
table.insert(PUTS, 1, { "take", "ITEM_GS_BALL" })
table.insert(PUTS, 2, { "sound", "SE_M_COSMIC_POWER" })

local PLACES = {
  say(ILEX_SHRINE),
  { "ask", "Under the roof there's a round\nhollow. Put the GS BALL in it?", yes = PUTS, no = {} },
}

GsBallStory.SHRINE = { { "call", "gsShrine", cases = {
  PLACES,
  meets("The GS BALL shines in its hollow. The\nleaves move, and there is no wind…"),
  { say(ILEX_SHRINE), say("The GS BALL is in its hollow. It's\nquiet. Maybe tomorrow…") },
  { say(ILEX_SHRINE), say("The GS BALL is in its hollow. A small\nleaf has grown beside it.") },
}, no = { say(ILEX_SHRINE) } } }

return GsBallStory
