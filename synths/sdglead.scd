// synths/sdglead.scd - a mono synth lead: two saws and a square an octave down,
// a filter that opens on each note, vibrato that comes in late.
//
// requires: SVLead (sc-synth-voices)
//
// parameters:
//   sdgdetune    0 to 1               the two saws apart (1 is a quarter tone each way)
//   sdgsquare    0 to 1               how much of the square an octave down
//   sdgcut       30 to 18000 Hz       the low pass with its envelope closed
//   sdgq         0 to 1               resonance
//   sdgenv       0 to 1               how far each note opens the filter (6 octaves at 1)
//   sdgdecay     0.01 to 2 s          how fast it closes again
//   sdgdrive     0 to 1               saturation
//   sdgvib       0 to 1 semitones     vibrato depth
//   sdgrate      0.1 to 12 Hz         vibrato speed
//   sdgvibdelay  0 to 2 s             how long a note holds before the vibrato comes in
//   sdgslide     -24 to 24 semitones  a note starts this far away and glides home
//   sdgglide     0.01 to 1 s          how long that glide takes
//   sdgkey       0 to 1               keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgatk       0.001 to 2 s         attack (4 ms as made)
//   sdgrel       0.005 to 2 s         release (20 ms as made)
//
// presets, by n: 0 mono lead, 1 fat saw, 2 singing, 3 squelchy, 4 soft, 5 screaming,
// 6 bass lead, 7 brass, 8 pluck, 9 slow glide. a pattern's n picks one of them and note
// plays the pitch: s "sdglead:1" # note "0 7".
//
// as on sdgacid a slide is the distance back to the note before.
//
//   d1 $ note "a5 c6 e6 d6" # s "sdglead" # legato 1 # pF "sdgvib" 0.3
//   d1 $ note "a5 e6" # s "sdglead" # legato 1 # pF "sdgslide" "0 -7"
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVLead: played on its own there, here through SuperDirt
var voice = \SVLead.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
