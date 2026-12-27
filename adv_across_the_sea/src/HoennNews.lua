-- What there is to tell of Hoenn today, for GABBY and TY's program on the
-- RADIO (src/RadioHoenn.lua): the outbreak, the sales, the tide, the island
-- that comes and goes, what they talk about in DEWFORD TOWN and the player.
local folder = (...):gsub("[^.]+$", "")
local TodayHoenn = require(folder .. "TodayHoenn")

local HoennNews = {}
HoennNews.__index = HoennNews

-- By the engine's name for each one: { where, what }, as "there's <what> <where>".
HoennNews.SALES = {
  POKENEWS_SLATEPORT = { "at the ENERGY GURU's, in SLATEPORT CITY", "a half price sale" },
  POKENEWS_GAME_CORNER = { "at MAUVILLE's GAME CORNER", "a lucky day" },
  POKENEWS_LILYCOVE = { "on the roof of LILYCOVE's store", "a clear-out sale" },
  POKENEWS_BLENDMASTER = { "in LILYCOVE's CONTEST HALL", "a visit of the BLEND MASTER" },
}

local HOURS = 24

function HoennNews.new(engine) return setmetatable({ engine = engine }, HoennNews) end

function HoennNews:session() return self.engine.Runtime.getSession() end

function HoennNews:outbreak()
  local found = self:session().outbreak
  local route = found and found.map and found.map:match("ROUTE_?(%d+)$")
  if not route then return end
  return ("GABBY: Many wild %s are on ROUTE %s today!"):format(self.engine.Pokemon.name(found.species), route),
    "GABBY: We ran there with the camera. They ran faster!"
end

-- One of the sales.  A sale begins when somebody sees it on television.
local function saleOf(tv, entry)
  for kind, words in pairs(HoennNews.SALES) do
    if entry.kind == tv[kind] then
      local where, what, left = words[1], words[2], tonumber(entry.dayCountdown) or 0
      if entry.state == tv.POKENEWS_STATE_ACTIVE then return ("GABBY: Today there's %s %s!"):format(what, where) end
      if left > 0 then
        return ("GABBY: In %d %s there will be %s %s!"):format(left, left == 1 and "day" or "days", what, where)
      end
      return ("GABBY: There's talk of %s %s. Turn on a television!"):format(what, where)
    end
  end
end

function HoennNews:sales()
  local out, news = {}, self:session().pokeNews or {}
  for index = 0, self.engine.Tv.POKE_NEWS_COUNT - 1 do
    out[#out + 1] = news[index] and saleOf(self.engine.Tv, news[index])
  end
  return unpack(out)
end

function HoennNews:tide()
  local tides = self.engine.FieldNatives.SHOAL_TIDE
  local hour = self.engine.Rtc.calcLocalTime(self:session()).hours % HOURS
  return ("GABBY: It's %s tide at SHOAL CAVE until %d:00."):format(tides[hour] == 1 and "high" or "low",
    TodayHoenn.turn(tides, hour)), tides[hour] == 1 and "TY: Bring something to swim with!" or "TY: Bring boots!"
end

function HoennNews:mirage()
  if not self.engine.FieldNatives.isMirageIslandPresent(self:session()) then return end
  return "GABBY: There's an island off ROUTE 130! Yesterday it wasn't there!", "TY: I've got it on tape. I think."
end

function HoennNews:trend()
  return ("GABBY: In DEWFORD TOWN they only talk about %s."):format(self.engine.Trend.phraseString(0, self:session())),
    "TY: So, what is it?"
end

-- `progress`: badges(), isChampion() and player().
function HoennNews.ofPlayer(progress)
  local name, badges = progress.player(), progress.badges()
  if progress.isChampion() then
    return ("GABBY: %s, the CHAMPION of HOENN! We were there first!"):format(name), "TY: Second. My battery ran out."
  end
  if badges == 0 then return end
  return ("GABBY: Remember this name: %s. %d %s already!"):format(name, badges, badges == 1 and "BADGE" or "BADGES"),
    "TY: And always in a hurry!"
end

-- All of it, in sentences.
function HoennNews:all(progress)
  local out = {}
  local function add(...)
    for i = 1, select("#", ...) do out[#out + 1] = (select(i, ...)) end
  end
  add(self:outbreak())
  add(self:mirage())
  add(self:sales())
  add(self:tide())
  add(self:trend())
  add(HoennNews.ofPlayer(progress))
  return out
end

return HoennNews
