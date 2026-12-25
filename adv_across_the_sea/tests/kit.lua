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
