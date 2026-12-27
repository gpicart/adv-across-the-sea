-- Johto's part of src/LegendSpots.lua.  `gone` is a flag of its story, and a
-- cell is one of the squares of src/JohtoPlaces.lua.
local TOWER = { at = { 9, 3 }, place = "BURNED TOWER" }

return {
  { region = "johto", species = "SPECIES_LUGIA", at = { 4, 8 }, place = "WHIRL ISLANDS", gone = "LUGIA_MET" },
  { region = "johto", species = "SPECIES_HO_OH", at = { 10, 3 }, place = "TIN TOWER, THE ROOF", gone = "HO_OH_MET" },
  { region = "johto", species = "SPECIES_SUICUNE", at = { 10, 3 }, place = "TIN TOWER", gone = "SUICUNE_OFF_TIN" },
  { region = "johto", species = "SPECIES_RAIKOU", roams = true, ask = TOWER },
  { region = "johto", species = "SPECIES_ENTEI", roams = true, ask = TOWER },
}
