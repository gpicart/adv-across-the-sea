-- The TOHJO FALLS: a waterfall up from JOHTO, and another down to KANTO.
return {
  id = "JO_TOHJO_FALLS",
  mapType = 4, -- a cave
  song = "MUS_RG_MT_MOON",
  border = "#",
  grid = [[
    ##############################
    ##############################
    ##############################
    ##############################
    ########OOOOOOOOOOOOOOOO######
    ########OOOOOOOOOOOOOOOO######
    ##cc####OOOO######WWWWWW######
    ##cc####OOOO######WWWWWW######
    ##cc####WWWW######WWWWWW######
    ##cc####WWWW######WWWWWW######
    ##OO####WWWW######OOOOOO######
    ##OO####WWWW######OOOOOO######
    ##OOOOOOOOOO######OOOO**######
    ##OOOOOOOOOO######OOOO**######
    ##**OOOOOOcccc####OOOOcccccc##
    ##**OOOOOOcccc####OOOOcccccc##
    ##############################
    ##############################
    ##############################
    ##############################
    ##############################
  ]],
  things = { { "caveExit", 12, 16 }, { "caveExit", 24, 16 } },
  doors = {
    { 13, 15, "down", to = "JO_ROUTE_27", at = 2 },
    { 25, 15, "down", to = "JO_ROUTE_27", at = 3 },
  },
  people = {
    { "OBJ_EVENT_GFX_ITEM_BALL", 2, 6, "down", name = "ball1", hidden = "TOHJO_MOON_STONE", found = "ITEM_MOON_STONE" },
  },
  signs = {},
  scenes = {},
}
