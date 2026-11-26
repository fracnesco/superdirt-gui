// synths/sdgsync.scd - a hard sync lead: one oscillator restarts another, and
// moving the second one's pitch makes the tearing, vocal sweep.
//
// requires: SVSync (sc-synth-voices)
//
// parameters:
//   sdgsync   1 to 8 x             where the second oscillator sits, as a ratio of the note
//   sdgsweep  0 to 10 x            how far above that each note starts (0 is no sweep)
//   sdgdecay  0.01 to 2 s          how fast the sweep comes down
//   sdgcut    30 to 18000 Hz       a low pass, to take the edge off
//   sdgq      0 to 1               resonance
//   sdgvib    0 to 1 semitones     vibrato depth
//   sdgrate   0.1 to 12 Hz         vibrato speed
//   sdgslide  -24 to 24 semitones  a note starts this far away and glides home
//   sdgglide  0.01 to 1 s          how long that glide takes
//   sdgkey    0 to 1               keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgdrive  0 to 1               saturation: 0.3 as made, 0 nearly clean, 1 hard
//
// presets, by n: 0 sync lead, 1 tearing, 2 static, 3 vocal, 4 zap, 5 dark, 6 screamer,
// 7 slow sweep, 8 vibrato, 9 pluck. a pattern's n picks one of them and note plays the
// pitch: s "sdgsync:1" # note "0 7".
//
//   d1 $ note "a4 c5 e5 g5" # s "sdgsync" # legato 1 # pF "sdgsweep" 5
//   d1 $ note "a4" # s "sdgsync" # legato 1 # pF "sdgsync" (range 1 6 sine)
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVSync: played on its own there, here through SuperDirt
var voice = \SVSync.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
