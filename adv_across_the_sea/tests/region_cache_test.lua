-- Which files belong to Kanto, and where they are read from.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionCache, kanto = Kit.module("RegionCache"), Kit.kanto()
local ROOT = "data/generated/gba/"

local function path(rel) return RegionCache.pathIn(kanto, ROOT .. rel) end
t.equal(path("native/kanto.general__pallet/mids.idx"), ROOT .. "native/general__pallet/mids.idx", "a tileset")
t.equal(path("doors/kanto.pallet.rgba"), ROOT .. "doors/pallet.rgba", "a door")
t.equal(path("ow/10016.rgba"), ROOT .. "ow/16.rgba", "a person's picture")
t.equal(path("ow/10000.meta"), ROOT .. "ow/0.meta", "the first picture")
t.equal(path("native/layouts/FR_ROUTE_1.mid"), ROOT .. "native/layouts/FR_ROUTE_1.mid", "a map")
t.equal(path("native/layouts/SEVII_ONE_ISLAND.mid"), ROOT .. "native/layouts/SEVII_ONE_ISLAND.mid", "a Sevii map")
for _, own in ipairs({ "native/general__petalburg/mids.idx", "doors/poke_center.idx", "ow/16.rgba", "ow/238.meta",
  "native/layouts/EM_ROUTE101.mid", "native/manifest.lua", "ow/manifest.lua", "scripts/events.lua" }) do
  t.equal(path(own), nil, own .. " stays Emerald's")
end

local written
local cache = RegionCache.install({
  read = function(_, rel) return "emerald " .. rel end,
  exists = function() return false end,
  write = function(_, rel) written = rel; return true end,
  assetWorkerSpec = function() return "spec" end,
}, kanto, {
  read = function(_, rel) return "firered " .. rel end,
  exists = function() return true end,
})
t.equal(cache:read(ROOT .. "ow/10001.rgba"), "firered " .. ROOT .. "ow/1.rgba", "Kanto's from FireRed")
t.equal(cache:read(ROOT .. "ow/1.rgba"), "emerald " .. ROOT .. "ow/1.rgba", "Hoenn's from Emerald")
t.check(cache:exists(ROOT .. "ow/10001.rgba") and not cache:exists(ROOT .. "ow/1.rgba"), "exists asks the same place")
t.equal(cache:write(ROOT .. "native/kanto.a__b/atlas_u_1.rgba", "x"), false, "nothing is written to FireRed's import")
t.equal(written, nil, "nor to Emerald's")
t.equal(cache:write(ROOT .. "native/a__b/atlas_u_1.rgba", "x"), true, "Emerald's own are written as always")
t.equal(cache:assetWorkerSpec(ROOT .. "native", "pair", "kanto.a__b"), nil, "Kanto's tiles stay off the worker thread")
t.equal(cache:assetWorkerSpec(ROOT .. "ow", "sprite", 10001), nil, "and its people")
t.equal(cache:assetWorkerSpec(ROOT .. "ow", "sprite", 16), "spec", "Hoenn's use it")
t.finish()
