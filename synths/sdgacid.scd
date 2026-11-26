// synths/sdgacid.scd - a 303-like voice: one oscillator, a resonant low pass, and
// an envelope that opens the filter on each note. plucks and arpeggios too.
//
// requires: SVAcid (sc-synth-voices)
//
// parameters:
//   sdgcut     30 to 18000 Hz       the filter with its envelope closed
//   sdgq       0 to 1               resonance; near 1 it squelches
//   sdgenv     0 to 1               how far each note opens the filter (6 octaves at 1)
//   sdgdecay   0.01 to 2 s          how fast it closes again
//   sdgaccent  0 to 1               louder, brighter and shorter, the 303's accent
//   sdgslide   -24 to 24 semitones  a note starts this far away and glides home
//   sdgglide   0.01 to 1 s          how long that glide takes
//   sdgwave    0 to 1               0 a saw, 1 a square
//   sdgkey     0 to 1               keytrack: 1 moves the cutoff an octave per octave around c5
//   sdgcurve   -8 to 8              the filter envelope's bend: -4 as made, 0 straight
//   sdgdrive   0 to 1               saturation after the filter: 0.5 as made, 0 clean, 1 hard
//
// expression:
//   vel   sdgenv    -0.25..+0.15
//   acc   sdgaccent 0..+0.9
//   art   sdgdecay  x0.4..x2
//   expr  sdgcut    x0.4..x3
//   expr  sdgq      -0.25..+0.25
//   expr  sdgenv    -0.2..+0.2
//
// presets, by n: 0 303, 1 squelch, 2 square, 3 deep rubber, 4 plucky, 5 screamer,
// 6 open, 7 muted, 8 long decay, 9 slow glide. a pattern's n picks one of them and note
// plays the pitch: s "sdgacid:1" # note "0 7".
//
// a synth forgets the note before it, so a slide is written as the distance
// back to that note: after a2, a3 with sdgslide -12 glides up from a2.
//
//   d1 $ note "a2 a2 a3 a2" # s "sdgacid" # legato 0.6 # pF "sdgq" 0.8
//   d1 $ note "a2 a3" # s "sdgacid" # legato 1 # pF "sdgslide" "0 -12"
//
// examples/tidal/lessons/11-acid.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVAcid: played on its own there, here through SuperDirt
var voice = \SVAcid.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
