// synths/sdgstrings.scd - a string machine: one bright saw an octave doubled,
// thickened by a chorus of three modulated delays, the sound of the Solina.
//
// requires: SVStrings (sc-synth-voices)
//
// parameters:
//   sdgchorus  0 to 1          how deep the chorus goes
//   sdgcut     30 to 18000 Hz  the low pass
//   sdgbright  0 to 1          how much of the octave above
//   sdgatk     0 to 4 s        attack
//   sdgrel     0 to 4 s        release
//   sdgrate    0.1 to 4 x      how fast the chorus moves, 1 as made (0.6 Hz sweep, 6.3 Hz shimmer)
//   sdgcurve   -8 to 8         the release's bend: -2 rounded (as made), 0 straight
//   sdgkey     0 to 1          keytrack: 1 moves the cutoff an octave per octave around c5
//
// presets, by n: 0 solina, 1 dark, 2 bright, 3 slow, 4 stab, 5 dry, 6 lush, 7 cello,
// 8 violins, 9 pad. a pattern's n picks one of them and note plays the pitch: s
// "sdgstrings:1" # note "0 7".
//
// attack and release happen inside sustain, shortened together if a note is too
// short for both.
//
//   d1 $ slow 2 $ note "c'maj7 a'min7" # s "sdgstrings" # legato 1
//   d1 $ slow 2 $ note "c'maj7 a'min7" # s "sdgstrings" # legato 1 # pF "sdgchorus" 1 # pF "sdgatk" 1
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVStrings: played on its own there, here through SuperDirt
var voice = \SVStrings.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
