-- Route 37, where the trees turn yellow and red on the way to Ecruteak City.
local function twin(x, y, name, says)
  return { "OBJ_EVENT_GFX_LITTLE_GIRL", x, y, "down", name = name, trainer = "annanne", sight = 3,
    talk = { { "say", says } } }
end

return {
  id = "JO_ROUTE_37",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttt,ff,,,,,,,tttttttt
    tttttttttt,,f,,,,,,,tttttttt
    tttttttt,,ggggtt,,tttttttttt
    tttttttt,iggggttvvtttttttttt
    ttttttttggggggtt,,,,,,tttttt
    ttttttttggggggtt,,,,,,tttttt
    tttttttt,,,,,,tt,,,,,,tttttt
    ttttttttvv,,vvtt,,,,,,tttttt
    tttttttt......ttttff,,tttttt
    tttttttt......ttttf,,,tttttt
    tttttttt..tt..ttttffggtttttt
    tttttttt..tt..tttt,fggtttttt
    tttttttt......ttttggggtttttt
    tttttttt......ttttggggtttttt
    tttttttt,,..,,ttttggggtttttt
    tttttttt,,..,,ttttggggtttttt
    tttttttt,,..,,,f,,ggtttttttt
    tttttttt,,..,,,,f,ggtttttttt
  ]],
  connections = {
    { map = "JO_ROUTE_36", dir = "south", offset = -16 },
    { map = "JO_ECRUTEAK_CITY", dir = "north", offset = -9 },
  },
  things = {},
  doors = {},
  people = {
    twin(10, 12, "ann", "ANN: I can tell what my sister thinks,\nand what my POKéMON thinks."),
    twin(11, 12, "anne", "ANNE: We feel the same as our POKéMON\ndo. And now we feel sad."),
    { "OBJ_EVENT_GFX_BOY", 10, 6, "left", name = "greg", trainer = "greg", sight = 3, talk = {
      { "say", "Put them to sleep, or numb them, and\nhalf of the battle is yours." },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 20, 8, "down", name = "sunny", talk = {
      { "ifDay", "sunday", yes = {
        { "ifSet", "SUNNY_GAVE", yes = {
          { "say", "SUNNY: MONICA, TUSCANY, WESLEY,\nARTHUR, FRIEDA and SANTOS.\\p"
            .. "They're all bigger than me!" },
        }, no = {
          { "say", "SUNNY: Hi! I'm SUNNY of Sunday, so\ntoday is Sunday!\\p"
            .. "They told me to give this to you when\nyou came by!" },
          { "item", "ITEM_MAGNET" },
          { "set", "SUNNY_GAVE" },
          { "say", "SUNNY: And that's for…\\pUm… What was it…\\p"
            .. "Oh, yes! ELECTRIC-type moves get\nstronger! MONICA told me." },
        } },
      }, no = {
        { "say", "SUNNY: Is today Sunday?\nUm… I don't remember!" },
      } },
    } },
    { "fruitTree", 17, 5, "down", name = "tree1", talk = { { "fruit", "TREE_ROUTE_37_A", "ITEM_RED_APRICORN" } } },
    { "fruitTree", 20, 5, "down", name = "tree2", talk = { { "fruit", "TREE_ROUTE_37_B", "ITEM_BLUE_APRICORN" } } },
    { "fruitTree", 19, 7, "down", name = "tree3", talk = { { "fruit", "TREE_ROUTE_37_C", "ITEM_BLACK_APRICORN" } } },
  },
  buried = { { 8, 2, "ITEM_ETHER", hidden = "ROUTE_37_HIDDEN_ETHER" } },
  signs = { { 9, 3, "ROUTE 37\nECRUTEAK CITY to the north" } },
  scenes = {},
}
