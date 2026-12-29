-- With the RUNNING SHOES one runs everywhere: in buildings, whose maps say
-- no, and in long grass, hot springs, on the logs of PACIFIDLOG TOWN and on
-- the bridges of FORTREE CITY, where the ground does.  Under water, where
-- there is no running, it is as it was; the BICYCLE has rules of its own.
local RunAnywhere = {}

function RunAnywhere.install(player)
  function player.runningDisallowed() return false end
end

return RunAnywhere
