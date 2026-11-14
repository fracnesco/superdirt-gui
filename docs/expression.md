# expression: how a note is played

Four words tell a sound how to play a note: `vel`, `acc`, `art` and `expr`.
They mean the same on every sound - a sample, a drum voice, a synth - so a
pattern says how to play without knowing what the sound's own parameters are
called. A fifth, `dyn`, is the conductor's: it moves the whole band at once.
Every value is a number; the middle one is the sound as it was made.

```haskell
d1 $ hits "sdgkick:1" "1 ~ ~ 0.6 0.9 ~ ~ ~"
d2 $ s "sdghat*16" # n 3 # vel 0.6 # acc "1 0 0.5 0"
d3 $ note "c5 e5 g5 c6" # s "sdgpluck" # art "0.1 0.9" # expr (slow 8 sine)
conduct "<0.8 1 0.6>"
```

| word | range | neutral | what it does |
|---|---|---|---|
| `vel` | 0 to 1 | 0.8 | how hard. Each 0.1 is 3 dB (1 is +6 dB, 0.5 is -9 dB, 0 is -24 dB), and the sound's colour moves with it |
| `acc` | -1 to 1 | 0 | an accent on top of vel: 1 adds 0.3 of vel (+9 dB), -1 a ghost note; a sound can answer an accent in its own way too |
| `art` | 0 to 1 | 0.5 | articulation: the note's length (a quarter at 0, twice at 1) and the sound's own decay together. A sample is never made longer than it is |
| `expr` | 0 to 1 | 0.5 | intensity, one knob per sound: darker and gentler below, brighter and harder above |
| `dyn` | 0 to 1 | 0.8 | the conductor: added to every note's vel. `conduct` sets it for every pattern and orbit |

`vel`, `acc` and the conductor add up into one vel, clipped to 0..1: `vel 0.6
# acc 0.5` plays at 0.75, and under `conduct 0.5` a note of `vel 1` plays at
0.7.

## In Tidal

The words and four functions are in `examples/tidal/functions/expression.hs`.
The boot file does not load it yet; once Tidal has started:

```haskell
:sdgload expression
```

| function | what it does |
|---|---|
| `hits sound vels` | a rhythm written as weights: `hits "sdgkick:1" "1 ~ 0.6 ~"` - every number a hit and how hard, `~` a rest |
| `cresc n from to` | vel from one value to the other over n cycles, again and again; a diminuendo when `from` is the louder |
| `human amt` | each note up to amt x 20 ms early or late, and its accent up to amt x 0.35 off, different every time (0.2 a steady drummer, 1 a sloppy one) |
| `conduct dyns` | the band's dynamics, a pattern: `conduct "<0.8 1 0.6>"`, `conduct (slow 16 $ range 0.5 1 sine)`. hush stops it where it was; `conduct 0.8` puts it back |

A continuous pattern given to `vel` is read once per note, so `# vel (range
0.5 1 rand)` gives every note its own value; `segment` is needed only when the
words are the pattern's structure.

## What each sound does with them

Level and length are the same for every sound. The rest - the colour - is
written in each sound's file, under its parameters:

```
// expression:
//   vel   sdgclick  -0.2..+0.15
//   vel   sdgpunch  x0.5..x1.2
//   art   sdgdecay  x0.35..x1.6
//   expr  sdgdrive  -0.1..+0.4
```

Each line is a word, one of the sound's parameters, and what that parameter
becomes at the word's low end (vel 0, acc -1, art 0, expr 0) and at its high
end (1). At the neutral point in between the sound is as it was. `x` is
times (`x0.5` halves it, from 0.8 down to 0 for vel), `+` and `-` an amount
added. The value it starts from is the event's own - a preset's, a pattern's -
else the SynthDef's default, so every preset keeps its character and moves
from there. A trailing `from 18000` gives a value for a parameter no SynthDef
has, like `cutoff`.

The sounds with lines so far:

| sound | vel | acc | art | expr |
|---|---|---|---|---|
| `sdgkick` | click, tone, punch | drive | decay | tone, drive |
| `sdgsnare` | tone, snap, punch | snap | decay, noise | tone, drive |
| `sdghat` | tone, click | click | decay (closed to open) | tone, bits |
| `sdgclap` | tone, hands | - | tail, decay | tone, spread |
| `sdgtom` | tone, stick, punch | - | decay | tone, snap |
| `sdgpluck` | brightness, damping | brightness | decay | damping, brightness |
| `sdgacid` | filter envelope | the 303 accent | decay | cutoff, resonance, envelope |
| `sdgfm` | index | index | decay | index |
| samples | darker when soft | darker as a ghost | (length only) | muffled below, driven above |

A synth with no line for `expr` gets a low pass below 0.5. Samples share one
profile (`SDGExpression.sampleProfileText`); a bank can have its own:

```supercollider
~sdg.expression.setProfile(\breaks125, "vel  cutoff  x0.3..x1  from 18000");
~sdg.expression.setProfile(\breaks125, nil);   // back to the shared one
```

To give another synth its colour, add an `// expression:` block to its file,
after the parameters and a `//` line; the window's reload reads it again.

## How it works

`SDGExpression` (`~sdg.expression`) adds a module, `sdgexpr`, at the front of
SuperDirt's module list. It runs inside each event before `sound` and the
sample players read it, so it can change the gain, the sustain and the
sound's parameters before any synth is sent: SuperDirt fixes an event's
time before its modules run, so timing (`human`) is done in Tidal, and level
and colour are done here. The gain is multiplied by `10 ** ((vel - 0.8) * 30
/ 80)` (`dirt_gate` plays `gain ** 4`).

`conduct` plays the sound `sdgconduct`, which plays nothing: each of its
events sets the conductor from its own time on, for every orbit, and the
module reads the conductor at each note's time. `free` takes both out.

## How it was checked

Headless, in the scratchpad of 2026-11-14 (`expr/`): `t_expr.scd` (104
checks) sends `/dirt/play` messages to a check SuperDirt and reads what the
last module sees - every word on a drum voice, a pitched synth and a sample
bank, against the arithmetic above; the module first and before `sound`; the
conductor's timing; reload and free. `t_tidal.scd` plays
patterns of every word through real Tidal 1.9.5 into the check SuperDirt
and checks the gain of every event against its words and the conductor.
Neither run proves how it sounds: the colour ranges in the files were chosen
by reading each synth, not by ear.
