-- Route 45, down the mountain from Blackthorn City: hills and ledges, so that
-- there are many ways down and only a long one back up.
local function hunter(who, name, x, y, facing, sight, says, more)
  local row = { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

return {
  id = "JO_ROUTE_45",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "^",
  grid = [[
    ^^^^^^^^,,,..,^^^^^^
    ^^^^^^^^,,,..,^^^^^^
    ^^^^^^^^,f,..,^^^^^^
    ^^^^^^^^f,,..,^^^^^^
    ^^^^^^,,,,i..,^^^^^^
    ^^^^^^,,,,,..,^^^^^^
    ^^,,.........,,,^^^^
    ^^,,.........,,,^^^^
    ^^^^..^^^^..,,,,^^^^
    ^^^^..^^^^vvvvvv^^^^
    ^^^^gg^^^^,,gggggg^^
    ^^^^gg^^^^,,gggggg^^
    ^^^^gg^^^^,,^^^^,,^^
    ^^^^gg^^^^vv^^^^vv^^
    ^^^^gg^^^^,,^^^^,,^^
    ^^^^gg^^^^,,^^^^,,^^
    ^^gggg^^^^,,^^^^,,^^
    ^^gggg^^^^vv^^^^,,^^
    ^^,,gg^^^^gg^^^^,,^^
    ^^,,gg^^^^gg^^^^vv^^
    ^^,,,,,>gggg^^^^..^^
    ^^,,,,,>gggg^^^^..^^
    ^^,,,,,>gggggg....^^
    ^^vvvvvJgggggg....^^
    ^^,,,,,,^^^^,,^^^^^^
    ^^,f,,,,^^^^vv^^^^^^
    ^^,,,,f,^^^^,,^^^^^^
    ^^,f,,,,^^^^,,^^^^^^
    ^^,,,,^^^^^^,,^^^^^^
    ^^vvvv^^^^^^vv^^^^^^
    ^^f,,,^^^^gggg^^^^^^
    ^^,,,f^^^^gggg^^^^^^
    ^^,,,,<,gggggg^^^^^^
    ^^,,,,<,gggggg^^^^^^
    ^^^^..<,,,,,^^^^^^^^
    ^^^^..Lvvvvv^^^^^^^^
    ^^^^........^^^^^^^^
    ^^^^........^^^^^^^^
    ^^^^..^^^^..^^^^^^^^
    ^^^^..^^^^..^^^^^^^^
    ^^^^..^^^^..^^^^^^^^
    ^^^^vv^^^^..^^^^^^^^
    ^^^^gg^^^^..,,^^^^^^
    ^^^^gg^^^^..f,^^^^^^
    ^^^^gg^^^^..,,^^^^^^
    ^^^^gg^^^^vvvv^^^^^^
    ^^gggg^^^^,,,,^^^^^^
    ^^gggg^^^^vvvv^^^^^^
    ^^gggg^^^^,,,,^^^^^^
    ^^gggg^^^^,,,,^^^^^^
    ^^gg,,,,<,,,,,^^^^^^
    ^^gg,,,,<,,,,,^^^^^^
    ^^,,,,,,<,,,,,f,^^^^
    ^^f,,,,,Lvvvvvvv^^^^
    ^^,,^^^^,,gggggg^^^^
    ^^vv^^^^,,gggggg^^^^
    ^^gg^^^^,,gggggggg^^
    ^^gg^^^^,,gggggggg^^
    ^^gg^^^^,,^^^^^^,,^^
    ^^gg^^^^vv^^^^^^vv^^
    ^^gg^^^^,,^^^^^^,,^^
    ^^gg^^^^vv^^^^^^,,^^
    ^^,,^^^^..^^^^^^,,^^
    ^^vv^^^^..^^^^^^,,^^
    ^^gggg,>..^^^^,,,,^^
    ^^gggg,>..^^^^,,,,^^
    ^^,,,,,>..^^^^,,,,^^
    ^^vvvvvJ..^^^^vvvv^^
    ^^,,......,,gggggg^^
    ^^,,......,,gggggg^^
    ^^,,..,,^^^^,,^^^^^^
    ^^,,..,,^^^^vv^^^^^^
    ^^^^..^^^^^^gg^^^^^^
    ^^^^..^^^^^^gg^^^^^^
    ^^^^..^^^^^^gg^^^^^^
    ^^^^..^^^^^^gg^^^^^^
    ..<,..^^^^..,,,,,,^^
    ..Lvvv^^^^..,,,,,f^^
    ......^^^^..oooo,,^^
    ......^^^^..oooo,,^^
    ,,,,..^^^^..oooo,,^^
    ,,,,..^^^^..oooo,,^^
    ^^^^..^^^^..,,,,,,^^
    ^^^^..^^^^..f,,,,,^^
    ^^^^..^^^^..^^^^^^^^
    ^^^^..^^^^vv^^^^^^^^
    ^^^^........^^^^^^^^
    ^^^^........^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = {
    { map = "JO_BLACKTHORN_CITY", dir = "north", offset = 0 }, { map = "JO_ROUTE_46", dir = "west", offset = 72 },
  },
  things = { { "mouth", 2, 5 } },
  doors = { { 2, 5, "opening", to = "JO_DARK_CAVE_EAST", at = 1 } },
  people = {
    hunter("OBJ_EVENT_GFX_HIKER", "erik", 10, 16, "right", 1,
      "I'll follow my nose and walk without a\nmap. That's how I got here from\\lCIANWOOD!"),
    hunter("OBJ_EVENT_GFX_HIKER", "michael", 15, 65, "right", 2,
      "I came to the mountain with a full bag\nof food. Now I have a full belly."),
    hunter("OBJ_EVENT_GFX_HIKER", "parry", 5, 28, "up", 2,
      "Losing makes me hungry. So does\nwinning."),
    hunter("OBJ_EVENT_GFX_HIKER", "timothy", 9, 65, "left", 1,
      "They say that I climb because the\nmountain is there.\\p"
        .. "No, I climb because my mother-in-law\nisn't."),
    hunter("OBJ_EVENT_GFX_BLACK_BELT", "kenji", 11, 50, "down", 2,
      "I'll train until I can break this hill\nin two. It's only fair to warn you."),
    hunter("OBJ_EVENT_GFX_COOLTRAINER_M", "ryan", 17, 18, "left", 1,
      "I see that you raise your POKéMON with\ncare.\\pThey'll remember it in a bad moment."),
    hunter("OBJ_EVENT_GFX_COOLTRAINER_F", "kelly", 17, 15, "left", 1,
      "A move that is too strong can hurt\nthose who use it.\\p"
        .. "I want to win, but not like that."),
    { "OBJ_EVENT_GFX_YOUNGSTER", 4, 70, "down", name = "tough", restless = true, talk = {
      { "say", "I'm really, really tough!\\p"
        .. "Where could I prove it? The stones\nhere don't seem impressed." },
    } },
    { "fruitTree", 16, 82, "down", name = "tree", talk = { { "fruit", "TREE_ROUTE_45", "ITEM_LEPPA_BERRY" } } },
    ball(6, 51, "ball1", "ROUTE_45_NUGGET", "ITEM_NUGGET"),
    ball(5, 66, "ball2", "ROUTE_45_REVIVE", "ITEM_REVIVE"),
    ball(6, 20, "ball3", "ROUTE_45_ELIXIR", "ITEM_ELIXIR"),
    ball(7, 33, "ball4", "ROUTE_45_MAX_POTION", "ITEM_MAX_POTION"),
  },
  buried = { { 13, 80, "ITEM_PP_UP", hidden = "ROUTE_45_HIDDEN_PP_UP" } },
  signs = { { 10, 4, "ROUTE 45\nThe road goes down the mountain" } },
  scenes = {},
}
