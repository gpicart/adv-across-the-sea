-- A whirlpool that closes the way over the water until the SEA CHARM calms it,
-- held up by who has the badge of Mahogany Town: a row of a place's people.
-- `calm` is the flag it is gone with, and `look` its picture, if not the usual.
local ROUGH = { { "say", "A big whirlpool. Nobody could swim\nacross it." } }

return function(x, y, name, calm, look)
  local ask = { "ask", "A whirlpool blocks the way.\nHold up the SEA CHARM?", yes = {
    { "sound", "SE_M_WHIRLPOOL" },
    { "say", "The SEA CHARM shone, and the water\nbecame calm." },
    { "leave", name },
    { "set", calm },
  } }
  return { look or "whirlpool", x, y, "down", name = name, floats = true, hidden = calm, talk = {
    { "ifItem", "ITEM_SEA_CHARM", yes = { { "ifSet", "GLACIER_BADGE", yes = { ask }, no = ROUGH } }, no = ROUGH },
  } }
end
