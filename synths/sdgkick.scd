// synths/sdgkick.scd - a kick drum: a sine that drops onto its pitch and rings out. sdgcolor
// goes from the 808, a ringing sine that sags a little as it fades, to the 909, a rounded
// triangle swept down from three times its pitch; a click on top, drive for the hard ones.
//
// requires: DMKick (sc-drum-machine)
//
// parameters:
//   sdgfreq    30 to 120 Hz       its pitch at note 0
//   sdgdecay   0.05 to 3 s        how long the body rings (to -60 dB)
//   sdgpunch   0 to 48 semitones  how far above its pitch the hit starts
//   sdgbend    0.001 to 1 s       how long that drop takes
//   sdgclick   0 to 1             the beater: a pulse and a breath of noise
//   sdgtone    0 to 1             dark to bright: the click and the 909 body
//   sdgcolor   0 to 1             0 the 808's sine, 1 the 909's rounded triangle
//   sdgdrive   0 to 1             saturation, 1 nearly a square
//   sdglevel   -36 to 6 dB        its level, 0 as measured
//
// expression:
//   vel   sdgclick  -0.2..+0.15
//   vel   sdgtone   -0.2..+0.1
//   vel   sdgpunch  x0.5..x1.2
//   acc   sdgdrive  -0.05..+0.15
//   art   sdgdecay  x0.35..x1.6
//   expr  sdgtone   -0.25..+0.3
//   expr  sdgdrive  -0.1..+0.4
//
// presets, by n: 0 808 long boom, 1 909, 2 606 tight, 3 hard techno, 4 deep sub, 5 linn,
// 6 gabber, 7 lofi soft, 8 trap 808, 9 minimal click. note tunes it in semitones from its
// own pitch; legato or sustain shorten it, like a choke.
//
//   d1 $ s "sdgkick*4"
//   d1 $ s "sdgkick:1*4" # pF "sdgdecay" 0.3 # note "-2"
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMKick: played on its own there, here through SuperDirt
var voice = \DMKick.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
