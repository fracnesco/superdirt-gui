// synths/sdgchaos.scd - digital and chaotic noise percussion: a chaotic source
// (crackle, logistic map, stepped noise or gendy) over a dropping sine,
// a comb that rings it, drive, and a sample-rate and bit crush. glitch snares,
// digital hats, broken kicks; no two hits are the same.
//
// requires: DMChaos (sc-drum-machine)
//
// parameters:
//   sdgcolor   0 to 1                the source: 0 crackle, 0.33 logistic map, 0.67 stepped noise, 1 gendy
//   sdgsnap    0 to 1                0 all body (a kick), 1 all noise (a hat)
//   sdgfreq    30 to 2000 Hz         the body's pitch, the comb's and gendy's, at note 0
//   sdgtone    0 to 1                dark to bright: the noise's band and how fast the source runs
//   sdgdecay   0.01 to 1.5 s         how long the body lasts
//   sdgnoise   0.01 to 1.5 s         how long the noise lasts
//   sdgpunch   0 to 48 semitones     how far above its pitch the body starts
//   sdgbend    0.001 to 1 s          how long that drop takes
//   sdgindex   0 to 1                the source bends the body's pitch: a broken, unstable body
//   sdgtail    0 to 1                a comb at the pitch rings the noise, up to half a second
//   sdgdrive   0 to 1                saturation, then folding past 0.5
//   sdgbits    0 to 1                bit and sample-rate crush, 0 clean
//   sdglevel   -36 to 6 dB           its level, 0 as measured
//
// presets, by n: 0 glitch snare, 1 digital hat, 2 broken kick, 3 crackle, 4 gendy tom,
// 5 static, 6 gendy kick, 7 logistic open hat, 8 broken clap, 9 digital rim. note tunes
// it; legato or sustain shorten it, like a choke.
//
//   d1 $ s "sdgchaos:2 ~ sdgchaos:0 ~" # pF "sdgbits" "<0 0.4 0.7>"
//   d1 $ s "sdgchaos:1*16" # pF "sdgcolor" (slow 4 saw) # pF "sdgnoise" (range 0.02 0.1 rand)
//
// examples/tidal/lessons/19-drums-small-machines.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMChaos: played on its own there, here through SuperDirt
var voice = \DMChaos.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
