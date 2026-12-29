-- What is said in a call.  Emerald writes its calls with a page of dots that
-- ends in "Beep!", the caller's name before the first words ("DAD: Oh, ...")
-- and a page of dots that ends in "Click!".  In our box the ring, the tab and
-- the way it closes say all that, so it is taken out.
--
-- Texts are the engine's lists of pieces (scripting/text_ir.lua).
local CallWords = {}

local BEEP, CLICK = "^….*Beep!$", "^….*Click!$"
local SPEAKER = "^(%u[%u%.'s ]*): ?(.*)$" -- "RED's MOM", too

local function pagesOf(ir)
  local pages = { {} }
  for _, piece in ipairs(ir) do
    if piece.t == "eos" then break end
    if piece.t == "para" then
      pages[#pages + 1] = {}
    else
      table.insert(pages[#pages], piece)
    end
  end
  return pages
end

local function plain(page)
  local out = {}
  for _, piece in ipairs(page or {}) do out[#out + 1] = piece.s or " " end
  return table.concat(out)
end

local function joined(pages)
  local out = {}
  for number, page in ipairs(pages) do
    if number > 1 then out[#out + 1] = { t = "para" } end
    for _, piece in ipairs(page) do out[#out + 1] = piece end
  end
  out[#out + 1] = { t = "eos" }
  return out
end

-- The name on the first page, and that page without it.
local function speaker(page)
  local first = page and page[1]
  local name, rest = (first and first.s or ""):match(SPEAKER)
  if not name then return nil, page end
  local out = { { t = first.t, s = rest } }
  for index = 2, #page do out[index] = page[index] end
  return name, out
end

-- The words alone, and who says them when the text says it.  The text that
-- was given stays as it was.
function CallWords.read(ir)
  local pages = pagesOf(ir)
  if #pages > 1 and plain(pages[1]):find(BEEP) then table.remove(pages, 1) end
  if #pages > 1 and plain(pages[#pages]):find(CLICK) then table.remove(pages) end
  local name
  name, pages[1] = speaker(pages[1])
  return joined(pages), name
end

return CallWords
