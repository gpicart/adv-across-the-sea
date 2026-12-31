# Fresh Start: plan

A row of OPTIONS, OFF by default. With it on, a region across the sea is
played with POKéMON of its own levels: those over the limit of the region
come along, but do not battle there.

Its name was REGION LOCK until 0.10.0 came out, and its key in the save is
still `regionLock`.

Status: written on 2026-12-27 from gpicart's request. What follows are the
decisions taken; each one is a line or two to change.

## The rule

| | |
| --- | --- |
| Row | FRESH START, in CHALLENGE (REGIONS on the classic screen): OFF / ON |
| Limit | the best level of the region's next LEADER, plus 5 |
| Eight BADGES | the best level of its CHAMPION, plus 5 |
| Its League won | no limit there any more |
| Before the first trip by boat | no limit anywhere |
| After it | every region has its limit, the first one too, by its own BADGES |

The levels are read from the game's own teams, so there is no table to keep.

| BADGES | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kanto | 19 | 26 | 29 | 34 | 48 | 48 | 52 | 55 | 68 |
| Hoenn | 20 | 24 | 29 | 34 | 36 | 38 | 47 | 51 | 63 |

Why 5: LEVEL CAP stops at the LEADER's best level, and the lock is meant to be
a little looser. With 3, a team that grew normally in its first region is
half locked when it comes back.

## What a locked one can do

- It does not enter battles: neither wild ones, nor with trainers, nor two
  against two. The battle's team is the others, in their order.
- Everything else is as always: HMs on the map, holding an item, evolving,
  trading, the BOXES, the DAY-CARE.
- Nobody gets locked by growing. While there is a limit, EXP. and RARE CANDIES
  stop at it, as LEVEL CAP does at its own. With both on, the lower one counts.
- An EGG has no level to look at.

## When nobody can battle

- No wild POKéMON appear and no trainer sees the player, so they can always
  walk to a CENTER.
- Somebody who makes the player battle in a scene wins: the player goes back to
  the last place of rest, as after losing, and pays nothing.
- The notice offers the BOXES there and then. The first trip gives a first
  POKéMON of level 5, which goes to them when the team is full.

## The notice

- The captain says the limit, and how many of the team are over it, before he
  sails; the player can stay.
- On arriving, however it was (boat, FLY, turning the row on), the game says it
  again once and offers the BOXES if somebody is locked. It also says when a
  BADGE raises it and when the League ends it, these two with a jingle, the
  one of a SYMBOL in Emerald.
- The team on the POKéPAD has the limit on its title bar; a locked one has a
  padlock with its level, and a padlock over its picture. The BOXES mark them
  too. On the classic screen each one has the padlock.

## Levels of the others

With the row on the region is as its game made it:

- LEVELS (by the BADGES of the other regions) does nothing, and is hidden.
- The first trip does not turn on Advance Scaling.
- If the player has Advance Scaling on, it looks only at who can battle, never
  at the BOXES. As those stop at the limit, so does everybody else: the trainers
  stay five levels under the player's own, the wild ones ten, and a boss
  (LEADERS, rivals, the League...) two over, never past the limit. It used to
  end at the next LEADER's level: a team at the limit was three levels over
  PRYCE, and the others fell five more behind (gpicart, 2026-12-30).
- Advance Difficulty trains a team by the number of BADGES: it gets those of the
  region alone.
  What the team holds goes by all of them (`exports.badges.count()`), as the
  clerk who sells those items does.
- ATLAS goes by who can battle too.

None of it needs a new version of those mods.

## Left alone

The Battle Frontier and its tents, link battles, the Safari Zones, the lessons
and the battle beside STEVEN, where the three are chosen among those who fit.

## Discarded

- Lowering the level of a locked one for the battle: it changes stats and moves
  behind the player's back, and it is not what was asked.
- Leaving them in the BOXES when arriving: it takes the HMs away.
- Showing them in battle, greyed: the engine's team of a battle has no place
  for one who never entered.
- A limit by the BADGES of all the regions: it is LEVEL CAP's, and locks nobody.
- Numbers to choose (+0, +3, +5): one more row for little; the margin is one
  number in `src/LevelLimit.lua`.
