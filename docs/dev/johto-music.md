# Johto's music

Johto sounds with the songs of Crystal, arranged for this console: Emerald's instruments, a bass, chords and drums that a Game Boy had no room for. Nothing of a song is in this repository, neither its sound nor its notes. They are read from the Crystal, Gold or Silver that the player has imported, and played with the instruments of the player's own Emerald or FireRed. Whoever has none of the three hears in Johto what was heard before.

## From one console to the other

| Step | File |
| --- | --- |
| The songs in the player's import | `src/GscAudio.lua` |
| A song's four channels as notes, with the place it goes back to | `src/GscScore.lua` |
| All of them going round at the same time, and who sings, who goes along and who has the bass in each part | `src/GscVoices.lua` |
| The chords the notes make | `src/GscHarmony.lua` |
| The drums that were heard, and the rhythm we put under them | `src/GscDrums.lua` |
| The instruments, with where each one is at home and how loud it is | `src/GscBand.lua` |
| The arrangement: a row of `src/GscSongs.lua` and the notes become a song for this console | `src/GscArranger.lua` |
| Its bytes, and the engine playing them | `src/SongBytes.lua`, `src/SongDeck.lua` |
| Which song is whose: places, battles, whoever sees you, jingles | `src/JohtoMusic.lua` |
| The game asking for them | `src/GscMusic.lua`, `src/SongJingles.lua` |

A song is arranged the first time it is asked for, which takes less than 20 ms. A jingle is recorded a piece a frame as the engine records its own; until it is ready, the game's is heard.

## To change how one sounds

Edit its row in `GscSongs.TOWNS` and the other lists of `src/GscSongs.lua`; the head of `src/GscArranger.lua` says what each field does. `LEVELS` there brings every song to the loudness of Emerald's own of its kind, and has to be measured again when an instrument changes.

What limits it: the engine has five voices with recorded instruments and four of the old chip at once, and a sixth takes the place of another. That is why what is held is one note, why the hats are the chip's noise and why a struck chord shares its notes with a square.

What makes an instrument sound poor: a recording played far slower or faster than the game plays it. Slower than about 8 kHz a harp, a marimba, a guitar or a plucked string is dull and noisy. So `home`, `low` and `high` in `src/GscBand.lua` are the keys Emerald's and FireRed's own songs give to each recording, and a melody is moved to them by whole phrases. The oboe, the koto, the church organ, the pan pipe and the whistle are not in the band: their recordings are rough and the game hardly uses them. What runs fast, such as the start of a battle, is for the strings, and a tune of short notes for the flute: the trumpet stumbles over both. A flute is doubled by a square, as the game does.

A song grows with `from`, the turn where a part joins, and with one rhythm for each turn. The bass, what runs and the second voice go to the chip when the kettledrums and the snare need the room.

The drums are the last to ask for a voice, except in battles and in the fastest songs: with too much at once a hit is lost, which is less noticeable than a chord that stops halfway.

All the songs of Crystal have their row. Kanto's are not placed anywhere, because Emerald and FireRed have the console's own versions of them, and neither are the radio's, the title's and others that nothing in Johto asks for yet.

## Checks

`tests/gsc_music_test.lua` has a song of its own in Crystal's language and passes it through every row. The driver `tests/drivers/johto_music.lua` plays the game, with an import of Crystal (`CRYSTAL_ROM`, `REGION_GAMES="firered crystal"`) and without one (`NONE=1`).
