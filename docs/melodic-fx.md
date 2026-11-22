# Melodic effects

Eight modules in `modules/` made for notes: basslines, chords, leads and pads. Like the
[drum effects](drum-fx.md), each is an effect on one event. Any event that carries one of these
words gets the effect, on a sample or on a synth, and events without it are left alone. Each note
gets its own effect, so every step of a pattern can have a different one.

```haskell
d1 $ note "a2*8" # s "sdgsub" # pF "sdgfilter" 5 # pF "sdgfilterq" 0.7              -- a squelchy bass
d2 $ note "c'maj7 ~ e'min7 ~" # s "sdgpad" # legato 1 # pF "sdglpg" 1                  -- chords become a marimba
d3 $ note "e5 ~ ~ g5 a5 ~ ~ ~" # s "sdgsupersaw" # legato 1 # pF "sdgvibrato" 0.4    -- long notes sing
d4 $ note "c4 ~ eb4 g4" # s "sdglead" # legato 1 # pF "sdgscoop" (-3)                  -- brass scoops
```

| module | what it does | where the idea comes from |
|--------|---------------|---------------------------|
| `sdgfilter` | a filter that opens and closes on every note, follows the note's pitch, and has a 303 accent; or opens with the sound's own loudness (an auto-wah) | Elektron's filter envelope per trig, the TB-303's env mod and accent, the Minimoog's contour and keyboard tracking, the Mu-Tron III |
| `sdglpg` | a low-pass gate: any held sound becomes a pluck that darkens as it fades, or settles on a sustain | Buchla's 292, Mutable Instruments Plaits |
| `sdgunison` | six copies of the note a few cents apart (a supersaw from any sound), or a moving string ensemble | Roland JP-8000's supersaw, the Solina's ensemble |
| `sdgvibrato` | vibrato that comes in late, so only long notes sing | the Juno-106's LFO delay, singers and string players |
| `sdgscoop` | the note bends into its pitch, and can fall off or rise at its end; a pattern of scoops is a slide | brass phrasing |
| `sdgoctave` | an octave (or two) under the note and one over: a sine locked to the note, or a divider that follows the sound | the Boss OC-2 |
| `sdgsympa` | strings tuned to each note, or a chord on it, ring with the sound, or are plucked by its hits | the sitar and the tanpura, Mutable Instruments Rings, Ableton Corpus |
| `sdgmouth` | a vowel that moves inside the note: a talking bass, a wah per note | the talkbox, formant filters |

[40-melodic-fx.tidal](../examples/tidal/lessons/40-melodic-fx.tidal) plays every one, and
[library.md](library.md) lists every parameter with its range and default. In
[BootTidal.hs](../examples/tidal/BootTidal.hs) the words are declared, so `sdgfilter 5` works
without `pF`.

Stock SuperDirt has none of these per note: `lpf` is one cutoff for the whole event, `accelerate`
is the only pitch movement, `tremolo` moves the level and not the pitch, and `vowel` holds one
vowel. Tidal's own way to a filter envelope is a control bus moved by a second pattern; these do it
inside the event.

## MPE for Tidal

A chord in Tidal is several events, one per note, and each event gets its own copy of every module.
So each note of a chord can bend, sweep and wobble by itself, which an effect on a track cannot do:
a synthesizer needs MPE for that.

```haskell
d1 $ stack [note "c5" # pF "sdgscoop" (-3),
            note "e5" # pF "sdgvibrato" 0.5,
            note "g5" # pF "sdgscoop" (-7),
            note "b5" # pF "sdgvibrato" 0.2]
   # s "sdgsupersaw" # legato 1 # pF "sdgvibratodelay" 0
```

It has to be a `stack`. `note "[c5,e5,g5,b5]" # pF "sdgscoop" "[-3,0,-7,0]"` gives every note all
four values: `#` joins each note with every value that overlaps it, so one cycle holds 16 events
instead of 4 (counted in Tidal 1.9.5 with `queryArc`). Measured on a chord of four sines: each note
bends and wobbles by its own values and by no other, and their vibratos start at different phases.

## The pitch of a note

`sdgfilter` follows the note's pitch, `sdgoctave` plays under it and `sdgsympa` tunes its strings
to it, so they need to know it.

- **A synth knows.** Its `freq` is exact, from `note` and `octave`. A synth without a `freq`
  control, and the drum voices (their `freq` is a ratio on `sdgfreq`), are not notes: the filter
  still follows `note`, `sdgoctave` uses the divider, and the strings follow `note` from C5, not
  the drum.
- **A sample does not.** SuperDirt plays every file as if it were a middle C (c5, 261.6 Hz):
  `note 12` plays it twice as fast, but nothing says what note the file was. Give it with
  **`sdgroot`**, in Tidal's note numbers: 0 is c5, -12 is c4, -36 is c2 (32.7 Hz). Tidal's octaves
  are one above scientific pitch: Tidal's a1 is 27.5 Hz. `speed` counts as pitch too, under
  `loopAt` and `timescale` as well: SuperDirt works out the rate it reads the file at (for
  `loopAt`, speed x cps x the file's length) before any module runs, and that rate is the pitch.
- **One root per file, not per bank.** Dirt-Samples' `moog` bank is C2, C3, C4, G1, G2, G3, G4 (n
  0 to 6, named in Tidal's numbers; C2 read 32.5 Hz from the file), so it takes
  `n "0 1 2 3" # pF "sdgroot" "-36 -24 -12 -41"`.
- **A sample taken by a player** depends on the player. The grain players (`sdgwarp`,
  `sdgcloud`, `sdgsmear`, `playGrain`) have their pitch in `sdgpitch`, and `sdgscan` in `sdgscan`
  (in Hz); `note`, `speed` and `accelerate` are time there and are left out. The others
  (`sdgcrush`, `sdgfold`, `sdglayer` ...) read the file at `speed` x `note` as SuperDirt does,
  so those count. The modules tell them apart by the controls of the player's SynthDef.
- `accelerate` moves the pitch over the event, and the filter and the octave move with it.

Without any of that, a sample counts as a c5. Most samples are not.

## How each one works

All of them read the event's own bus (the sound and any module before them) at the orbit's channel
count, two in stock SuperDirt, and replace it. Where one needs to hear a new note or a hit inside
the event, it uses two envelope followers: a hit is the fast one jumping past twice the slow one.

**`sdgfilter`.** An envelope runs in octaves, so a sweep is heard as a sweep: the cutoff starts at
`sdgfiltercut`, rises `sdgfilter` octaves in `sdgfilteratk`, falls to `sdgfiltersus` (a part of the
way) in `sdgfilterdec`, and closes in the last `sdgfilterrel` of the note. A note too short for
attack and release shrinks both together. On top of that it moves `sdgfilterkey` octaves for every
octave of the note above c5, and down for every one below: at 1 a bassline keeps one brightness
from its lowest note to its highest (measured: 11.9 semitones of cutoff per octave of note). Four
filters: 0 a 24 dB ladder (`MoogFF`), 1 a 12 dB low pass, 2 a band pass, 3 a high pass. The ladder
keeps its level as resonance rises (its passband is made up by 1 + k) and is taken down by up to
8 dB at full resonance, because its peak at the cutoff reached +22.6 dB. `sdgfilterdrive` blends in
a `tanh` before the filter: at 0 the note goes in untouched. An accent (`sdgfilteraccent`) makes the
sweep half again as deep, the decay shorter and the sound a little louder and driven; on the 303 an
accent charges a capacitor that has not emptied by the next one, so accents close together climb.
Here an accent less than 0.35 s after the last one on its orbit adds half of that one's charge, up
to 1.5; notes of a chord (the same time) share one. With `sdgfilterfollow` 1 the sound's own level
opens the filter instead of the envelope, from closed at -40 dBFS to fully open at -10, so a loop
or a sung phrase opens it on each of its hits. The high pass at full resonance rings on a sudden
low step: a step of 0.35 rang to 1.84, near the ceiling of 2, so a sound with a hard low onset can
reach the soft clip there.

**`sdglpg`.** A vactrol is a lamp lighting a photoresistor: lit in 3 ms, it fades fast at first and
then slowly. One curve drives both the level and the cutoff of a low pass: Plaits' law, 13.9 kHz
lit, 450 Hz at 0.35, 40 Hz dark, so the sound goes darker as it goes quieter, as a struck bar
does. The gate runs for twice `sdglpgdecay`, since a gate of that length is heard to -40 dB for
about half of it (measured: decay 0.4 is heard for 0.37 s). `sdglpgres` adds resonance, which fades
as the gate closes. `sdglpgsus` is a floor the vactrol settles on instead of going dark: at 0.3 it
holds about 10 dB under the strike. With `sdglpgretrig` 1, each hit found inside the event
lights it again from where it is, so one event of a break is plucked hit by hit. A hit is the fast
follower jumping past twice the slow one: a held supersaw's beating struck it once in 1.5 s
(a lower threshold, 1.6, struck it 8 times), and notes that run into each other (the `arp` bank's
phrases, measured) do not strike it at all.

**`sdgunison`.** A delay that grows or shrinks at a steady rate reads its input at a steady
different speed: the Doppler effect, a held pitch. Each copy is two such delays, half a turn apart
on a 30 ms window and crossfaded, so none is ever heard jumping back. Six copies, three a side,
are spaced as Roland's JP-8000 spaced its seven saws (Adam Szabo measured them), the outer one
`sdgunisondetune` cents from the note: at 20 cents the left side reads -20.4, -3.6 and +11.5 cents,
the right -11.6, +3.7 and +19.9. The mix follows the JP-8000's curve too: the note goes down a
little as the copies come up. Mode 1 is an ensemble instead: three copies a side around 6 ms,
swept by a slow wave (`sdgunisonrate`) and one ten times faster, 120 degrees apart, the right side
60 degrees on, as the Solina's chorus did.

**`sdgvibrato`.** A delay swinging by A seconds at f Hz moves the pitch by up to 2&pi;fA, so the
module sets A from the depth asked and the rate. The note holds straight for `sdgvibratodelay`,
then the swing grows in `sdgvibratorise`; its speed wanders by up to 15 % with `sdgvibratodrift`,
and each note starts at a phase of its own. A delay reads slower while it grows and faster while it
shrinks, but not by the same amount: the pitch goes down exactly by the depth, and up a little
less (at 2 semitones, down 200 cents and up 179). Measured: 0.3 swings 30.0 cents down, and the note
is straight to 0.05 cents before the delay.

**`sdgscoop`.** The pitch follows an envelope in semitones: from `sdgscoop` onto the note in
`sdgscooptime`, held, then to `sdgscoopfall` in the last `sdgscoopfalltime`. A delay played back at
a ratio r grows by 1 - r every second, so the delay is the running sum of 1 - r. Above the note the
sum goes below zero, and a delay cannot read the future: the module works the whole curve out when
the event arrives, bend by bend so that a 5 ms scoop on a long note is not missed, and starts
the delay at the lead it needs. If the delay would pass half a second,
both bends are made shallower until it fits. Measured: a scoop of -3 in 0.07 s follows its curve
within 13 cents and is within 0.07 cents of the note from 0.1 s; a fall of -12 in 0.3 s follows its
curve within 9 cents.

**`sdgoctave`.** Two ways down. The sine is a `SinOsc` at half the note's pitch, following the
level of the note's fundamental: exact, on every note of a chord, but it needs to know the note. The divider is
the Boss OC-2's circuit: the fundamental is filtered out and its level normalised, a Schmidt
trigger squares it up (its hysteresis keeps harmonics from firing it twice), a flip-flop halves
that, and the fundamental is switched between itself and its inverse at the halved rate. It
switches where the trigger fires, at 0.3 of the fundamental's normalised swing, not at a zero
crossing, so the flipped wave has a small step once a period; the low pass at twice the note
smooths it. The sub
keeps the note's own envelope and needs no note number, but wants a single strong note: chords make
it stutter. `sdgoctavesine` picks; when it is not given it is the sine on a synth note or a sample
whose note `sdgroot` gives, the divider on anything else. Any of `sdgoctave`, `sdgoctavedown2`
and `sdgoctaveup` switches the module on, and the ones not given are 0. The octave up is the normalised
fundamental through the second Chebyshev polynomial (2x&sup2; - 1), which is the octave alone.
Measured: the sine on a 220 Hz note at 110.000 Hz; the divider on the moog C3 file 0.10 cents off
half, and never an octave too low.

**`sdgsympa`.** Each string is a `Pluck`, a delay line with a filter in its loop. The loop's filter
is set for each string so that its fundamental takes `sdgsympadecay` to fall 60 dB whatever its
pitch, and the delay is shortened by the filter's own delay, or a high string goes flat (the same
correction as `sdgpluck`'s). In feed mode the string takes the sound in continuously, band-limited
around it so the bass does not drive a high string, and rings where the sound is in tune with it.
That is how sympathetic strings work, and also why they hardly sound on a break or on noise. In
struck mode (`sdgsympastrike` 1) each hit found in the sound plucks them. Chords (`sdgsympachord`)
are the note alone, with its octave, with a fifth and octave, major, minor, and a tanpura (fifth,
octave, two octaves), spread across the stereo field. `sdgsympanote` moves the strings away from
the note, without moving the sound. Measured: in tune within 0.06 cents from midi 36 to 96, the
fundamental's 60 dB fall 2.0 to 2.4 s for a decay of 2.

**`sdgmouth`.** Five band passes at the formants of a tenor singing a, e, i, o or u (the Vowel
quark's table, which SuperDirt already needs). Between two vowels the formant frequencies are
blended in octaves and their levels and widths in a straight line, so 1.5 is a vowel between e and
i. Every vowel passes the same energy of pink noise, so a move is a change of colour, not of level.
`sdgmouthsize` -1 moves every formant half an octave down (a bigger mouth), 1 half an octave up
(a smaller one); `sdgmouthq` sharpens them. How loud a mouth is still depends on where the note's
harmonics fall against the formants, so the wet sound follows the dry one's level (within 12 dB
either way). `sdgmouthrate`
swings between the two vowels that many times a cycle, at the event's `cps`. It needs harmonics to
shape: on a sine it does little.

## Time and tails

A module cannot make an event earlier: SuperDirt fixes the event's time before the modules run. So
everything that moves pitch through a delay makes part of the note late.

| module, setting | late by |
|-----------------|---------|
| `sdgvibrato` 0.3 at 5.5 Hz (the default) | 0.5 ms on average, swinging 0 to 1 ms |
| `sdgvibrato` 2 at 5.5 Hz | 3.2 ms, swinging 0 to 6 |
| `sdgvibrato` 2 at 0.5 Hz (the deepest, slowest) | 35 ms, swinging 0 to 69 |
| `sdgunison`, the copies | they come in about 15 ms after the note (6 ms in mode 1); the note itself is on time |
| `sdgscoop` -2 in 0.08 s (the default) | 2.5 ms from the landing on |
| `sdgscoop` -5 / -12 in 0.08 s | 6 / 13 ms from the landing on |
| `sdgscoop` -12 in 0.2 s | 33 ms |
| `sdgscoop` 5 / 12 in 0.08 s (from above) | the start by 7 / 19 ms, then on time |
| `sdgscoopfall` -12 in 0.3 s | the end 49 ms later (the event is made longer for it) |
| `sdgscoopfall` 12 in 0.3 s (a doit) | the whole note by 71 ms, the end on time |
| `sdgscoop 0`, `sdgvibrato 0` | one sample (a delay line's shortest delay) |

A scoop from below reads slower than the note, so the note falls behind and stays behind. A scoop
from above, or a doit, needs a lead: the note starts late and catches up during the bend. A deep
fall must be short: -12 st fits up to about 1.4 s, -24 st up to about 0.4 s; a longer one is made
shallower. Big scoops and deep slow vibratos are heard as late; in a tight pattern keep them small,
or move the pattern earlier with `nudge`.

`sdgunison`, `sdgvibrato`, `sdgscoop` and `sdgsympa` make the event last longer: SuperDirt frees
an event's synths when its `sustain` is over, so each sets `~sustain` longer before SuperDirt reads
it, by 35 ms (unison; 17 ms in mode 1), 75 ms (vibrato), what the fall needs (scoop), and
`sdgsympadecay` (the strings ring out). A sample would then play twice, since SuperDirt's sample
synth loops until the event ends, so each closes its own input 4 ms before the length the event had
when it arrived. Measured with a sample source that loops as SuperDirt's does: each of the four at
its longest, and all four together, never start the sample again, while a control that made the
event longer without closing its input played it a second time.

`sdgfilter`, `sdglpg`, `sdgmouth` and `sdgoctave` stay inside the note: an envelope longer than the
note is cut with it, which is right, since a pluck on a sixteenth is a sixteenth long.

## Register

Under about 50 Hz a note's octave down is under 25 Hz, which no laptop plays and little else does.
The sine goes up an octave whenever it would fall under 25 Hz, so under an e2 it doubles the note
instead; the divider loses everything under 25 Hz to a steep high pass. Play basses at a3 to a2
for a sub that is heard. On a C2 sample the sine folds onto the note itself.

## Order

SuperDirtGUI reads `modules/` in name order, after SuperDirt's own modules, so on one event they run
`sdgfilter`, `sdglpg`, `sdgmouth`, `sdgoctave`, `sdgscoop`, `sdgsympa`, `sdgunison`, `sdgvibrato`.
Stock `lpf`, `hpf` and `vowel` run before all of them: `lpf` with `sdgfilter` is two filters in
series. `sdgmouth` runs before `sdgoctave`, and its formants take out a low note's fundamental,
which the divider needs: on a low note, mouth and octave together want `sdgoctavesine 1` and a known
note.

## Levels

Every module ends in a soft ceiling: up to 1 inside the event it changes nothing, and above that it
bends towards 2, never past it. At gain 1 that is -1.9 dBFS per side on the orbit at most, from any
setting.

Measured at gain 1 on eleven sources (`sdgsub` at a2 and a3, `sdgsupersaw` at e5, a steady sine
and a steady saw, the moog C2 and C3 files with their `sdgroot`, a pad, an arpy, a juno and a break
sample) and a four-note `sdgpad` chord, notes 1.5 s long, each setting in the first column with the
others at their defaults, all of it rendered five times: the change in loudest-moment loudness
(LUFS-M) against the same note dry, lowest, middle and highest over every source and every render.

| setting | lowest | middle | highest | loudest peak |
|---------|--------|--------|---------|--------------|
| `sdgfilter 4` (its defaults) | -40.0 LU | -0.9 | +1.0 | -8.2 dBFS |
| `sdgfilter 5 # sdgfilterq 0.7` | -38.3 | +0.1 | +5.4 | -5.3 |
| `sdgfilterq 1`, ladder | -41.0 | -3.5 | +5.2 | -5.8 |
| `sdgfilterq 1`, 12 dB low pass | -29.4 | -0.7 | +5.6 | -6.2 |
| `sdgfilterq 1`, band pass | -21.8 | -3.9 | +2.2 | -7.5 |
| `sdgfilterq 1`, high pass | -9.7 | -0.3 | +5.3 | -5.1 |
| `sdgfilterfollow 1 # sdgfilterq 0.6` | -2.3 | -1.5 | -0.8 | -5.6 |
| `sdgfilteraccent 1`, and four in a row | -35.5 | +1.3 | +3.7 | -7.9 |
| `sdglpg 1`, at the strike | -4.0 dB | -1.3 | -0.7 | -10.3 |
| `sdglpgsus 0.3`, what it holds | 9.3 dB under the strike | 10.2 | 16.2 | |
| `sdgunison 0.5` | -2.2 | +0.6 | +3.2 | -4.3 |
| `sdgunison 1` | -3.4 | -0.5 | +3.3 | -5.7 |
| `sdgunison 0.6 # sdgunisonmode 1` | -3.3 | -0.6 | +1.6 | -4.7 |
| `sdgvibrato 0.5` | -1.1 | 0.0 | +0.7 | -3.9 |
| `sdgscoop (-5)` | -1.5 | 0.0 | +1.0 | -2.7 |
| `sdgscoop 0 # sdgscoopfall (-12)` | -1.2 | 0.0 | +0.7 | -3.8 |
| `sdgoctave 0.5` | -0.4 | +0.4 | +1.4 | -3.6 |
| `sdgoctave 0.5 # sdgoctavesine 1` | -0.4 | +1.2 | +5.9 | -4.3 |
| `sdgoctave 0.6 # sdgoctavesine 0` | -0.1 | +0.3 | +0.8 | -3.3 |
| `sdgoctaveup 1` | -1.3 | +2.0 | +3.2 | -2.3 |
| `sdgsympa 0.4` | -2.4 | 0.0 | +2.8 | -5.3 |
| `sdgsympa 0.5`, chords 0 / 3 / 5 | -3.2 | +1.9 / -0.8 / -0.7 | +4.2 | -4.1 |
| `sdgsympa 0.6 # sdgsympastrike 1` | -5.4 | -2.7 | +2.3 (the break) | -6.8 |
| `sdgmouth 0.7` | -2.9 | -0.9 | +1.9 | -5.5 |
| `sdgmouth 0.8`, a to o | -3.6 | -1.1 | +2.0 | -5.3 |

The gate is judged at the strike, the loudest 10 ms of the first 60, without the two pads. Every
source but two came out the same in all five renders. The `sdgpad` chord changes by itself (its dry
loudness moved 0.8 LU over the five, 2.6 over five earlier ones), so its entries are good to about
1.5 LU; each source is taken against the middle of its five dry renders. `sdgunison` changes the
most: every copy starts at a random place in its window, so on a steady note the copies and the
note add up differently every time (below). Every peak above -5.1 dBFS is the four-note chord, whose
dry notes alone reach -4.5 to -6.4.

The dry notes peak at -5.1 to -8.0 dBFS (the chord -4.5) down to -20.6 (the pad sample). Where a row
reaches far down or far up, the sound did it as much as the module:

- A filter or a gate removes energy, and a slow pad has not swelled by the time a short envelope
  has closed: the default filter takes a pad sample 40 LU down, and the `sdgpad` chord 16 to 17. On
  pads give the filter an `sdgfilteratk` and an `sdgfiltersus`, as lesson 40 does.
- The gate is judged at the strike: by loudest-moment loudness a 0.3 s pluck reads 9 to 12 LU under
  the held note it came from, which is what a pluck is.
- `sdgunison` on one steady note is a matter of luck: over five renders `sdgunison 0.5` moved a
  110 Hz sine from -2.2 to +1.2 LU, a 110 Hz `sdgsub` from -1.8 to +2.1, the short arpy from -1.5
  to +3.2; the middle of all of them is +0.6. On a 55 Hz bass it adds +1.0 to +2.3 at 0.5 and +2.1
  to +3.3 at 1: the copies beat more slowly than the note lasts and mostly add in phase. The
  ensemble (mode 1) loses about 3 on 110 Hz notes, a comb with its 6 ms copies.
- The sine under the C2 moog sample folds onto the note itself and takes a little away. Forced on
  under a sample whose note is not known (the juno, +5.9), it plays under a c5 that is not there:
  that is why the sine is only the default where the note is known.
- The strings answer only what is in tune with them: on a pad sample that is not a c5 (and has no
  `sdgroot`) they take a little away; on a break they hardly sound, so `sdgsympastrike`.

Cost, sixteen of each at once, over sixteen saws: `sdgscoop`, `sdgvibrato`, the 12 dB filters and
`sdglpg` about 1 % of one core, `sdgoctave`, `sdgsympa` with one string and the ensemble 2 %,
`sdgfilter`'s ladder and `sdgmouth` 2.4 %, `sdgsympa` with four strings 3.6 %, `sdgunison` (six
delays a side) 4.8 %. Those were measured offline (the time scsynth took to render 20 s, less the
saws alone), which leaves out what a real-time server spends on every block, so they read lower than
the drum effects' figures; nothing came near the 20 % at which a module gets a second look. A chord
of four is four of each, and the modules with a tail make events last longer: `sdgsympa` by its
whole decay.

## Strudel names

Strudel has some of these built in, under other names. Tidal does not, and a future Tidal may take
those names, so these keep their own.

| Strudel | here |
|---------|------|
| `lpenv`, `lpattack`, `lpdecay`, `lpsustain`, `lprelease` | `sdgfilter`, `sdgfilteratk`, `sdgfilterdec`, `sdgfiltersus`, `sdgfilterrel` |
| `lpf`, `lpq` (with `lpenv`) | `sdgfiltercut`, `sdgfilterq` |
| `penv`, `pattack` | `sdgscoop`, `sdgscooptime` (Strudel's pitch envelope also has a decay and a release; `sdgscoopfall` is the release) |
| `vib`, `vibmod` | `sdgvibratorate`, `sdgvibrato` (Strudel's vibrato starts at once: `sdgvibratodelay 0`) |

## Writing one like these

A module is a function and a SynthDef ([writing-content.md](writing-content.md#a-module)), and the
rules of the [drum effects](drum-fx.md#writing-one-like-these) apply: a tail sets `~sustain` and
closes its input, no `XFade2`, every control clipped, nothing nil in the argument list. Two more:

- **A module that needs the note's pitch** copies the block between `// ---- the pitch of an event`
  and `// ---- end of the shared part` from `sdgfilter.scd`. It is the same text in `sdgfilter`,
  `sdgoctave` and `sdgsympa`, and changes in all three together. `pitchOf.value` answers the pitch
  in Hz, `pitchEndOf.(p)` the pitch at the end after `accelerate`, `rootKnown.(true)` whether a
  sample's note is known with its octave. Pass the pitch to the SynthDef under a name of the module's
  own (`sdgnotehz` here), never `sdgpitch`: that is a player's word, and every key of the event
  reaches every synth of it.
- **A delay that changes pitch** reads `1 - ratio` more delay every second. Work the curve out in
  the module function when you can, so the SynthDef starts at the lead it needs.

## How they were checked

Nobody listened during the build; it was measured instead (2026-11-12), with the lab of the
`sdg-sound-kit` skill. The first rounds ran as `/dirt/play` messages into a SuperDirt with
SuperDirtGUI on a private server. Then the machine's audio stopped answering any server, and the
rest, including every number on this page, was rendered offline: each event the way SuperDirt plays
it, the repo's synth file or a sample panned as SuperDirt pans it, then the modules with the
arguments their own module functions send, then SuperDirt's gate at the event's length. Where both
were run they agreed (the dry `sdgsub` at -15.5 LUFS in both).

- **Levels**: eleven sources (`sdgsub` at a2 and a3, `sdgsupersaw` at e5, a steady sine and saw, the
  moog C2 and C3 files with their `sdgroot`, a pad, an arpy, a juno and a break sample) and the
  four-note `sdgpad` chord, each dry and with 28 settings, five times over: the table above.
- **The amount at 0** against the dry note: the gate, unison, octave, strings and mouth sample for
  sample; vibrato and scoop exactly one sample late; the open filter within 0.5 LU.
- **Pitch**, frame by frame on the recordings: the numbers given under each module, and the chord
  of four notes each with its own scoop and vibrato.
- **Extremes**: every word at its smallest, its largest, 1000 times past and -1000 times; all
  eight on one event; notes two octaves up and down; `accelerate` with keytracking; a sample, played
  by a source that loops as SuperDirt's does, with every tail at its longest; silence, a steady DC
  and a sample at one, two and four channels. No NaN, no denormal numbers, no peak over the
  ceiling, no sample played twice, silence in giving exactly silence out. The spectrogram contact
  sheets of the extremes, the dense case and two A/B groups were looked at.
- **The pitch helper**, in the language: synths, drum voices, samples with `sdgroot`, `speed`,
  `loopAt`, `timescale`, `accelerate`, and every player in `players/`, each told apart by its
  SynthDef's controls.
- **Many at once**: four-note chords eight times a bar with all eight, and a sixteenth bassline with
  filter, accents, octave and scoop. Each part alone peaks under -5 dBFS; both summed on one orbit
  -1.8 to -3.3 dBFS over eight renders, and with the lesson's `gain 0.9` on the chords -3.2 to -4.2.
- [40-melodic-fx.tidal](../examples/tidal/lessons/40-melodic-fx.tidal) and the example lines of
  every module's header ran block by block in Tidal 1.9.5, every event's words checked against the
  modules' headers, its ranges and the voices' controls. Not yet played through SuperDirt from
  Tidal.

## Sources

- Mutable Instruments Plaits, `low_pass_gate.h` and `envelope.h` (MIT): the gate's cutoff law and
  the vactrol's shape. Julian Parker and Stefano D'Angelo, *A digital model of the Buchla lowpass-gate*
  (DAFx 2013).
- Adam Szabo, *How to emulate the super saw* (2010): the JP-8000's detune offsets and mix curve.
- The KR-106 guide (a model of the Juno-106): the LFO delay.
- Sound On Sound, *Synth Secrets* on brass and on envelopes: scoops, falls, the filter contour.
- Boss OC-2: the octave divider (Schmidt trigger, flip-flop, the fundamental switched).
- Csound's `streson`, and Mutable Instruments Rings' sympathetic mode: strings fed all the time.
- The Vowel quark: the formant table (tenor).
- Elektron's Syntakt manual: a filter envelope on every trig.
- Strudel's effects reference: `lpenv`, `penv`, `vib`.
- The Tidal list (uzu.lurk) on a filter envelope per note: the control-bus trick these replace.
