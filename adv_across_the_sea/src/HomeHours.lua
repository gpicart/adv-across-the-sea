-- The hours in the houses of the player's: what is seen through their windows,
-- what the sun or the moon paints on the floor, and how dark a room is.  By
-- the parts of the day of Advance Day; what a part does not say is as by day.
--
--   sky, sea, grass  their tones, from the horizon or the shore away
--   cloud, foam, sand
--   isDark           stars and the moon in place of clouds
--   beam             on the boards, and what is between them
--   tint             how much is left of the red, the green and the blue of a
--                    room, far from its lamp
local HomeHours = {}

HomeHours.DAY = "day"

HomeHours.STAR, HomeHours.MOON = { 222, 231, 255 }, { 255, 247, 206 }
HomeHours.LAMP = { 255, 222, 115 } -- one that is far away

local PARTS = {
  day = { beam = { { 255, 239, 189 } } },
  morning = {
    sky = { { 255, 239, 206 }, { 255, 214, 198 }, { 173, 206, 239 } }, cloud = { 255, 247, 239 },
    beam = { { 255, 239, 206 } },
  },
  evening = {
    sky = { { 255, 222, 132 }, { 255, 165, 107 }, { 198, 107, 140 } }, cloud = { 255, 206, 173 },
    sea = { { 255, 206, 140 }, { 165, 115, 165 }, { 107, 82, 148 } }, foam = { 255, 222, 189 },
    sand = { 239, 189, 148 }, grass = { { 181, 173, 99 }, { 115, 132, 90 } },
    beam = { { 255, 206, 140 } }, tint = { 1, 0.93, 0.86 },
  },
  night = {
    sky = { { 49, 74, 132 }, { 33, 49, 107 }, { 24, 33, 82 } }, isDark = true,
    sea = { { 57, 90, 148 }, { 33, 57, 115 }, { 24, 41, 90 } }, foam = { 132, 156, 206 },
    sand = { 99, 99, 140 }, grass = { { 49, 99, 99 }, { 33, 66, 82 } },
    beam = { { 222, 226, 246 }, { 206, 206, 231 } }, tint = { 0.74, 0.70, 0.84 },
  },
}

function HomeHours.of(part) return PARTS[part] or PARTS[HomeHours.DAY] end

return HomeHours
