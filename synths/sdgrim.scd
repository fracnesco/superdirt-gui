// synths/sdgrim.scd - rimshot, claves, woodblock: short pings, the way the 808
// makes them - a resonant filter struck once, a lower one under it, a tick of
// noise, and clipping for the rimshot's crack.
//
// requires: DMRim (sc-drum-machine)
//
// parameters:
//   sdgcut     200 to 8000 Hz  the ping: 1710 the 808 rim, 2420 its claves
//   sdgcolor   0 to 1          where the low body sits under the ping, 0.1 to 0.8 of it
//   sdgtone    0 to 1          the balance, 0 all body to 1 all ping, and the tick's brightness
//   sdgdecay   0.005 to 0.5 s  how long the ping rings; the body rings a little longer
//   sdgsnap    0 to 1          the tick of noise against the pinged tones
//   sdgdrive   0 to 1          clipping: 0 a clean ping, 1 a hard crack
//   sdglevel   -36 to 6 dB     its level, 0 as measured
//
// presets, by n: 0 808 rim, 1 claves, 2 woodblock, 3 909 rim, 4 stick, 5 cross stick,
// 6 high block, 7 low block, 8 castanet, 9 hi click. note tunes both tones in
// semitones.
//
//   d1 $ s "~ sdgrim ~ sdgrim:3"
//   d1 $ s "sdgrim:1(3,8,<0 2>)" # note "<0 2 -3>"
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMRim: played on its own there, here through SuperDirt
var voice = \DMRim.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
