-- What the suites share: checks that count, and loading the mod's modules.
local Kit = {}

function Kit.new()
  local t = { failures = 0, checks = 0 }
  function t.check(cond, msg)
    t.checks = t.checks + 1
    if not cond then t.failures = t.failures + 1; print("FAIL " .. msg) end
    return cond
  end
  function t.equal(got, want, msg)
    return t.check(got == want, ("%s: got %s, expected %s"):format(msg, tostring(got), tostring(want)))
  end
  function t.finish()
    print(("%d/%d checks passed"):format(t.checks - t.failures, t.checks))
    os.exit(t.failures == 0 and 0 or 1)
  end
  return t
end

-- Every line of a call fits: the box takes two of 36 letters.  The words that
-- are filled in are as long as they get.
local LONGEST = { ["{PLAYER}"] = "BRENDAN", ["{REGION}"] = "JOHTO", ["{MON}"] = "WIGGLYTUFF",
  ["{PLACE}"] = "RESORT GORGEOUS",
  ["{MOM}"] = "SAPPHIRE's MOM", ["{KID}"] = "SAPPHIRE", ["%d"] = "251" }
function Kit.fits(t, words, what)
  words = words:gsub("{%u+}", LONGEST):gsub("%%d", LONGEST)
  for page in (words:gsub("\\p", "\f") .. "\f"):gmatch("(.-)\f") do
    local lines = 0
    for line in (page .. "\n"):gmatch("(.-)\n") do
      lines = lines + 1
      local length = #line:gsub("[\128-\191]", "")
      t.check(length <= 36, ("%s: %d letters in \"%s\""):format(what, length, line))
    end
    t.check(lines <= 2, what .. ": two lines a page")
  end
end

-- By the name `require` knows it by, as main.lua loads it: some modules load
-- the ones beside them.
function Kit.module(name)
  return require("adv_across_the_sea.src." .. name)
end

-- The engine's constants of FireRed and Emerald.
function Kit.constants()
  package.path = (os.getenv("ENGINE") or ".upstream") .. "/?.lua;" .. package.path
  local Constants = require("src.core.game3.constants")
  return Constants.of("firered"), Constants.of("emerald")
end

function Kit.numbers()
  return Kit.module("RegionNumbers").new(Kit.kanto(), Kit.constants())
end

-- The first region of the table: Kanto.
function Kit.kanto()
  return Kit.module("Regions")[1]
end

return Kit
