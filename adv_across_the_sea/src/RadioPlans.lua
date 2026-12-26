-- The five floors of Goldenrod's RADIO TOWER, after the plan they always had,
-- with the letters of src/HideoutPlans.lua.
--
-- Two rows of wall are added above, and one of the dark below.
local RadioPlans = {
  {
    " x....xxx.xxx.....x ",
    " .................. ",
    " .................. ",
    " .................. ",
    " ....xxxxxxxxxx.... ",
    " ....x........x.... ",
    " ....x........x.... ",
  },
  {
    " .........xxx...... ",
    " .................. ",
    " ...........#..xxxx ",
    " x...xxxx...#..xxxx ",
    " x...xxxx...#...xx. ",
    " x....x.....#...xx. ",
    " x..........#...... ",
  },
  {
    " ...........xxx  .. ",
    " ..............  .. ",
    " ...xx..xx......... ",
    " .................. ",
    " .................. ",
    " x.xx..xx..xx.x  .. ",
    " x............x  .. ",
  },
  {
    " ...xxx....  ...... ",
    " ..........  ...... ",
    " .....xx...  ..xxxx ",
    " ..........  ..xxxx ",
    " .xx....xx.  ...xx. ",
    " ..........  ...xx. ",
    " ..........  ...... ",
  },
  {
    " .....x  xx......xx ",
    " ......  .......... ",
    " .xx...  xxxxxxxx.  ",
    " ...x..  xxxxxxxx.  ",
    " ...xxx  ...xx....  ",
    " ......  ...xx....  ",
    " ......  .........  ",
  },
}

for _, plan in ipairs(RadioPlans) do
  local dark = (" "):rep(#plan[1])
  table.insert(plan, 1, dark)
  table.insert(plan, 1, dark)
  plan[#plan + 1] = dark
end

return RadioPlans
