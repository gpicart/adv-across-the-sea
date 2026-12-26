-- The cursor of a list that is longer than what is seen of it.  `list` keeps
-- `chosen`, the number of the row under the cursor, and `top`, how many rows
-- are above the first one that is seen.  Pure Lua.
local ListCursor = {}

-- The list scrolls only as far as it takes to see the cursor.  `count`: how
-- many rows there are; `rows`: how many are seen at once.
function ListCursor.follow(list, count, rows)
  local last = math.max(0, count - rows)
  list.top = math.min(last, math.max(list.chosen - rows, math.min(list.top, list.chosen - 1)))
end

-- Up and down.  From one end it goes round to the other, but not while the
-- button is `held`.  Whether it moved.
function ListCursor.move(list, count, rows, by, held)
  local to = list.chosen + by
  if to < 1 or to > count then
    if held or count < 2 then return false end
    to = to < 1 and count or 1
  end
  list.chosen = to
  ListCursor.follow(list, count, rows)
  return true
end

return ListCursor
