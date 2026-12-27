# The RADIO

A page of the POKéPAD, with its tile on the first page. Each region has six stations of its own, and only those
of the region the player is in are heard. gpicart, 2026-12-27.

## Rules

- What the programs tell is read from the game's own tables: the wild ones, the
  day's outbreak, the POKéDEX. Nothing said is made up.
- It is given once, in the first region where the player gets it, and works in
  the three. There is no card for another region.
- Words end when the page is closed. Songs go on while the player walks, through
  doors, on the BICYCLE and over the water; a battle and a scene have their own,
  and after it the station goes on from where it was.
- Kanto's and Hoenn's stations do not need Johto: while that region is closed
  they are heard, and its own are not there. Whether the player has the RADIO
  is kept among Johto's flags all the same, so a save has it when Johto opens.

## Who gives it

| Region | Who | From when |
| --- | --- | --- |
| Johto | The three questions of Goldenrod's RADIO TOWER, or the DIRECTOR | Arriving there, or the TOWER is free |
| Kanto | PROF. OAK | He gives the POKéDEX |
| Hoenn | MR. STONE | He gives the POKéNAV |

Nobody can go on without meeting them (gpicart, 2026-12-27). It is one RADIO
for the three regions: whoever has it is told that there are stations there,
too, and the questions have another prize. A save that is past them gets a call
(`src/CallList.lua`, `radio`). `src/RadioGivers.lua` puts them in the games'
scenes, after the flag of what is given there.

## Stations

| Johto | |
| --- | --- |
| 4.5 | POKéDEX SHOW from 4 to 10, then PROF. OAK's POKéMON TALK |
| 7.5 | POKéMON MUSIC, with BEN: the march doubles the wild ones, the lullaby halves them |
| 8.5 | LUCKY NUMBER SHOW, with REED: a number every Friday |
| 10.5 | BUENA's PASSWORD, from 18 to 24 |
| 14.5 | CHILL MUSIC |
| 17.0 | BATTLE MUSIC |

| Kanto | |
| --- | --- |
| 6.0 | SAFARI REPORT, with the WARDEN: where the wild ones are |
| 9.0 | CHILL MUSIC |
| 12.5 | WHO'S THAT POKéMON?, with BILL: a cry and three names, once a day; each third right answer a prize |
| 14.5 | BATTLE MUSIC |
| 16.5 | PLACES AND PEOPLE, with LILY |
| 18.5 | LET'S ALL SING!, with FERN: march and lullaby, on the other days |

| Hoenn | |
| --- | --- |
| 5.5 | HOENN ON AIR, with GABBY and TY: the outbreak, the sales, the tide, MIRAGE ISLAND, what DEWFORD TOWN talks about and the player |
| 9.0 | PROF. BIRCH's FIELD NOTES: where the wild ones are |
| 11.5 | CHILL MUSIC |
| 14.0 | CONTEST HOUR, with the CONTEST LADY: POKéBLOCKs, BERRIES and moves for a kind of CONTEST at a time |
| 17.0 | HOENN SOUND: the march by day, the lullaby by night |
| 19.5 | BATTLE MUSIC |

The WARDEN is only understood once he has his GOLD TEETH back: until then a
helper repeats what he says. BILL has no show until somebody helps him out of
his machine. What LILY tells is true of the place, and grows with the BADGES. A sale of Hoenn only begins
once it is seen on television, as in Emerald, so GABBY says to turn one on.

CHILL MUSIC and BATTLE MUSIC play songs of the region one after another, each
two times round, and do not change how many wild ones there are. The music goes
on from map to map, on the BICYCLE and over the water, with the page closed and
after CONTINUE. A battle or a scene has its own, and after it the RADIO's song
begins again. It ends with SELECT, on a station of talk, and in another region.

TEAM ROCKET is on every station while the RADIO TOWER is theirs. An odd signal
covers the others round MAHOGANY TOWN until the hideout is empty, and in the
RUINS OF ALPH, where it brings the UNOWN that are still missing.

## Prizes

- LUCKY NUMBER: against the ID of every POKéMON, those of the BOXES too, once a
  week. By how many of the last digits are the same: 1 a RARE CANDY, 2 a PP UP,
  3 or 4 an EXP. SHARE, 5 a MASTER BALL.
- BUENA: one point a day on the BLUE CARD, up to 30, for the right password out
  of three; it is good until the next one is told. 2 points an ULTRA BALL or a
  FULL RESTORE, 3 a NUGGET or a RARE CANDY, 5 one of the vitamins.
- BILL: a prize each third right answer, sent to the player's PC: a RARE CANDY,
  a PP UP, a MOON STONE, a NUGGET and a SUN STONE, in that order and round
  again. With the PC full it waits.

## Steps

1. The page, the questions, what is on at 4.5 and TEAM ROCKET on the air.
2. Songs that go on, march and lullaby, with the stations of Kanto and Hoenn,
   whose songs are the games' own; then those of Johto, once Crystal's songs
   are in, and the two odd signals.
3. LUCKY NUMBER, BUENA, and both on TODAY.
4. What is said in Kanto.
5. What is said in Hoenn.
6. A run through the three regions with it, and the public text (`docs/guide.md`,
   and the lines of `johto-changes.md`).

## Where things are

`src/Radio.lua` is the layer, `src/RadioDial.lua` the dial with its programs
(pure Lua; a station is described there), `src/RadioTalk.lua` cuts what is said
in pages, `src/RadioScreen.lua` and `src/RadioPainter.lua` draw it,
`src/RadioJohto.lua`, `src/RadioKanto.lua` and `src/RadioHoenn.lua` have the
stations, with `src/RadioQuiz.lua` for BILL's, `src/LilysNotes.lua` for LILY's,
`src/HoennNews.lua` for GABBY and TY's and `src/ContestHour.lua`, and `src/WildNews.lua` tells where a
wild POKéMON is. `src/LuckyNumber.lua` and `src/BuenaShow.lua` are the two shows
with prizes, by the days of `src/RadioDays.lua`, and `src/RadioPrizes.lua` what
is said of them in the TOWER.

`src/RadioMusic.lua` is what plays (pure Lua): the station, its songs in a new
order each time round, and when one ends. `src/RadioSongs.lua` has the lists and
`src/RadioStations.lua` makes them programs. `src/RadioWaves.lua` is the only
one that touches the engine: it answers for the song of a map in Emerald's rules
(`audio_policy_rse`), keeps the rides from changing it, and raises or lowers the
rate of the wild ones. `src/RadioDisc.lua` draws the record.
Johto's songs are Crystal's (`docs/dev/johto-music.md`), under who speaks and in the
ruins too; without an import of Crystal, Gold or Silver there is another list,
of the games' own.
`src/RadioBackgrounds.lua` has the song under each program of talk (gpicart,
2026-12-27), which sounds while the RADIO is open. `src/RadioSignals.lua` has the
two odd signals; the one of the ruins is a song, so it goes on in the hall of
the UNOWN, and `src/RuinSecrets.lua` asks whether it sounds.
