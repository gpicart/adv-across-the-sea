-- The eight BADGES of Johto for the passport (src/PassPages.lua), in the order
-- of src/PhoneProgress.lua.  They were drawn for this mod after what each one
-- stands for: two wings, a ladybug, a plain square, the fog's rings, a fist,
-- steel, a crystal of ice and a dragon.  A letter is a pixel; "k" is the line.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local JohtoBadges = { SIZE = 16 }

local LINE = "302838"

JohtoBadges.LIST = {
  {
    name = "ZEPHYR", colors = { a = "e8f0f8", b = "b0c0d8", c = "7888a8", d = "586888" },
    rows = {
      "................",
      ".kk..........kk.",
      ".kakk......kkbk.",
      ".kaaakk..kkbbck.",
      ".kaabaakkbbccck.",
      ".kabaabaabcbcck.",
      ".kaabaabbcbccdk.",
      "..kabaabbbccck..",
      "..kaabaabcbcdk..",
      "...kabaabbcck...",
      "...kaabaccbdk...",
      "....kabacbck....",
      ".....kaaccck....",
      "......kabck.....",
      ".......kkk......",
      "................",
    },
  },
  {
    name = "HIVE", colors = { a = "f8a098", b = "e84840", c = "b02830", d = "302838", e = "f8d8d0" },
    rows = {
      "................",
      ".....kkkkkk.....",
      "...kkaabbbbkk...",
      "..kaeabkkbbbck..",
      "..keabbkkbbbck..",
      ".kaabbbkkbkkbck.",
      ".kabkkbkkbkkbck.",
      ".kabkkbkkbbbbck.",
      ".kabbbbkkbbbbck.",
      ".kabbbbkkbkkbck.",
      ".kbbkkbkkbkkcck.",
      "..kbkkbkkbbbck..",
      "..kbbbbkkbbcck..",
      "...kkbbkkcckk...",
      ".....kkkkkk.....",
      "................",
    },
  },
  {
    name = "PLAIN", colors = { a = "fcf0a0", b = "f0c840", c = "c89020", d = "906010" },
    rows = {
      "................",
      ".......kk.......",
      "......kaak......",
      ".....kaaabk.....",
      "....kaabbbbk....",
      "...kaabkkbbbk...",
      "..kaabkaabkbbk..",
      ".kaabkaabbckbbk.",
      ".kabbkabbcckbck.",
      "..kabbkbcckbck..",
      "...kabbkkbbck...",
      "....kabbbbck....",
      ".....kbbbck.....",
      "......kcck......",
      ".......kk.......",
      "................",
    },
  },
  {
    name = "FOG", colors = { a = "d8b8f0", b = "a070d0", c = "7048a0", d = "f0e0fc" },
    rows = {
      "................",
      ".....kkkkkk.....",
      "...kkddaaabkk...",
      "..kddaaaabbbbk..",
      "..kdaakkkkbbbk..",
      ".kdaakabbbkbbck.",
      ".kaakabkkbbkbck.",
      ".kaakakaakbkbck.",
      ".kabkbkabkbkbck.",
      ".kabkbbkkbbkbck.",
      ".kabbkbbbbkbcck.",
      "..kabbkkkkbbck..",
      "..kbbbbbbbbcck..",
      "...kkbbbbcckk...",
      ".....kkkkkk.....",
      "................",
    },
  },
  {
    name = "STORM", colors = { a = "f0c0a0", b = "d08058", c = "985038", d = "fce0c8" },
    rows = {
      "................",
      "...kk.kk.kk.....",
      "..kddkddkddkkk..",
      "..kdakdakdakdak.",
      "..kabkabkabkabk.",
      "..kabkabkabkabk.",
      ".kkbbkbbkbbkbbk.",
      "kdakkkkkkkkkkbk.",
      "kdaaaaaaaabkbck.",
      "kaabbbbbbbbkbck.",
      ".kabbkkkkkkkbck.",
      ".kabbbbbbbbbbck.",
      "..kabbbbbbbbck..",
      "...kbbbbbbcck...",
      "....kkkkkkkk....",
      "................",
    },
  },
  {
    name = "MINERAL", colors = { a = "f8f8fc", b = "c8d0d8", c = "98a0b0", d = "687088" },
    rows = {
      "................",
      "....kkkkkkkk....",
      "...kaaaaaabbk...",
      "..kaakkkkkkbbk..",
      ".kaakaaaabbkcck.",
      ".kakaaaaabbbkck.",
      ".kakaaabbbbckck.",
      ".kakaaabbbcckck.",
      ".kakaabbbbcckck.",
      ".kakabbbbccckck.",
      ".kbkbbbbccccdck.",
      ".kbbkbbccccdcdk.",
      "..kbbkkkkkkcdk..",
      "...kbbccccddk...",
      "....kkkkkkkk....",
      "................",
    },
  },
  {
    name = "GLACIER", colors = { a = "e8f8fc", b = "98d8f8", c = "58a0e0", d = "3868b0" },
    rows = {
      ".......kk.......",
      "......kaak......",
      ".....kabbck.....",
      "..kkkkabbckkkk..",
      ".kaabbkbckbbcck.",
      ".kabbbbkkbbbcck.",
      "..kbbckaakbbck..",
      "...kkkaabckkk...",
      "...kkkabcckkk...",
      "..kabbkcckbbck..",
      ".kabbbbkkbbccck.",
      ".kbbcckbckbccdk.",
      "..kkkkabcckkkk..",
      ".....kbccdk.....",
      "......kcdk......",
      ".......kk.......",
    },
  },
  {
    name = "RISING", colors = { a = "88b0f0", b = "4870c8", c = "284890", d = "f0c840", e = "e84840", w = "f8f8f8" },
    rows = {
      "................",
      ".kk..........kk.",
      ".kdk........kdk.",
      ".kddkkkkkkkkddk.",
      "..kdkaabbbckdk..",
      "...kaabkkbbck...",
      "..kaabbkkbbcck..",
      ".kabbbbbbbbbcck.",
      ".kakkkabbckkkck.",
      ".kakwekbbkewkck.",
      ".kbbkkbbbckkcck.",
      "..kbbbbbbbccck..",
      "...kbbkbbkcck...",
      "....kbbbbcck....",
      ".....kkkkkk.....",
      "................",
    },
  },
}

local function rgb(hex)
  local value = tonumber(hex, 16)
  return { math.floor(value / 65536), math.floor(value / 256) % 256, value % 256 }
end

-- One beside the other, as the games keep theirs.
function JohtoBadges.sheet()
  local size = JohtoBadges.SIZE
  return Pixels.image(#JohtoBadges.LIST * size, size, function(pixels)
    for number, badge in ipairs(JohtoBadges.LIST) do
      local inks = { k = rgb(LINE) }
      for letter, hex in pairs(badge.colors) do inks[letter] = rgb(hex) end
      for y, row in ipairs(badge.rows) do
        for x = 1, size do pixels:dot(inks[row:sub(x, x)], (number - 1) * size + x - 1, y - 1) end
      end
    end
  end)
end

return JohtoBadges
