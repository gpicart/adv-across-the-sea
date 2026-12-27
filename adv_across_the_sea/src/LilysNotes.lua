-- What LILY tells of Kanto on the RADIO: its places and its people, as the
-- player will find them there.  Each one is on the air from a number of
-- BADGES, and some only until another.
local LilysNotes = {}

local CHAMPION = 9 -- the League is won

LilysNotes.LIST = {
  { from = 0, "LILY: DAISY, of PALLET TOWN, grooms POKéMON.", "They come out of her house so happy!" },
  { from = 0, to = 6, "LILY: The GYM of VIRIDIAN CITY is shut.", "Nobody remembers its LEADER's face. How odd!" },
  { from = 0, "LILY: The old man of VIRIDIAN CITY had his coffee.", "Now he'll teach you to catch a WEEDLE!" },
  { from = 0, "LILY: PEWTER CITY's MUSEUM has two big fossils.",
    "One is KABUTOPS, and the other is AERODACTYL. What teeth!" },
  { from = 0, "LILY: BROCK, of PEWTER CITY, likes them hard as a rock.", "His ONIX hardly fits in the GYM!" },
  { from = 1, "LILY: MISTY, of CERULEAN CITY, never leaves the pool.", "I'd be all wrinkled by now!" },
  { from = 1, "LILY: A BICYCLE costs a million in CERULEAN CITY!", "I walked home, thank you." },
  { from = 1, "LILY: There's a bridge on ROUTE 24 with a prize at the end.", "And with five trainers before it!" },
  { from = 2, to = 2, "LILY: The S.S. ANNE is in VERMILION CITY.",
    "Its CAPTAIN gets seasick. Yes, the CAPTAIN!" },
  { from = 2, "LILY: LT. SURGE, of VERMILION CITY, trusts nobody.",
    "He hides the switches of his door in the trash cans!" },
  { from = 2, "LILY: VERMILION's FAN CLUB has a CHAIRMAN.", "Ask him for his RAPIDASH, and forget your dinner!" },
  { from = 3, "LILY: It's pitch black in the ROCK TUNNEL.", "I came out with a bump on my head. Take FLASH!" },
  { from = 3, "LILY: MR. FUJI, of LAVENDER TOWN, is so kind!", "He looks after the POKéMON that nobody wants." },
  { from = 3, "LILY: ERIKA, of CELADON CITY, dozes off in her GYM.", "Among so many flowers, so would I!" },
  { from = 3, "LILY: Go up to the roof of CELADON's store.", "The girl up there is always thirsty!" },
  { from = 4, "LILY: KOGA, of FUCHSIA CITY, has walls you can't see.", "I found three. With my nose!" },
  { from = 4, "LILY: CYCLING ROAD goes down all the way to FUCHSIA CITY.", "Coming back is another story!" },
  { from = 5, "LILY: SABRINA, of SAFFRON CITY, knew that I'd call.", "She picked up before it rang!" },
  { from = 5, "LILY: COPYCAT, of SAFFRON CITY, does whatever you do.", "We said goodbye to each other for an hour." },
  { from = 5, "LILY: SILPH CO. has eleven floors, and doors with cards.", "I got lost on the fifth one." },
  { from = 6, "LILY: BLAINE, of CINNABAR ISLAND, loves a quiz.", "Each right answer opens a door of his GYM!" },
  { from = 6, "LILY: They wake fossils up in CINNABAR's LAB.", "Imagine sleeping for so long!" },
  { from = 7, to = 7, "LILY: The GYM of VIRIDIAN CITY is open again!", "Its LEADER is back. Who can it be?" },
  { from = 8, "LILY: LORELEI, of the ELITE FOUR, is from FOUR ISLAND.", "Her house there is full of dolls!" },
  { from = 8, "LILY: AGATHA, of the ELITE FOUR, knows PROF. OAK.", "They were rivals when they were young!" },
  { from = CHAMPION, "LILY: Today, somebody special: {PLAYER}!",
    "The CHAMPION of KANTO! And I knew it all along." },
}

function LilysNotes.count() return #LilysNotes.LIST end

-- Those on the air for who has so many BADGES of Kanto.
function LilysNotes.known(badges, isChampion)
  local now, out = isChampion and CHAMPION or badges, {}
  for _, note in ipairs(LilysNotes.LIST) do
    if now >= note.from and now <= (note.to or CHAMPION) then out[#out + 1] = note end
  end
  return out
end

return LilysNotes
