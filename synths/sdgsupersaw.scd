// synths/sdgsupersaw.scd - the trance and big-room stack: seven saws, detuned
// unevenly the way Roland's JP-8000 did it, spread across the stereo field.
//
// requires: SVSupersaw (sc-synth-voices)
//
// parameters:
//   sdgdetune  0 to 1          how far apart the saws are (1 is almost two semitones)
//   sdgmix     0 to 1          the six outer saws against the middle one
//   sdgwidth   0 to 1          0 mono, 1 as wide as it goes
//   sdgcut     30 to 18000 Hz  the low pass with its envelope closed
//   sdgq       0 to 1          resonance
//   sdgenv     0 to 1          how far each note opens the filter (6 octaves at 1)
//   sdgdecay   0.01 to 2 s     how fast it closes again
//   sdgatk     0 to 4 s        attack
//   sdgrel     0 to 4 s        release
//   sdgcurve   -8 to 8         the release's bend: -2 rounded (as made), 0 straight
//   sdgkey     0 to 1          keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgdrive   0 to 1          saturation: 0.3 as made, 0 clean, 1 hard
//   sdgdrift   0 to 1          each saw wanders slowly in pitch
//
// presets, by n: 0 trance, 1 big room, 2 subtle, 3 pluck, 4 pad, 5 mono, 6 filtered,
// 7 wide, 8 stab, 9 lead. a pattern's n picks one of them and note plays the pitch: s
// "sdgsupersaw:1" # note "0 7".
//
// SuperDirt ends the event at the end of sustain, so attack and release happen
// inside it: a chord that should ring out wants a long legato.
//
//   d1 $ note "a'min7 f'maj7" # s "sdgsupersaw" # legato 1
//   d1 $ note (arp "up" "a'min7'8") # s "sdgsupersaw" # pF "sdgdetune" 0.6 # pF "sdgrel" 0.3
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVSupersaw: played on its own there, here through SuperDirt
var voice = \SVSupersaw.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
