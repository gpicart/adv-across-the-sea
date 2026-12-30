-- The trainers of Johto who fight together (src/TrainerPairs.lua), by their
-- names in its story, in the order of the road.  The TWINS are one trainer
-- each two of them, with a double battle of their own (`few`).  `ending`: as
-- in src/KantoPairs.lua.  `spare`: who else brings one of them, when the other
-- has more (src/EvenTeams.lua).
return {
  { map = "JO_SPROUT_TOWER_3F", "jin", "neal" }, -- SAGES
  { map = "JO_ROUTE_34", "todd", "gina" }, -- CAMPER, PICNICKER
  { map = "JO_ROUTE_34", "ian", "brandon" }, -- YOUNGSTER, POKéFAN
  { map = "JO_GOLDENROD_UNDERGROUND", "eric", "issac" }, -- POKéMANIACS
  { map = "JO_ROUTE_35", "elliot", "brooke" }, -- CAMPER, PICNICKER
  { map = "JO_NATIONAL_PARK", "william", "beverly" }, -- POKéFANS
  { map = "JO_DANCE_THEATER", "naoko", "sayo", -- KIMONO GIRLS: the present counts who has danced
    ending = { { "naoko", 1, -4 }, { "sayo", 1, -1 } } },
  { map = "JO_DANCE_THEATER", "kuni", "miki", ending = { { "kuni", 1, -4 }, { "miki", 1, -1 } } },
  { map = "JO_BURNED_TOWER_1F", "ned", "dick" }, -- FIREBREATHERS
  { map = "JO_ECRUTEAK_GYM", "martha", "grace", spare = { of = "grace", "MISDREAVUS" } }, -- MEDIUMS
  { map = "JO_ROUTE_39", "ruth", "derek" }, -- POKéFANS
  { map = "JO_LIGHTHOUSE_2F", "huey", "alfred" }, -- SAILOR, GENTLEMAN
  { map = "JO_ROUTE_40", "elaine", "paula" }, -- SWIMMERS
  { map = "JO_ROUTE_41", "charlie", "kaylee" }, -- SWIMMERS
  { map = "JO_ROUTE_41", "kirk", "kara" }, -- SWIMMERS
  { map = "JO_CIANWOOD_GYM", "yoshi", "lao" }, -- BLACK BELTS
  { map = "JO_ROUTE_42", "benjamin", "shane" }, -- HIKER, POKéMANIAC
  { map = "JO_ROUTE_43", "ben", "ron" }, -- POKéMANIACS
  { map = "JO_LAKE_OF_RAGE", "aaron", "lois" }, -- COOLTRAINERS
  { map = "JO_ROCKET_HIDEOUT_B3F", "keeper1", "mitch" }, -- GRUNT, SCIENTIST
  { map = "JO_MAHOGANY_GYM", "roxanne", "brad", spare = { of = "roxanne", "SNEASEL" } }, -- SKIER, BOARDER
  { map = "JO_MAHOGANY_GYM", "clarissa", "ronald", spare = { of = "clarissa", "JYNX", "SNEASEL" } }, -- SKIER, BOARDER
  { map = "JO_ROUTE_46", "ted", "erin" }, -- CAMPER, PICNICKER
  { map = "JO_RADIO_TOWER_2F", "radio2", "radio4" }, -- GRUNTS
  { map = "JO_RADIO_TOWER_3F", "radio7", "marc" }, -- GRUNT, SCIENTIST
  { map = "JO_RADIO_TOWER_4F", "radio9", "rich" }, -- GRUNT, SCIENTIST
  { map = "JO_GOLDENROD_SWITCH_ROOM", "switch1", "switch2" }, -- GRUNTS
  { map = "JO_ROUTE_44", "allen", "cybil" }, -- COOLTRAINERS
  { map = "JO_ROUTE_45", "ryan", "kelly" }, -- COOLTRAINERS
  { map = "JO_ROUTE_27", "brian", "gilbert" }, -- COOLTRAINER, PSYCHIC
}
