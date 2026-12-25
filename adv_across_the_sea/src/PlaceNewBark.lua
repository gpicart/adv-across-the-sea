-- New Bark Town: Elm's laboratory, the player's home, two neighbours and a
-- beach.  Around it there are eight cells to each side and six above and two
-- below that nobody reaches, so that the sea is seen going on.
return {
  id = "JO_NEW_BARK_TOWN",
  mapType = 1, -- a town
  song = "MUS_LITTLEROOT",
  border = "t",
  grid = [[
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    tttttttttt,,,,,,,,,,,,,,,,,,,,,b~~~~~~wwwwwwww
    tttttttttt,,,gf,,,,,,,,,,,,,,,,b~~~~~~wwwwwwww
    tttttttttt,,,,,,,,,,,,,,,gh,,,,b~~~~~~wwwwwwww
    tttttttttt,,,,,,,,,,,,,,,,h,,,,b~~~~~~wwwwwwww
    tttttttttt,,,,,,,,,,,,f,,,,f,,,ss~~~~~wwwwwwww
    tttttttttt,,,,,,,..,,,g,,,,g,,sss~~~~~wwwwwwww
    tttttttttt,,,,,,,..,,b,,..,,,,sss~~~~~wwwwwwww
    tttttttttt,,gh,,,..g......,,,,sss~~~~~wwwwwwww
    ttttttbbbb,,,,,,,..h......,,,,sss~~~~~wwwwwwww
    ::::::::......................ssss~~~~wwwwwwww
    ::::::::......................ssss~~~~wwwwwwww
    ttttttbbbb,,,..,,,,...........ss=====~wwwwwwww
    tttttttttt,,b..b,,,,..........ssss~~~~wwwwwwww
    tttttttttt,,,,,,,,,f,,,,g,....,sss~~~~wwwwwwww
    tttttttttt,h,,,,h,,h,..,h,....,sss~~~~wwwwwwww
    tttttttttt,g,..,fbb,,..,f,....,sss~~~~wwwwwwww
    tttttttttt,,,.................,,ss~~~~wwwwwwww
    tttttttttt,,,.................,,,s~~~~wwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    tttttttttttttttttttttttttttttttt~~~~~~wwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
    ttttttttttttttttttttttttttttttttwwwwwwwwwwwwww
  ]],
  things = {
    { "lab", 14, 13 },
    { "playersHome", 23, 14 },
    { "home", 12, 23 },
    { "home", 20, 22 },
    { "sign", 11, 16 },
    { "sign", 20, 14 },
    { "sign", 27, 14 },
    { "sign", 19, 23 },
    { "cherry", 21, 10 },
    { "cherry", 29, 11 },
    { "cherry", 27, 16 },
    { "cherry", 10, 21 },
    { "cherry", 16, 21 },
    { "redPinwheel", 12, 16 },
    { "bluePinwheel", 15, 16 },
    { "goldPinwheel", 19, 20 },
    { "bluePinwheel", 29, 14 },
    { "redPinwheel", 24, 20 },
  },
}
