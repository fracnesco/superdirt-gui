// synths/sdgtom.scd - a tom, conga or bongo: a tuned skin that starts sharp and settles,
// as the 808's do, with a stick on top and a breath of noise under the low ones. sdgcolor
// rounds the sine toward the 909's shaped triangle.
//
// requires: DMTom (sc-drum-machine)
//
// parameters:
//   sdgfreq    40 to 600 Hz       its pitch at note 0
//   sdgdecay   0.05 to 2 s        how long it rings (to -60 dB)
//   sdgpunch   0 to 24 semitones  how far above its pitch the hit starts
//   sdgbend    0.001 to 1 s       how long it takes to settle
//   sdgsnap    0 to 1             noise under the skin, the 808 low tom's
//   sdgclick   0 to 1             the stick
//   sdgtone    0 to 1             dark to bright: the stick, the noise and the 909 body
//   sdgcolor   0 to 1             0 the 808's sine, 1 the 909's rounded triangle
//   sdglevel   -36 to 6 dB        its level, 0 as measured
//
// expression:
//   vel   sdgtone   -0.2..+0.1
//   vel   sdgclick  -0.15..+0.15
//   vel   sdgpunch  x0.5..x1.3
//   art   sdgdecay  x0.35..x1.6
//   expr  sdgtone   -0.25..+0.3
//   expr  sdgsnap   -0.1..+0.25
//
// presets, by n: 0 low tom, 1 mid tom, 2 high tom, 3 conga, 4 bongo, 5 808 deep,
// 6 909 low, 7 909 high, 8 syndrum, 9 floor tom. note tunes it in semitones from its
// own pitch, so one preset plays a whole set of toms.
//
//   d1 $ s "sdgtom:2 sdgtom:1 ~ sdgtom" # legato 1
//   d1 $ n "3 3 4 3" # s "sdgtom" # note "0 0 0 -5"
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMTom: played on its own there, here through SuperDirt
var voice = \DMTom.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
