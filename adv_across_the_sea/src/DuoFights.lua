-- Those who fight beside somebody in Johto's story, after all the others: what
-- a row is, is written in src/JohtoStory.lua, and who fights with whom in
-- src/OwnDuos.lua.
return {
  -- With ARIANA in the hideout of Mahogany.
  {
    id = "helper", name = "GRUNT", like = "TEAM ROCKET",
    party = { { "GOLBAT", 33 }, { "HOUNDOOM", 33 }, { "RATICATE", 33 } },
    texts = { defeat = "Sorry, boss! There\nwere two of them!", victory = "Two against two,\nand we won!" },
  },
  -- LANCE, on the player's side: his level is that of the battle.
  { id = "lanceBeside", name = "LANCE", like = "COOLTRAINER", title = "POKéMON TRAINER", clever = true,
    party = { { "DRAGONITE", 38 } }, texts = {} },
}
