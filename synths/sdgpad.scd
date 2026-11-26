// synths/sdgpad.scd - a warm analog pad: saws and pulses that drift against each
// other, through a low pass that moves slowly and differently in each ear.
//
// requires: SVPad (sc-synth-voices)
//
// parameters:
//   sdgdetune  0 to 1          how far the oscillators drift apart
//   sdgcut     30 to 18000 Hz  the low pass
//   sdgq       0 to 1          resonance
//   sdgmove    0 to 3 octaves  how far the filter moves, either way
//   sdgrate    0.01 to 2 Hz    how fast it moves
//   sdgatk     0 to 8 s        attack
//   sdgrel     0 to 8 s        release
//   sdgcurve   -8 to 8         the release's bend: -2 rounded (as made), 0 straight
//   sdgkey     0 to 1          keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgdrive   0 to 1          saturation: 0.3 as made, 0 clean, 1 hard
//
// presets, by n: 0 warm, 1 dark, 2 bright, 3 sweep, 4 wide, 5 resonant motion, 6 slow
// swell, 7 stab, 8 ambient drift, 9 tight chords. a pattern's n picks one of them and
// note plays the pitch: s "sdgpad:1" # note "0 7".
//
// SuperDirt ends the event at the end of sustain, so attack and release happen
// inside it, shortened together if a note is too short for both. Chords want
// legato 1 and a slow pattern.
//
//   d1 $ slow 2 $ note "a'min7 f'maj7" # s "sdgpad" # legato 1
//   d1 $ slow 4 $ note "c'maj9" # s "sdgpad" # legato 1 # pF "sdgcut" (slow 8 $ range 400 2500 sine)
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVPad: played on its own there, here through SuperDirt
var voice = \SVPad.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
