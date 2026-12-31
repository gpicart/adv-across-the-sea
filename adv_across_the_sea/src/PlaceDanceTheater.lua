-- The DANCE THEATER of Ecruteak: five sisters on the stage, each with what an
-- EEVEE became and in the kimono that goes with it, and the gentleman who
-- rewards whoever beats them all.
local TOWN = "JO_ECRUTEAK_CITY"
local SISTERS = {
  { "naoko", 4, 4, "NAOKO: I enjoyed that very much. Do\ncome back to see us dance." },
  { "sayo", 6, 5, "SAYO: You read my steps before I took\nthem. How elegant!" },
  { "zuki", 8, 4, "ZUKI: Your POKéMON move to a music of\ntheir own. I heard it." },
  { "kuni", 10, 5, "KUNI: I let myself be carried away by\nthe water, and lost my footing." },
  { "miki", 12, 4, "MIKI: It was like dancing in a storm!\nThank you." },
}

local function flagOf(sister) return sister[1]:upper() .. "_DANCED" end

local function dancers()
  local out = {}
  for i, sister in ipairs(SISTERS) do
    out[i] = { sister[1] .. "Kimono", sister[2], sister[3], "down", name = sister[1], trainer = sister[1],
      won = { { "set", flagOf(sister) }, { "say", sister[4] } }, talk = { { "say", sister[4] } } }
  end
  return out
end

-- `yes` once all of them have been beaten.
local function whenAll(yes, no)
  local steps = yes
  for i = #SISTERS, 1, -1 do steps = { { "ifSet", flagOf(SISTERS[i]), yes = steps, no = no } } end
  return steps
end

local GENTLEMAN = {
  { "ifSet", "SURF_GIVEN", yes = {
    { "say", "With SURF your POKéMON will carry you\nover the water.\\p"
      .. "Nothing is more elegant than a TRAINER\nwho rides the waves!" },
  }, no = whenAll({
    { "say", "You beat all five of them! What a\nshow! I haven't enjoyed myself so\\l"
      .. "much in years.\\p"
      .. "Please accept this. You've earned it." },
    { "item", "ITEM_HM03" },
    { "set", "SURF_GIVEN" },
    { "say", "It's SURF. A POKéMON that knows it\nwill take you across the water." },
  }, {
    { "say", "Not only their dance is lovely. The\nKIMONO GIRLS also know how to battle.\\p"
      .. "If you could beat all five, I'd have\na present for you." },
  }) },
}

local people = dancers()
people[#people + 1] = { "OBJ_EVENT_GFX_GENTLEMAN", 3, 9, "right", name = "gentleman", talk = GENTLEMAN }
people[#people + 1] = { "OBJ_EVENT_GFX_BALDING_MAN", 13, 9, "left", name = "rider", talk = {
  { "say", "How does she keep that huge RHYDON so\nquiet while they dance?" },
} }
people[#people + 1] = { "OBJ_EVENT_GFX_OLD_WOMAN", 11, 11, "up", name = "granny", talk = {
  { "say", "I've seen them dance since they were\nlittle. They never miss a step." },
} }

return {
  id = "JO_DANCE_THEATER",
  mapType = 8, -- an inside
  song = "MUS_RG_CELADON",
  room = { walls = "theatre", width = 17, height = 16 },
  things = {
    { "stage", 2, 2 }, { "stageDrum", 0, 2 }, { "sagesLamp", 1, 6 }, { "sagesLamp", 15, 6 }, { "entrance", 7, 15 },
    { "seat", 3, 9 }, { "seat", 5, 9 }, { "seat", 11, 9 }, { "seat", 13, 9 },
    { "seat", 3, 11 }, { "seat", 5, 11 }, { "seat", 11, 11 }, { "seat", 13, 11 },
  },
  doors = { { 8, 15, "down", to = TOWN, at = 4 } },
  people = people,
  signs = {},
}
