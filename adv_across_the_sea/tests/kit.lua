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

function Kit.module(name)
  return dofile("adv_across_the_sea/src/" .. name .. ".lua")
end

-- The first region of the table: Kanto.
function Kit.kanto()
  return Kit.module("Regions")[1]
end

return Kit
