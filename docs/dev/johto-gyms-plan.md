# Johto's GYMS in Gen 3's style: plan

The eight GYMS of Johto were drawn with depth: floors that move apart as one
walks, glows, steam and thousands of tones. Beside the rest of the region they
looked like a later console. This draws them again as FireRed and Emerald
would.

Status: written and coded on 2026-12-28, from gpicart's request and with the
pictures of the eight rooms approved first.

## What changes

- Each room is one flat picture with FireRed's outlines, its shades in steps
  and few tones: 60 to 110 on a screen, against the 200 to 3,500 of before.
- Each GYM keeps its idea: the high walks of VIOLET, the treetop of AZALEA,
  the flower maze of GOLDENROD, the floor that is not seen of ECRUTEAK, the
  dojo by the waterfall of CIANWOOD, the works of OLIVINE, the frozen lake of
  MAHOGANY and the crater of BLACKTHORN.
- Who falls in VIOLET or ECRUTEAK turns around, smaller and darker, and is
  back at the entrance as before.

## What stays

- The cells, the puzzles, the trainers, the battles and the doors.
- KURT's workshop, whose window and fire are still drawn behind and over the
  map (`src/KurtsGlow.lua`, `src/DeepMaps.lua`).

## How it is made

| File | What it has |
| --- | --- |
| `src/GymRoom.lua` | The canvas: cells by their letter, stamps, shades, ovals |
| `src/<Room>Floor.lua`, `src/SkyGym.lua` | The letters of a room, and its floor |
| `src/<Room>Wall.lua` and the like | Its wall, and what is around it |
| `src/FlatFall.lua` | The falls of VIOLET and ECRUTEAK |
| `src/GhostSteps.lua` | The way of ECRUTEAK that is not seen: its sparks, and the tile that lights up under who walks it |
| `src/GymGears.lua`, `src/FoundryWorks.lua` | The gears of OLIVINE, and how they turn |

The drawings of what was deep down there are gone (`SkyShaft.lua`,
`GhostDeep.lua` and the others that `DeepMaps.lua` drew).

## How it is checked

- `scripts/test.sh`. `ice_floor_test.lua` also reads that the ice of the
  drawing slides where the letters say so.
- The part `gym` of the drivers `violet`, `azalea`, `goldenrod`, `ecruteak`,
  `olivine`, `mahogany` and `blackthorn`, and the part `dojo` of `olivine`.
