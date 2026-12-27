-- What is said on the RADIO, cut in pages of two lines.  Pure Lua.
local RadioTalk = {}

local LINES = 2

-- `words` in lines no wider than `width`; `measure(text)` in pixels.
function RadioTalk.lines(words, width, measure)
  local out, line = {}, nil
  for word in words:gmatch("%S+") do
    local longer = line and line .. " " .. word or word
    if line and measure(longer) > width then
      out[#out + 1], line = line, word
    else
      line = longer
    end
  end
  out[#out + 1] = line
  return out
end

-- Each of `sentences` begins a page: { { "one line", "another" }, ... }.
function RadioTalk.pages(sentences, width, measure)
  local out = {}
  for _, words in ipairs(sentences) do
    for at, line in ipairs(RadioTalk.lines(words, width, measure)) do
      if (at - 1) % LINES == 0 then out[#out + 1] = {} end
      table.insert(out[#out], line)
    end
  end
  return out
end

return RadioTalk
