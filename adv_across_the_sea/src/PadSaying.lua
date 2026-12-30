-- What a page of ours says and asks in the box of the POKéPAD
-- (src/PadPieces.lua): `said` of the page, { text, answers, cursor, after }.
local folder = (...):gsub("[^.]+$", "")
local PadAnswers = require(folder .. "PadAnswers")

local PadSaying = {}
local Page = {}

-- What is said, and what comes after it.
function Page:say(text, after) self.said = { text = text, after = after } end

-- `after` is called with the number of the answer; with none for B.
function Page:ask(text, answers, after)
  self.said = { text = text, answers = answers, cursor = 1, after = after }
end

-- `answer`: which one, or none when it is left with B.
function Page:goOn(answer)
  local after = self.said.after
  self.said = nil
  if after then after(answer) end
end

function Page:hear(input)
  local said = self.said
  if input:wasPressed("b") or input:wasPressed("a") then
    self:sound()
    return self:goOn(input:wasPressed("a") and said.cursor or nil)
  end
  if not said.answers then return end
  input = PadAnswers.sideways(input)
  local to = input:wasPressed("up") and 1 or input:wasPressed("down") and 2 or said.cursor
  if to ~= said.cursor then
    self:sound()
    said.cursor = to
  end
end

-- `page`: a class with a `sound` of its own.
function PadSaying.lend(page)
  for name, act in pairs(Page) do page[name] = act end
  return page
end

return PadSaying
