-- Hoenn's page of the PHONE: those of Emerald's Match Call, with its own
-- texts, as contacts of src/PhoneContacts.lua.
local PhoneHoenn = {}
PhoneHoenn.__index = PhoneHoenn

local MATCH_CALL = "FLAG_ADDED_MATCH_CALL_TO_POKENAV"
local ROAMING = "Somewhere in HOENN"
local MOTHER = 6
-- Where those with no picture of battle are, by their number in Match Call.
local HOMES = {
  [0] = { home = "EM_RUSTBORO_CITY_DEVON_CORP_3F", person = 1, facing = "left" },
  [8] = { home = "EM_BATTLE_FRONTIER_SCOTTS_HOUSE", person = 1, facing = "down" },
}
local MOTHERS = {
  boy = { home = "EM_LITTLEROOT_TOWN_BRENDANS_HOUSE_1F", person = 1, facing = "right" },
  girl = { home = "EM_LITTLEROOT_TOWN_MAYS_HOUSE_1F", person = 1, facing = "left" },
}

-- `own()`: the contacts of this mod's, who come before the trainers.
function PhoneHoenn.new(engine, own)
  return setmetatable({ engine = engine, own = own }, PhoneHoenn)
end

function PhoneHoenn:picture(entry, session)
  local calls = self.engine.MatchCall
  local front = calls.entryTrainerPic(session, entry)
  if front >= 0 then return { front = front } end
  if calls.header(entry.headerId).type == "birch" then return { file = "birch" } end
  if entry.headerId == MOTHER then
    return tonumber(session.gender or session.playerGender) == 1 and MOTHERS.girl or MOTHERS.boy
  end
  return HOMES[entry.headerId]
end

function PhoneHoenn:message(entry, session)
  local calls = self.engine.MatchCall
  if calls.shouldDoNearbyMessage(session, entry) then
    return { key = "gText_TrainerCloseBy", ctx = calls.textCtx(session) }
  end
  return (calls.entryMessage(session, entry))
end

function PhoneHoenn:contact(entry, session)
  local calls = self.engine.MatchCall
  local _, name = calls.entryNameAndDesc(entry)
  local known = entry.mapSec and entry.mapSec ~= calls.mapsecNone()
  local place = known and calls.mapName(entry.mapSec) or ROAMING
  local ready = calls.showRematchIcon(session, entry)
  return {
    id = ("hoenn.%s%d"):format(entry.isSpecialTrainer and "" or "trainer", entry.headerId),
    name = name, note = ready and "Battle! " .. place or place, mark = ready and "ready" or nil,
    picture = self:picture(entry, session),
    call = function() return self:message(entry, session) end,
  }
end

-- Nobody until MR. STONE's people add Match Call to the POKéNAV.
function PhoneHoenn.isOn(engine)
  return engine.Rematch.flag(engine.Runtime.getSession(), MATCH_CALL) == true
end

function PhoneHoenn:list()
  local engine, out = self.engine, {}
  if not PhoneHoenn.isOn(engine) then return out end
  local session = engine.Runtime.getSession()
  local trainers = {}
  for _, entry in ipairs(engine.MatchCall.buildList(session)) do
    local rows = entry.isSpecialTrainer and out or trainers
    rows[#rows + 1] = self:contact(entry, session)
  end
  for _, rows in ipairs({ self.own(), trainers }) do
    for _, contact in ipairs(rows) do out[#out + 1] = contact end
  end
  return out
end

return PhoneHoenn
