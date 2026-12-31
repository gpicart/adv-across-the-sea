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
  -- LANCE, on the player's side.  Their levels go up with those of the battle.
  { id = "lanceBeside", name = "LANCE", like = "COOLTRAINER", title = "POKéMON TRAINER", clever = true,
    party = {
      { "DRAGONITE", 38, moves = { "DRAGON_CLAW", "AERIAL_ACE", "SLAM", "THUNDER_WAVE" } },
      { "CHARIZARD", 36, moves = { "FLAMETHROWER", "WING_ATTACK", "SLASH", "SCARY_FACE" } },
      { "GYARADOS", 35, moves = { "SURF", "BITE", "DRAGON_RAGE", "THUNDER_WAVE" } },
    },
    texts = {} },
}
