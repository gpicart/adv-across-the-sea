# What the anime brings: the plan

The anime goes through every region, so what comes from it helps to tell one
story across the three. JESSIE, JAMES and MEOWTH cross the player ten times, the
GS BALL ties Kanto to Johto, and three small things are found in each region.
gpicart, 2026-12-28.

## JESSIE, JAMES and MEOWTH

Each scene has a scheme of its own. How they greet the player depends on how
many times they have met, so any region can come first: they introduce
themselves, from the second time they know the player, and from the fifth they
treat them as family. The battle is against both at once, also with a single
POKéMON left. Who loses finds them waiting there.

| Region | Place | What they want | In place of |
| --- | --- | --- | --- |
| Kanto | MT. MOON, the last floor | The fossils | A GRUNT |
| Kanto | ROCKET HIDEOUT, GIOVANNI's door | To please the BOSS | The two guards |
| Kanto | POKéMON TOWER, the top | Nobody reaching MR. FUJI | The first two GRUNTS |
| Kanto | SILPH CO. 11F | To guard GIOVANNI's meeting | The GRUNT at the entrance |
| Hoenn | ROUTE 116, near the tunnel | PEEKO, but TEAM AQUA was faster | Nobody |
| Hoenn | MT. CHIMNEY, after MAXIE | The METEORITE left there | Nobody |
| Hoenn | ROUTE 121, near the SAFARI ZONE | To get in without paying | Nobody |
| Johto | ROUTE 32 | To sell a SLOWPOKETAIL for ¥1,000,000 | The salesman, JAMES in disguise |
| Johto | LAKE OF RAGE, once LANCE leaves: the balloon brings them | Another red GYARADOS | Nobody |
| Johto | GOLDENROD CITY, while the RADIO TOWER is taken | To go on air as the stars they think they are: the others won't let them in | Nobody |

The four of Kanto are those of Pokémon Yellow. The level is each place's, and
EKANS and KOFFING have evolved by POKéMON TOWER, as there.

| Region | JESSIE | JAMES |
| --- | --- | --- |
| Kanto | EKANS, MEOWTH; LICKITUNG in SILPH CO. | KOFFING; WEEPINBELL from the HIDEOUT on |
| Hoenn | SEVIPER, MEOWTH; DUSTOX from MT. CHIMNEY on | CACNEA; CHIMECHO on ROUTE 121 |
| Johto | EKANS, MEOWTH; ARBOK and WOBBUFFET from the LAKE on | KOFFING; WEEZING and WEEPINBELL from the LAKE on, then VICTREEBEL |

They leave through the roof (`src/BlastOff.lua`) or, outside, in a balloon that
does not get far (`src/Balloon.lua`). Those who are not waiting in sight come in
as `src/RocketEntrances.lua` says: JAMES out of a disguise, or the three out of the
balloon. Where they are and what they say is in
`src/RocketTrio.lua`, and `src/RocketScenes.lua` plays it. Their motto is our own, with none of the anime's words.

## The end

The only time they fight beside the player, against BUTCH and CASSIDY, who are
seen nowhere else. (ARCHER has already disbanded TEAM ROCKET in GOLDENROD CITY.)

1. The player has won the three LEAGUES and has ATLAS's SEA MAP.
2. On reaching a port, JESSIE, JAMES and MEOWTH steal it from the balloon.
3. BUTCH and CASSIDY burst the balloon and take it from them.
4. Nobody else robs the player: JESSIE fights beside them against the two.
5. They give the map back, regret it at once, and fly away all the same.

The map always comes back, also after losing or turning the game off. Then their
number is in the PHONE: they call by mistake, asking for GIOVANNI, and have a
rematch a week.

## The GS BALL

1. After any LEAGUE, PROF. OAK calls and gives it in his LAB. Nobody can open it.
2. KURT studies it for a day in AZALEA TOWN, once the SLOWPOKE are safe.
3. The next day the BALL shakes and the forest is restless.
4. In ILEX FOREST's shrine it brings CELEBI, level 30 or more by the badges.

If it faints or the player runs, it is back the next day. Advance Wild has a
CELEBI in PETALBURG WOODS and in VIRIDIAN FOREST after the LEAGUE; with Johto open
those would not appear.

## Small things

- **The MAGIKARP salesman.** Besides ROUTE 4's, one in a POKéMON CENTER of Hoenn
  and one in OLIVINE CITY's (`src/FishSeller.lua`). To who bought one before, he swears
  that they have never met.
- **The shadow of HO-OH** (`src/BirdShadow.lua`). Once, leaving the first town
  with a POKéMON, with its cry and not a word; in a save that is past it, on
  reaching another region. In the TIN TOWER somebody says that the player had
  seen it already.
- **The nurses are cousins** (`src/NurseCousins.lua`). The first time one heals the
  player in a region after another's did, she speaks of her.

## The PRs

| PR | What | Branch |
| --- | --- | --- |
| 1 | JESSIE, JAMES, MEOWTH and MT. MOON; story battles against two in Kanto and Hoenn (done) | `main` |
| 2 | The other three of Kanto (done) | `main` |
| 3 | The balloon and the three of Hoenn (done) | `main` |
| 4 | The small things in Kanto and Hoenn (done) | `main` |
| 5 | The three of Johto, and its small things (done) | `johto` |
| 6 | The GS BALL and CELEBI (done) | `johto` |
| 7 | The end, the PHONE and the rematch (done) | `johto` |
| 8 | Their teams on HARD and ULTRA (done) | `main` of adv-challenge |

Each is played winning, losing and with one POKéMON, with FireRed and with
LeafGreen. In a save that is past a scene of the story, that scene is not played.
