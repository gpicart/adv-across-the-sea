-- New Bark Town: Elm's laboratory, the player's home, two neighbours, and the
-- pier to the sea.  Around it there are eight cells to each side and six above
-- and below that nobody reaches, so that the woods are seen going on.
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
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttt,,,,,,,,,,,,tttttttttttttttttt
    tttttttttttttttt,,,,,,,,,,,,tttttttttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,oh,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,hh,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,o,,,,,,,tttttttttttt
    tttttttt,,oo,,,,,,,......,,,,....,tttttttttttt
    tttttttt,,,,,,,,,,,......,,,,....,tttttttttttt
    ::::::::...........................,~~wwwwwwww
    ::::::::...........................====wwwwwww
    tttttttttttt,,,,,,....,,,,,,,,..,,,,~~wwwwwwww
    tttttttttttt,,,,,,....,,,,,,,,..,,,,~~wwwwwwww
    tttttttttttt,,,,,,....,,,,,,,,..,,tttttttttttt
    tttttttttttt,,........,,,,,,,,..,,tttttttttttt
    ttttttttoo,h,,........,,,,,,,,..,,tttttttttttt
    tttttttt,,,,,,,,,,....,,...,,,..,,tttttttttttt
    tttttttttttttttttt..............,,tttttttttttt
    tttttttttttttttttt..............,,tttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "fence", 16, 12 },
    { "sideFence", 16, 13 },
    { "sideFence", 16, 14 },
    { "lab", 18, 13 },
    { "mailbox", 17, 13 },
    { "turbine", 26, 12 },
    { "playersHome", 29, 15 },
    { "mailbox", 28, 15 },
    { "turbine", 34, 17 },
    { "home", 13, 22 },
    { "turbine", 17, 23 },
    { "home", 24, 24 },
    { "mailbox", 23, 24 },
    { "turbine", 28, 25 },
    { "sign", 20, 19 },
  },
}
