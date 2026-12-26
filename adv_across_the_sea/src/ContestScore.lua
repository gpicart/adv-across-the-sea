-- Who wins the BUG-CATCHING CONTEST: what a caught POKéMON is worth, those of
-- the other contestants, and the order they come in.
local ContestScore = {}

-- { name, { species, points }, ... }: what each may bring.
ContestScore.RIVALS = {
  { "DON", { "KAKUNA", 214 }, { "METAPOD", 206 }, { "CATERPIE", 162 } },
  { "ED", { "BUTTERFREE", 288 }, { "BUTTERFREE", 270 }, { "CATERPIE", 170 } },
  { "NICK", { "SCYTHER", 326 }, { "BUTTERFREE", 292 }, { "PINSIR", 318 } },
  { "WILLIAM", { "PINSIR", 320 }, { "BUTTERFREE", 276 }, { "VENONAT", 246 } },
  { "BENNY", { "BUTTERFREE", 290 }, { "WEEDLE", 168 }, { "CATERPIE", 166 } },
  { "BARRY", { "PINSIR", 322 }, { "VENONAT", 254 }, { "KAKUNA", 214 } },
  { "CINDY", { "BUTTERFREE", 296 }, { "METAPOD", 210 }, { "CATERPIE", 172 } },
  { "JOSH", { "SCYTHER", 324 }, { "BUTTERFREE", 280 }, { "METAPOD", 208 } },
  { "SAMUEL", { "WEEDLE", 176 }, { "PINSIR", 316 }, { "CATERPIE", 168 } },
  { "KIPP", { "VENONAT", 252 }, { "PARAS", 244 }, { "KAKUNA", 216 } },
}
ContestScore.FIELD = 5 -- how many of them take part each day
local LUCK = 8

-- Strong, of good blood, and not too hurt.
function ContestScore.of(mon)
  local ivs = mon.ivs or {}
  local total, blood = mon.maxHp * 4, 0
  for _, name in ipairs({ "atk", "def", "spe", "spa", "spd" }) do
    total, blood = total + mon[name], blood + (ivs[name] or 0)
  end
  return total + math.floor((blood + (ivs.hp or 0)) / 6) + math.floor(mon.hp / 8)
end

-- `random(n)`: from 1 to n.  Which of the rivals come, by their place above.
function ContestScore.draw(random)
  local all, out = {}, {}
  for i = 1, #ContestScore.RIVALS do all[i] = i end
  for i = 1, ContestScore.FIELD do out[i] = table.remove(all, random(#all)) end
  return out
end

-- { name, species, points } of everybody, the best first.  `own`: the
-- player's, marked `player`, or nil when they caught nothing; they win a tie.
function ContestScore.order(rivals, own, random)
  local out = { own }
  for _, index in ipairs(rivals) do
    local row = ContestScore.RIVALS[index]
    local bug = row[1 + random(3)]
    out[#out + 1] = { name = row[1], species = bug[1], points = bug[2] + random(LUCK) - 1 }
  end
  table.sort(out, function(a, b)
    if a.points ~= b.points then return a.points > b.points end
    if a.player or b.player then return a.player == true end
    return a.name < b.name
  end)
  return out
end

return ContestScore
