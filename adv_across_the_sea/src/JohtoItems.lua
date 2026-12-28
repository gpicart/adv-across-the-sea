-- The items of Johto that Emerald has not got.  A save keeps the numbers, so
-- they never change: 950 is the mapmaker's (src/MapItem.lua), and 960 to 973
-- are KURT's BALLS (src/KurtBalls.lua) and what he makes them of
-- (src/Apricorns.lua).
local folder = (...):gsub("[^.]+$", "")
local Apricorns = require(folder .. "Apricorns")
local ItemPicture = require(folder .. "ItemPicture")
local KurtBalls = require(folder .. "KurtBalls")

local JohtoItems = {}

JohtoItems.LIST = {
  {
    id = "SQUIRTBOTTLE", number = 951,
    description = "A bottle that looks\nlike SQUIRTLE. It's\nfor watering plants.",
    colors = { o = { 41, 57, 90 }, b = { 107, 181, 214 }, l = { 173, 222, 247 }, d = { 66, 132, 173 },
      w = { 255, 255, 255 }, r = { 189, 74, 57 }, y = { 247, 214, 132 }, s = { 206, 148, 74 }, k = { 0, 0, 0 },
      c = { 140, 206, 255 } },
    picture = {
      "........................", "........................", "..........oooo..........", ".........ollbbo.........",
      "...c....olllbbbo........", "..c.c...obbkbkbo........", ".c..ooooobbkbkbdo.......", "....orrroobbbbbdo.......",
      ".c..orrrrobddddo........", "..c.ooooo.oddddo........", ".........oyyyyyso.......", "........oblyyyyysbo.ooo.",
      ".......oblyyyyyyssbooddo", "......oobolyyyyyssobodbo", ".......o.oyyyyyysso.obdo", ".........osyyyyysso.odo.",
      ".........oyyyyyysso.odo.", ".........oyyyyyyssoodo..", ".........oysssssssooo...", "........obbosssobbo.....",
      "........obdo.oo.obdo....", "........oooo....oooo....", "........................", "........................",
    },
  },
  {
    id = "SECRETPOTION", number = 952,
    description = "A strong medicine\nfrom CIANWOOD's\nPHARMACY.",
    colors = { o = { 57, 41, 82 }, g = { 148, 214, 231 }, l = { 222, 247, 255 }, p = { 189, 115, 222 },
      P = { 231, 173, 247 }, d = { 123, 66, 165 }, c = { 214, 165, 107 }, C = { 156, 107, 66 }, w = { 255, 255, 255 },
      r = { 222, 74, 82 } },
    picture = {
      "........................", "........................", ".........oooooo.........", "........occcccCo........",
      "........occcccCo........", ".........oooooo.........", ".........olggdo.........", ".........olggdo.........",
      "........orrrrrro........", ".......olggggggdo.......", "......olggggggggdo......", ".....olgggggggggggo.....",
      "....olPPPPPPPPPPPPdo....", "....olPwPppppppppddo....", "...olPwwwwwwwwwwppddo...", "...olPwrrwwrrrwwppddo...",
      "...oPpwrrwwrrrwwppddo...", "...oPpwwwwwwwwwwppddo...", "...oppppppppppppppddo...", "....oppppppppppppddo....",
      ".....oddddddddddddo.....", "......oooooooooooo......", "........................", "........................",
    },
  },
  {
    id = "RED SCALE", number = 953,
    description = "A scale of the red\nGYARADOS. It glows\nlike a flame.",
    colors = { o = { 82, 16, 33 }, r = { 222, 57, 57 }, R = { 255, 115, 99 }, d = { 165, 33, 49 },
      D = { 123, 24, 41 }, p = { 255, 189, 165 }, w = { 255, 255, 255 }, y = { 255, 214, 99 } },
    picture = {
      "........................", "........................", "..........oooo..........", "........oopRRroo........",
      ".......opwRRRrrdo.......", "......opwRRRrrrrdo......", ".....opwRRRrrrrrrdo.....", ".....opRRRrrrrrrrdo.....",
      "....opRRrrrrdddrrddo....", "....opRRrrddrrrddrdo....", "....oRRrrdrrRRrrdrdo....", "....oRRrdrrRRRRrrddo....",
      "....oRrrdrRRppRRrddo....", "....oRrdrrRpwwpRrddo....", "....orrdrRRpwwpRrdDo....", ".....orrdrRRppRrrDo.....",
      ".....orrdrrRRRrrdDo.....", "......orrdrrrrrdDo......", ".......orrdddddDo.......", "........odddDDDo........",
      ".........oodDoo.........", "...........oo...........", "........................", "........................",
    },
  },
  {
    id = "SEA CHARM", number = 954,
    description = "It calms whirlpools\nfor who has the\nGLACIERBADGE.",
    colors = { o = { 33, 49, 90 }, b = { 74, 148, 222 }, l = { 148, 214, 255 }, w = { 255, 255, 255 },
      d = { 41, 99, 173 }, g = { 239, 198, 90 }, G = { 181, 132, 57 }, n = { 24, 66, 123 } },
    picture = {
      "........................", "..........oooo..........", ".........oggGGo.........", ".........ogooGo.........",
      ".........ogGGGo.........", "........oogGGGoo........", "......oogggggGGGoo......", ".....oggolllllboGGo.....",
      "....oggolwwlbbbboGGo....", "....ogolwwlbbbbbdoGo....", "...oggolwlbbwwbbdoGGo...", "...ogolwlbwwllwbbdoGo...",
      "...ogollbwlbbblwbdoGo...", "...ogollbwbwwbbwbdoGo...", "...ogolbbwblbwbwbdoGo...", "...ogolbbbwbbwbwbdoGo...",
      "...oGoblbbbwwbbwbdoGo...", "....oGolbbbbbbwbdoGo....", "....oGGobbbbwwbddoGo....", ".....oGGodbbbbddoGo.....",
      "......ooGoddddnoGoo.....", "........ooGGGGGoo.......", "..........ooooo.........", "........................",
    },
  },
  {
    id = "BASEMENT KEY", number = 955,
    description = "It opens a door in\nthe UNDERGROUND of\nGOLDENROD CITY.",
    colors = { o = { 66, 49, 24 }, g = { 239, 198, 74 }, l = { 255, 247, 189 }, d = { 189, 132, 41 }, r =
      { 214, 74, 66 } },
    picture = {
      "........................", "..........oooo..........", "........ooggggoo........", ".......ogggggdddo.......",
      ".......oggggddddo.......", "......oggggooddddo......", "......ogggo..odddo......", "......oggdo..odddo......",
      "......ogdddooddddo......", ".......oddddddddo.......", ".......oddddddddo.......", "........oorrrdoo........",
      ".........olgdo..........", ".........olgdo..........", ".........olgdooo........", ".........olgdgggo.......",
      ".........olgddddo.......", ".........olgdooo........", ".........olgdoooo.......", ".........olgdggggo......",
      ".........olgdddddo......", "..........ooooooo.......", "........................", "........................",
    },
  },
  {
    id = "CARD KEY", number = 956,
    description = "It opens a shutter in\nthe RADIO TOWER.",
    colors = { o = { 33, 41, 74 }, b = { 90, 140, 222 }, l = { 173, 214, 255 }, d = { 57, 90, 165 },
      k = { 49, 49, 66 }, w = { 255, 255, 255 }, s = { 173, 181, 198 }, r = { 222, 66, 74 }, R = { 255, 148, 140 } },
    picture = {
      "........................", "........................", "........................", "........................",
      "........................", "...oooooooooooooooooo...", "..ollllllllllllllllllo..", "..olbbbbbbbbbbbbbbbbdo..",
      "..olbbbbbbbbbbbbbbbbdo..", "..olkkkkkkkkkkkkkkkkdo..", "..olkkkkkkkkkkkkkkkkdo..", "..olbbbbbbbbbbbbbbbbdo..",
      "..olbbbbbbbbbbbbbbbbdo..", "..olbwwwwwwwwbbRRRrbdo..", "..olbwsssssswbbRrrrbdo..", "..olbwwwwwwwwbbRrrrbdo..",
      "..olbssssssssbbrrrrbdo..", "..olbbbbbbbbbbbbbbbbdo..", "..oddddddddddddddddddo..", "...oooooooooooooooooo...",
      "........................", "........................", "........................", "........................",
    },
  },
  {
    id = "CLEAR BELL", number = 957,
    description = "A very old bell. Its\nsound is as clear as\nglass.",
    colors = { o = { 41, 49, 90 }, b = { 156, 206, 239 }, l = { 231, 247, 255 }, d = { 99, 148, 206 }, w =
      { 255, 255, 255 },
      g = { 247, 206, 90 }, G = { 189, 140, 49 } },
    picture = {
      "........................", "..........oooo..........", ".........oggggo.........", ".........ogoogo.........",
      ".........oggggo.........", ".........oblbbo.........", "........oblbbbdo........", ".......obllbbbbdo.......",
      ".......obwlbbbbdo.......", "......obwlbbbbbbdo......", "......obblbbbbbbdo......", "......obblbbbbbbdo......",
      "......oggggggggGGo......", ".....obbllbbbbbbddo.....", ".....obbwlbbbbbbddo.....", "....obblllbbbbbbbddo....",
      "...obblllbbbbbbbbdddo...", "..oggggggggggggggGGGGo..", "...ooooooooGGoooooooo...", ".........oggggo.........",
      ".........oggGGo.........", "..........oooo..........", "........................", "........................",
    },
  },
  {
    id = "SILVER WING", number = 958,
    description = "A strange feather that\nshines like silver and\nsmells of the sea.",
    colors = { o = { 57, 66, 107 }, w = { 255, 255, 255 }, l = { 222, 231, 247 }, s = { 173, 189, 222 },
      d = { 123, 140, 189 }, q = { 247, 247, 255 }, b = { 99, 132, 206 } },
    picture = {
      "........................", ".................oooo...", "..............ooolllo...", "............oolwwwlqo...",
      "..........oolwwwllqso...", ".........olwwwwllqlso...", "........olwwwwllqllso...", ".......olwwwwllqllsdo...",
      "......olwwwwllqllsdo....", "......olwwwllqllssdo....", ".....olwwwllqllssdo.....", ".....olwwllqllssddo.....",
      "....oblwllqllssddo......", "....oblllqllssddo.......", "....obblqllssddo........", "....obbqllssddo.........",
      "....obqbllsddo..........", ".....oqbbbddo...........", "....oqobbboo............", "...oqo.ooo..............",
      "..oqo...................", "..oo....................", "........................", "........................",
    },
  },
  {
    id = "RAINBOW WING", number = 959,
    description = "A strange feather that\nshines in seven colors.\nIt is warm.",
    colors = { o = { 90, 41, 49 }, w = { 255, 222, 165 }, O = { 255, 181, 99 }, R = { 214, 57, 66 },
      r = { 247, 115, 74 },
      Y = { 255, 247, 148 }, y = { 247, 206, 66 }, G = { 189, 239, 132 }, g = { 90, 198, 115 }, b = { 74, 148, 222 },
      s = { 231, 148, 66 }, d = { 181, 82, 57 }, q = { 255, 255, 247 } },
    picture = {
      "........................", ".................oooo...", "..............oooRRRo...", "............oorOOORqo...",
      "..........oorwwwRRqso...", ".........orwwwwrrqRso...", "........oyYwwwrrqrRso...", ".......oyYYYwrrqrrsdo...",
      "......oyYYYYyrqrrsdo....", "......ogYYYyyqrrssdo....", ".....ogGGYyyqyyssdo.....", ".....ogGGgyqyyssddo.....",
      "....obgGggqyyssddo......", "....obgggqggssddo.......", "....obbgqggssddo........", "....obbqggssddo.........",
      "....obqbggsddo..........", ".....oqbbbddo...........", "....oqobbboo............", "...oqo.ooo..............",
      "..oqo...................", "..oo....................", "........................", "........................",
    },
  },
  {
    id = "LOST ITEM", number = 974,
    description = "A CLEFAIRY doll that\nsomebody left behind in\nVERMILION CITY.",
    colors = { o = { 107, 41, 66 }, p = { 255, 181, 189 }, P = { 255, 222, 222 }, d = { 231, 132, 156 },
      b = { 123, 74, 66 }, k = { 41, 33, 49 }, w = { 255, 255, 255 }, r = { 222, 74, 107 }, t = { 206, 148, 99 },
      s = { 189, 99, 132 } },
    picture = {
      "........................", "....oo............oo....", "...obbo..........obbo...", "...obbpo...oo...opbbo...",
      "...opPppooooPoooppPpo...", "....oPPPPPPddPPPPPPo....", "....oPPPPPdPpPdPPPpo....", "...oPPPPPPPddPPPPPppo...",
      "...oPPkwPPPPPPPkwPppo...", "...oPPkkPPPPPPPkkPppo...", "...oPrPPPkkkkkPPPrpdo...", "...opPPPPPkrkPPPPppdo...",
      "....oppPPPPkPPPPpppo....", "..oooopppppppppppdoooo..", ".oPPpoodddddddddoopPPpo.", ".oppdpoPPPPPPPpdoopdppo.",
      "..oooooPPPPPPPpppdoooo..", ".....oPPPPPPPPPppdo.....", ".....oPPPPPPPPPppdo.....", ".....oppPPPPPPpppdo.....",
      "....oppppdooooopppdo....", "....obpppdo...opppbo....", ".....ooooo.....oooo.....", "........................",
    },
  },
  {
    id = "PASS", number = 975,
    description = "A ticket for the\nMAGNET TRAIN, as often\nas you like.",
    colors = { o = { 33, 49, 90 }, w = { 255, 255, 255 }, l = { 222, 231, 247 }, s = { 173, 189, 222 },
      b = { 49, 107, 206 }, B = { 90, 156, 239 }, r = { 222, 74, 66 }, g = { 181, 226, 247 }, y = { 247, 206, 74 },
      Y = { 206, 148, 41 } },
    picture = {
      "........................", "........................", "........................", "........................",
      "..oooooooooooooooooooo..", ".oBBBBBBBBBBBBBBBBBBBBo.", ".oBbbbbbbbbbbbbbbbbbbbo.", ".obbbbbbbbbbbbbbbbyybbo.",
      ".owwwwwwwwwwwwwwwyYYywo.", ".owwwwwwwwwwwwwwwwyywlo.", "..owoooooooowwwwwwwwlo..", "..owobbbbbbbooowwwwllo..",
      "..owowwgowgowgoowwwllo..", ".owwowwwwwwwwwgoowwwlso.", ".owworrrrrrrrrrrrowllso.", ".owwobbbbbbbbbbbbowllso.",
      ".owwwoooooooooooowwllso.", ".olwssssssssssssssslsso.", ".olllllllllllllllllssso.", "..oooooooooooooooooooo..",
      "........................", "........................", "........................", "........................",
    },
  },
  {
    id = "BLUE CARD", number = 976,
    description = "It holds the points\nof BUENA's PASSWORD.\nThere's room for 30.",
    colors = { o = { 24, 41, 90 }, b = { 49, 115, 214 }, B = { 107, 173, 247 }, d = { 33, 82, 165 },
      w = { 255, 255, 255 }, l = { 206, 226, 247 }, p = { 239, 99, 140 }, P = { 255, 173, 198 },
      y = { 255, 222, 90 } },
    picture = {
      "........................", "........................", "........................", "........................",
      "...oooooooooooooooooo...", "..oBBBBBBBBBBBBBBBBBBo..", "..oBbbbbbbbbbbbbbbbbdo..", "..oBbppbppbbbbbbbbybdo..",
      "..oBpPpppppbwwwwbyyydo..", "..oBppppppppbbbbbbybdo..", "..oBbppppppbwwwwwwbbdo..", "..oBbbppppbbbbbbbbbbdo..",
      "..oBbbbppbbbbbbbbbbbdo..", "..olllllllllllllllllllo.", "..owwwwwwwwwwwwwwwwwlo..", "..owppwppwppwllwllwllo..",
      "..owppwppwppwllwllwllo..", "..owwwwwwwwwwwwwwwwwlo..", "..olllllllllllllllllo...", "...oooooooooooooooooo...",
      "........................", "........................", "........................", "........................",
    },
  },
  {
    id = "GS BALL", number = 977,
    description = "A mysterious BALL that\nnobody can open. Who\nis it for?",
    colors = { o = { 41, 33, 57 }, k = { 90, 82, 107 }, w = { 255, 255, 255 }, h = { 255, 247, 189 },
      g = { 247, 206, 74 }, G = { 206, 148, 41 }, e = { 123, 74, 24 }, l = { 247, 250, 255 }, s = { 198, 206, 222 },
      S = { 148, 156, 189 } },
    picture = {
      "........................", "........................", ".........oooooo.........", ".......oooggggooo.......",
      "......ogggggggggGo......", ".....ogheeeggeeeGGo.....", "....oghhehhggeggGGGo....", "...ogghheheggeeeGGGGo...",
      "...ogghheheggggeGGGGo...", "..oogggheeeggeeeGGGGoo..", "..ogggggggooooggGGGGGo..", "..ooooooooowwooooooooo..",
      "..okkkkkkowwwwokkkkkko..", "..ooooooooowwooooooooo..", "..oosslllloooosSSSSSoo..", "...osslllllssssSSSSSo...",
      "...osslllllssssSSSSSo...", "....osslllsssssSSSSo....", ".....osssssssssSSSo.....", "......osssssssSSSo......",
      ".......ooosssSooo.......", ".........oooooo.........", "........................", "........................",
    },
  },
}

-- Their numbers by the name a step gives them.
function JohtoItems.numbers()
  local out = {}
  for _, list in ipairs({ JohtoItems.LIST, KurtBalls.LIST, Apricorns.LIST }) do
    for _, item in ipairs(list) do out["ITEM_" .. item.id:gsub(" ", "_")] = item.number end
  end
  return out
end

-- Returns why not when the game refuses one.
function JohtoItems.register(content)
  for _, item in ipairs(JohtoItems.LIST) do
    local ok, reason = content.items:register(item.id, { name = item.id, index = item.number, price = 0,
      pocket = "KEY_ITEMS", description = item.description })
    if not ok then return item.id .. ": " .. tostring(reason) end
  end
end

function JohtoItems.install(engine)
  for _, item in ipairs(JohtoItems.LIST) do ItemPicture.wrap(engine, item.number, item.picture, item.colors) end
end

return JohtoItems
