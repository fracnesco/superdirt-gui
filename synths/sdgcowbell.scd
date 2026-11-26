// synths/sdgcowbell.scd - a cowbell: the 808's two square waves a fifth-ish
// apart through a filter, loud for the first few milliseconds and then a ringing
// tail. agogo and bell by preset; ring the two together for clank.
//
// requires: DMCowbell (sc-drum-machine)
//
// parameters:
//   sdgdecay   0.05 to 3 s  how long the tail rings
//   sdgtone    0 to 1       dark to bright: 0 nearly two sines, 1 the squares' edges
//   sdgcolor   0.05 to 1    the upper tone, 1 + color times the lower: 0.48 the 808, 1 an octave
//   sdgmetal   0 to 1       the two rung against each other: 0 a clean pair, 1 clank
//   sdgclick   0 to 1       how far the first 12 ms stand out over the tail
//   sdgtune    -24 to 24 semitones  tunes it like note does, on top of note
//   sdglevel   -36 to 6 dB  its level, 0 as measured
//
// presets, by n: 0 808, 1 808 short, 2 agogo, 3 bell, 4 clank, 5 808 long, 6 fifth,
// 7 tin can, 8 gamelan, 9 two-tone. note tunes it in semitones from the 808's 558 Hz;
// agogo pairs are a note apart, "0 5" or "0 7".
//
//   d1 $ s "sdgcowbell(3,8)"
//   d1 $ s "sdgcowbell:2*8" # note "7 0 0 7 0 7 0 0"
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMCowbell: played on its own there, here through SuperDirt
var voice = \DMCowbell.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
