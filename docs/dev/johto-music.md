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
| The octave of each one, with the tune over the rest | `src/GscOctaves.lua` |
| Who sings under the tune of a jingle, in its chord | `src/GscChorus.lua` |
| Which strokes of the drums have a voice left | `src/GscRoom.lua` |
| The horn an octave under a trumpet | `src/GscBody.lua` |
| How a held note trembles and dies away | `src/SongBreath.lua` |
| Its bytes, and the engine playing them | `src/SongBytes.lua`, `src/SongDeck.lua` |
| Which song is whose: places, battles, whoever sees you, jingles | `src/JohtoMusic.lua` |
| The game asking for them | `src/GscMusic.lua`, `src/SongJingles.lua` |
| The song that goes on, softer, under the jingle of an item | `src/SongUnder.lua` |

A song is arranged the first time it is asked for, which takes less than 20 ms. A jingle is recorded a piece a frame as the engine records its own; until it is ready, the game's is heard.

## To change how one sounds

Edit its row in `GscSongs.TOWNS` and the other lists of `src/GscSongs.lua`; the head of `src/GscArranger.lua` says what each field does. `LEVELS` there brings every song to the loudness of Emerald's own of its kind, and has to be measured again when an instrument changes.

What limits it: the engine has five voices with recorded instruments and four of the old chip at once, and a sixth takes the place of another. That is why what is held is one note, why the hats are the chip's noise and why a struck chord shares its notes with a square.

What makes an instrument sound poor: a recording played far slower or faster than the game plays it. Slower than about 8 kHz a harp, a marimba, a guitar or a plucked string is dull and noisy. So `home`, `low` and `high` in `src/GscBand.lua` are the keys Emerald's and FireRed's own songs give to each recording, and a melody is moved to them by whole phrases. The oboe, the koto, the church organ, the pan pipe and the whistle are not in the band: their recordings are rough and the game hardly uses them. What runs fast, such as the start of a battle, is for the strings, and a tune of short notes for the flute: the trumpet stumbles over both. A flute has a square with it, as in the game: `also` with its name. Every instrument has a height that nine tenths of what the game's songs give it do not pass (82 for a flute, 84 for strings, 81 for a trumpet, 78 for a horn and 76 for an accordion). Over it a flute, strings or an accordion are shrill, so they are played softer there (`sweet`), and a tune that stays there is for another one. A trumpet and a horn are not: the game plays them as hard at 87 as at 72, and when they were softened every phrase lost its top.

A song grows with `from`, the turn where a part joins, and with one rhythm for each turn. The bass, what runs and the second voice go to the chip when the kettledrums and the snare need the room.

The drums come last, and only where there is a voice left: Emerald's own songs never ask for a sixth, so nothing in them is lost. Of the strokes of one moment the kick, the snare and the cymbal stay first; the tambourine is the first to go.

How each note is played matters as much as who plays it. In Emerald's and FireRed's songs a trumpet, strings, a horn and a flute play all their notes equally hard, each one lasts until the next begins, and only before the same key again it stops at about half. A held note keeps its volume to the end, with a light tremble from the middle on; about one in five dies away, the longest and those that a silence follows. `Work:lengths` and `isSteady` in `src/GscArranger.lua` and `src/SongBreath.lua` do the same. When ours had accents, faded every note and cut the quick ones, the trumpets sounded thin however good the recording was.

A trumpet alone, high up, is thin in the game too, so its songs always put somebody close under it. Here it is a horn an octave below (`under` in `src/GscBand.lua`), over key 48 and only where one of the five voices is left. What only holds a chord goes silent to leave it one. Where it would take the last voice from a stroke of the drums it stops, or is left out, so no stroke is ever lost to it (`GscRoom.yield`). In INDIGO PLATEAU and on Routes 38 and 39 a kettledrum stands for the stroke that falls with it (`covers`), since otherwise the horn would come and go.

The melody is the higher of the two squares unless it is much quieter, which is how Crystal writes an ornament over the tune. It also stays over who goes along with it wherever Crystal wrote it so: the home of a harp is higher than a horn's, and with each at home the tune would be covered. A phrase changes octave only after a rest of a beat, and as a whole. When the guess of who has the tune is wrong, `roles` in the row says who sings.

Who has each role is decided every four bars. The songs of a trainer who sees you are so short that the opening and the tune fall in the same four, so some of them have `window = 1`: without it the tune of a KIMONO GIRL was on a piano in the background, and an OFFICER's trumpet held a low note. In some the channel of the bass also strikes the chords between its notes, and as one instrument it leapt two octaves back and forth: with `split`, what is over that key is for a third player.

Between those four bars it is looked, every half a bar, whether the one who has the bass is an octave over another: then they have changed places there, and it is decided again for that half. That is how the tune of NEW BARK TOWN ends, on the channel that has the bass a bar later, and before this a bass played its last notes.

The channels of a song go round at different moments, and `GscVoices.straight` writes them all out to one end. One that joins late has a silence before it that is not in its round, and its beginning cannot be moved there.

All the songs of Crystal have their row. Kanto's are not placed anywhere, because Emerald and FireRed have the console's own versions of them, and neither are the title's and others that nothing in Johto asks for yet. The RADIO plays Johto's too: `src/RadioSongs.lua` has its lists, and `src/RadioBackgrounds.lua` the ones under who speaks.

Crystal never says which chord it is playing, so `src/GscHarmony.lua` guesses it for whoever is added: held strings, kettledrums, what runs. It only uses notes that the song itself plays within two bars. Before, a plain chord could bring one of another scale: the strings of the SPROUT TOWER held a G natural in a song that has none, and it sounded out of tune.

`mix` is how loud each one is and where, as measured in the game's own songs. A battle has: every recording at the same volume and near the middle, two voices that change instrument every four bars, a bass, kettledrums and a snare. The chip only sings along in some turns. An earlier version had a square, a wave, held strings, a kick and hats all the time, and the instruments could not be told apart.

Everything else is a `place`: the tune and the bass are as loud as each other, who goes along is lower and to one side, and there are about three recordings and one voice of the chip at a time, no more. What is added takes turns of four bars (`on`): the held strings in one, a few notes of a square to one side in the next. A square goes along only with the flute. Before, the strings, two squares and a second voice sounded all the time under a tune that was much louder than the bass, and everything was mud. When a tune changes who sings, look again at whether it is still over the second voice. The song of Routes 38 and 39 (`Route37`) is a march and says its own `also`: a square goes along with its trumpets, horn and strings, for its short repeated notes to be heard.

A `jingle` has its own mix. The game's are a chord of one instrument that strikes together (three harps for an item, two flutes for a TM, two trumpets for a badge), a square and a bass, with nothing held under them. A trumpet alone over a horn and held strings sounds poor in so short a time. `chorus` adds the voice that Crystal had no channel for, out of the notes that are already there: one that nobody else strikes, or the one that their triad lacks. Nothing strikes after the last chord: the key that Crystal's wave says again at the end is held, and what is added stops there. A new level (which is also heard when a POKéMON learns a move) and a key item have no bass, as in Crystal. The one of a catch has the trumpets of a badge and drums that strike with the tune (`beaten`), since the game's has brass and drums: with a harp and a piano it was half as loud and dull. The jingle of a catch is a sound effect for the engine, so `SongJingles` answers for it apart.

The victories have a tuba. The one over something wild keeps the flute, with trumpets that mark the beat and a celesta for the bells of its opening. Those of a trainer and a leader open with trumpets. A leader's gives the tune to a trumpet every other turn: with strings, a flute and a horn it was dull next to the game's. A trainer's has a flute and a celesta over an arpeggio. Their mix is `feast`, with the tune over the rest. The jingle of a phone number is a trumpet, a horn and a snare that strikes with the tune, with no voice of ours: a chord under each note jumped about and covered it.

A trainer's victory and the POKéMON MARCH count each beat in three. Their rows have `thirds`, so that a pattern is a bar in thirds of a beat and not in sixteenths, and their rhythms are `jig` and `tread`: one in sixteenths trips over the tune.

## Checks

`tests/gsc_music_test.lua` has a song of its own in Crystal's language and passes it through every row. The driver `tests/drivers/johto_music.lua` plays the game, with an import of Crystal (`CRYSTAL_ROM`, `REGION_GAMES="firered crystal"`) and without one (`NONE=1`), and `tests/drivers/johtoair.lua` the RADIO, in the same two ways.
