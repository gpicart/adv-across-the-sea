-- The regions that live inside Emerald, one row each.  Whatever tells one
-- region from another is a value here; the other modules never name one.
--
--   games       the imports it can be read from, the first found wins
--   mapPrefixes how its map ids start; no other region uses them
--   tag         put before its tileset pairs and doors, so that they never
--               share a name with Emerald's
--   flags, vars, sprites
--               added to its numbers, so that two regions never write over
--               each other's.  Fixed: they go into the save.
--   lastSprite, badSprite
--               past the last number its game shows badSprite
--               (pokefirered/src/event_object_movement.c:2045)
return {
  {
    id = "kanto",
    name = "Kanto",
    games = { "firered", "leafgreen" },
    gamesText = "FireRed or LeafGreen",
    mapPrefixes = { "FR_", "SEVII_" },
    tag = "kanto.",
    flags = 0x10000,
    vars = 0x20000,
    sprites = 10000,
    lastSprite = 151,
    badSprite = 16,
  },
}
