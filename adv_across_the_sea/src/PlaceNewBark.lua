-- New Bark Town: Elm's laboratory, the player's home and two neighbours.  The
-- rocks in the water close the way to the east until Johto's eight badges are
-- won.  Around it there are eight cells to each side and two above and below
-- that nobody reaches, so that the woods and the sea are seen going on.
return {
  id = "JO_NEW_BARK_TOWN",
  mapType = 1, -- a town
  song = "MUS_LITTLEROOT",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,ff,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,ff,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,f,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttt,,,,,,,,,,,......,,,,....,,,,,tttttttt
    tttttttt,,,ff,,,,,,......,,,,....,,,,,tttttttt
    ::::::::.........................,~~rrwwwwwwww
    ::::::::.........................,~~rrwwwwwwww
    ::::::::.........................,~~rrwwwwwwww
    xxxxxxxx,,,,,,,,,,i....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,,,,,tttttttt
    ttttttttttf,,,,,,,,....,,,,,,,,..,,,,,tttttttt
    ttttttttttf,...........,,,...,,..,tttttttttttt
    tttttttttt,,.....................,tttttttttttt
    tttttttttt,,,,,,,,,..............,tttttttttttt
    tttttttttt,,,,,,,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "fenceCorner", 16, 7 },
    { "fence", 17, 7 },
    { "sideFence", 16, 8 },
    { "sideFence", 16, 9 },
    { "sideFence", 16, 10 },
    { "lab", 18, 11 },
    { "mailbox", 17, 11 },
    { "playersHome", 29, 11 },
    { "mailbox", 28, 11 },
    { "home", 12, 21 },
    { "home", 25, 21 },
    { "mailbox", 24, 21 },
  },
}
