-- The woods between Olivine City and the sea, north of Route 40: only seen,
-- from both, and never walked.
return {
  id = "JO_OLIVINE_WOODS",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "w",
  grid = [[
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
    ^^^^^^^^tttttttttttttttt
  ]],
  connections = {
    { map = "JO_ROUTE_40", dir = "south", offset = 0 },
    { map = "JO_OLIVINE_CITY", dir = "east", offset = 0 },
  },
  things = { { "beachHouseTop", 18, 19 } }, doors = {}, people = {}, signs = {}, scenes = {},
}
