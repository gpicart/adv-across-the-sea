-- Route 43, from Mahogany Town up to the LAKE OF RAGE: through a gate where
-- two men in black ask for money, or around it, over the grass.
local function trainer(who, name, x, y, facing, sight, says)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
end

return {
  id = "JO_ROUTE_43",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttt,btttttt,,,,tttttttttttt
    tttt,bttttttff,,tttttttttttt
    tttt,btttttt,f,,,,tttttttttt
    tttt,btttttt,,,,,itttttttttt
    tttt,btttttttt,,,,tttttttttt
    tttt,btttttttt,,,,tttttttttt
    tttt,,ttttttttgg,,,,,,tttttt
    tttt,,ttttttttgg,,,,,,tttttt
    ttttggggttttgggggg,,,,f,tttt
    ttttggggttttgggggg,,,,,,tttt
    tttttt,,ttttggggttttgg,,tttt
    tttttt,,ttttggggttttgg,,tttt
    ttttttb,ooooggttttttgg,ftttt
    ttttttb,ooooggttttttgg,,tttt
    ttttttb,ooooggttttgggg,,tttt
    ttttttb,ooooggttttgggg,,tttt
    ttttttb,,,ggggttggggtt,,tttt
    ttttttb,,,ggggttggggtt,,tttt
    ttttttttoooottttggggtt,,tttt
    ttttttttoooottttggggtt,,tttt
    ttttttttoooottggffggtt,,tttt
    ttttttttoooottgg,fggtt,,tttt
    ttttttbboooottggttggtt,,tttt
    ttttttbboooottggttggtt,,tttt
    ttttbbbbooooggf,ttggtt,,tttt
    tttt,,,boooogg,fttggtt,,tttt
    tttt,,,booooggggtt,,tt..tttt
    tttt,,,booooggggtt,,tt..tttt
    ttttb,,,oooo,,tttt........tt
    ttttbbb,oooo,,tttt........tt
    ttttttbbooooggtt,,........tt
    ttttttbbooooggtt,,........tt
    tttttt^^^^^^ggttf,..,....,tt
    tttttt^^^^^^ggtt,f..,,,,,,tt
    tttt^^^^^^^^ggtt,,..,,,,,,tt
    tttt^^^^^^^^ggttvvVV,,,,,,tt
    ^^^^^^^^^^^^ggtt,,..,,,,,,tt
    ^^^^^^^^^^^^ggttvvVV,....,tt
    ^^^^^^^^^^^^ggttf,.......,tt
    ^^^^^^^^^^^^ggtt,f.......,tt
    ^^^^^^^^^^^^ggtt,,..i,tttttt
    ^^^^^^^^^^^^ggtt,,..,,tttttt
    ^^^^^^^^ttf,,,,,,,..tttttttt
    ^^^^^^^^tt,f,,,,,,..tttttttt
    ^^^^^^^^tt,,........tttttttt
    ^^^^^^^^tt,,........tttttttt
    ^^^^^^^^ttf,....,,tttttttttt
    ^^^^^^^^tt,,....f,tttttttttt
    ^^^^^^^^^^^^....,,tttttttttt
    ^^^^^^^^^^^^....,ftttttttttt
    ^^^^^^^^^^^^....tttt^^^^^^^^
    ^^^^^^^^^^^^...itttt^^^^^^^^
    ^^^^^^^^^^^^....tttt^^^^^^^^
    ^^^^^^^^^^^^....tttt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
    ^^^^^^^^^^^^,,,,,,tt^^^^^^^^
  ]],
  connections = {
    { map = "JO_LAKE_OF_RAGE", dir = "north", offset = -6 },
  },
  things = {
    { "gateBehind", 11, 61 }, { "gateLightBehind", 12, 53 }, { "gate", 20, 37 }, { "gateLight", 21, 38 },
    { "gateLightBehind", 21, 31 },
  },
  doors = {
    { 22, 37, "opening", to = "JO_ROUTE_43_GATE", at = 1 },
    { 22, 31, "down", to = "JO_ROUTE_43_GATE", at = 2 },
    { 21, 31, "down", to = "JO_ROUTE_43_GATE", at = 2, aside = true },
    { 23, 31, "down", to = "JO_ROUTE_43_GATE", at = 2, aside = true },
    { 24, 31, "down", to = "JO_ROUTE_43_GATE", at = 2, aside = true },
    { 13, 53, "down", to = "JO_MAHOGANY_GATE", at = 2 },
    { 14, 53, "down", to = "JO_MAHOGANY_GATE", at = 2, aside = true },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 6, 28, "down", name = "cut1" },
    trainer("OBJ_EVENT_GFX_POKE_MANIAC", "ben", 17, 5, "left", 3,
      "I never miss MARY on the radio. With\na voice like that, who needs a face?"),
    trainer("OBJ_EVENT_GFX_POKE_MANIAC", "brent", 17, 20, "up", 4,
      "I'd be happy with just one rare\nPOKéMON of my own."),
    trainer("OBJ_EVENT_GFX_POKE_MANIAC", "ron", 18, 7, "right", 3,
      "Everybody likes different ones, and\nthat's fine. It isn't all about\\lpower."),
    trainer("OBJ_EVENT_GFX_FISHER", "marvin", 8, 16, "left", 1,
      "KURT makes a BALL for POKéMON that\nare fished. It beats any other!"),
    trainer("OBJ_EVENT_GFX_PICNICKER", "tiffany", 13, 25, "right", 4,
      "Tell me that my CLEFAIRY isn't the\nprettiest thing you've ever seen!"),
    trainer("OBJ_EVENT_GFX_CAMPER", "spencer", 17, 42, "down", 4,
      "What's going on at the LAKE OF RAGE?\nWe wanted to camp there!"),
    { "fruitTree", 5, 26, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_43", "ITEM_PECHA_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 16, 34, "down", name = "ball", hidden = "ROUTE_43_ETHER",
      found = "ITEM_MAX_ETHER" },
  },
  signs = {
    { 17, 3, "ROUTE 43\nLAKE OF RAGE - MAHOGANY TOWN" },
    { 15, 51, "ROUTE 43\nLAKE OF RAGE - MAHOGANY TOWN" },
    { 20, 40, "TIPS FOR TRAINERS\\pEvery type is good against some, and\nbad against others.\\p"
      .. "Know them, and you may beat POKéMON\nof higher levels than yours." },
  },
  scenes = {},
}
