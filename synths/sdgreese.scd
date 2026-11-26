// synths/sdgreese.scd - the reese bass of drum and bass: detuned saws that beat
// against each other, a clean sine holding the bottom, some drive.
//
// requires: SVReese (sc-synth-voices)
//
// parameters:
//   sdgdetune  0 to 1 semitones  how far apart the saws are (0.1 slow, 0.5 nasty)
//   sdgsub     0 to 1            how much of the sine
//   sdgcut     30 to 18000 Hz    the low pass with its envelope closed
//   sdgq       0 to 1            resonance
//   sdgenv     0 to 1            how far each note opens the filter (6 octaves at 1)
//   sdgdecay   0.01 to 2 s       how fast it closes again
//   sdgdrive   0 to 1            saturation
//   sdgkey     0 to 1            keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgdrift   0 to 1            the saws wander slowly in pitch, up to a fifth of a semitone
//
// presets, by n: 0 reese, 1 slow beat, 2 nasty, 3 sub heavy, 4 growl, 5 bright,
// 6 pluck, 7 wide, 8 clean, 9 acid. a pattern's n picks one of them and note plays the
// pitch: s "sdgreese:1" # note "0 7".
//
//   d1 $ note "a2 ~ ~ a2 ~ ~ c3 ~" # s "sdgreese" # legato 1
//   d1 $ note "e2" # s "sdgreese" # legato 1 # pF "sdgcut" (slow 4 $ range 200 2000 sine)
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVReese: played on its own there, here through SuperDirt
var voice = \SVReese.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
