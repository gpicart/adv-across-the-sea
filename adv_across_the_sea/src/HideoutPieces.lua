-- The furniture of Kanto's hideouts and offices, with the floor it stands on,
-- for the rooms of TEAM ROCKET.
local HideoutPieces = {}

local PAIR = "building__silph_co"

-- The desks of FireRed's own hideouts, from the edge of the table to its feet:
-- its two cells, each with a computer, a screen or nothing.
local function desk(left, right)
  return { rows = { { 0x3E3, 0x3E5 }, { left, right }, { 0x2C0, 0x2C2 } }, cut = { 0, 12, 32, 28 }, lift = 8,
    solid = { "..", "##" } }
end

local PIECES = {
  hideoutDesk1 = desk(0x2C3, 0x2BA),
  hideoutDesk2 = desk(0x2BB, 0x2C4),
  hideoutDesk3 = desk(0x2C3, 0x2C4),
  vent = { rows = { { 0x28A }, { 0x292 } } },
  wallPhone = { rows = { { 0x28B }, { 0x293 } } },
  -- Machines whose foot is on the first row of the floor.
  gauges = { rows = { { 0x305 }, { 0x30D } }, solid = { "#", "#" } },
  monitor = { rows = { { 0x306 }, { 0x30E } }, solid = { "#", "#" } },
  tallMachine = { rows = { { 0x2FF }, { 0x307 }, { 0x30F } }, solid = { "#", "#", "#" } },
  robot = { rows = { { 0x2AD, 0x2AF, 0x289 }, { 0x2B5, 0x2B6, 0x2B7 }, { 0x2BD, 0x2BE, 0x2BF } },
    solid = { "###", "###", "###" } },
  crates = { rows = { { 0x099 }, { 0x099 } }, solid = { "#", "#" } },
  orangeShelf = { rows = { { 0x310, 0x311 }, { 0x310, 0x311 }, { 0x318, 0x319 } }, solid = { "##", "##", "##" } },
  lowShelf = { rows = { { 0x310, 0x311 }, { 0x318, 0x319 } }, solid = { "##", "##" } },
  officeDesk = { rows = { { 0x2B0, 0x2B1, 0x2B2 }, { 0x2BB, 0x2B9, 0x2C4 }, { 0x2C3, 0x2B9, 0x2BA },
    { 0x2C0, 0x2C1, 0x2C2 } }, solid = { "...", "###", "###", "..." } },
  steelTable = { rows = { { 0x313, 0x314, 0x315 }, { 0x31E, 0x31F, 0x325 }, { 0x32B, 0x32C, 0x32D } },
    solid = { "###", "###", "..." } },
  longSteelTable = { rows = { { 0x313, 0x314, 0x315, 0x313, 0x314, 0x315 },
    { 0x31E, 0x31F, 0x31D, 0x31B, 0x316, 0x317 },
    { 0x323, 0x324, 0x325, 0x323, 0x324, 0x325 }, { 0x32B, 0x32C, 0x32D, 0x3E8, 0x32C, 0x32D } },
    solid = { "######", "######", "######", "......" } },
  stoolLeft = { rows = { { 0x2E3 } } },
  stoolRight = { rows = { { 0x2E4 } } },
  officePlant = { rows = { { 0x300 }, { 0x308 } }, solid = { ".", "#" } },
  sofa = { rows = { { 0x320, 0x321, 0x322 }, { 0x328, 0x329, 0x32A } }, solid = { "###", "..." } },
}

function HideoutPieces.add(pieces)
  for name, piece in pairs(PIECES) do
    piece.pair, piece.whole = PAIR, true
    pieces[name] = piece
  end
  return pieces
end

return HideoutPieces
