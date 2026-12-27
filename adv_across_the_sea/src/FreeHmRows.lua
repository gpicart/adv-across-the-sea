-- FREE HM's rows in a Pokemon's menu: FLASH and FLY, the two moves the games
-- only offer there.  The engine runs a row that carries a `move`, as it does
-- for a Pokemon that knows it.
local FreeHmRows = {}

FreeHmRows.NAMES = { "FLASH", "FLY" }
FreeHmRows.AT = 2 -- under SUMMARY, where the games put a Pokemon's moves
FreeHmRows.MOST = 9 -- rows that fit on the screen

-- `hasMove(name)`: whether FREE HM gives that move now.  A Pokemon that
-- knows one already has its row, named by `action`.
function FreeHmRows.add(rows, mon, context, hasMove)
  if type(rows) ~= "table" or context and context.battle or not mon or mon.isEgg or mon.egg then return rows end
  local there, at = {}, FreeHmRows.AT
  for _, row in ipairs(rows) do
    there[tostring(row.move or row.action)] = true
  end
  for _, name in ipairs(FreeHmRows.NAMES) do
    if not there[name] and #rows < FreeHmRows.MOST and hasMove(name) then
      table.insert(rows, at, { move = name, label = name })
      at = at + 1
    end
  end
  return rows
end

return FreeHmRows
