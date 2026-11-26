// synths/sdgratchet.scd - a roll in one event: sdgcount clicks spread over
// sdglen seconds, evenly or like a bouncing ball, each one pinging a resonant
// filter whose pitch walks from click to click.
//
// requires: DMRatchet (sc-drum-machine)
//
// parameters:
//   sdgcount   1 to 32               clicks in the roll
//   sdglen     0.01 to 2 s           from the first click to the last
//   sdgcurve   -1 to 1               0 even, above 0 faster and quieter (a bouncing ball), below 0 slowing
//   sdgfreq    60 to 12000 Hz        the filter's pitch at the first click, at note 0
//   sdgwalk    -48 to 48 semitones   how far the pitch walks over the roll
//   sdgcolor   0 to 1                each click's pitch scattered at random, up to an octave
//   sdgdecay   0.002 to 0.5 s        how long the filter rings after each click
//   sdgtone    0 to 1                0 a clean ping, 1 a noisy tick on every click
//   sdgbits    0 to 1                bit and sample-rate crush, 0 clean
//   sdgspread  0 to 1                clicks thrown left and right in turn
//   sdglevel   -36 to 6 dB           its level, 0 as measured
//
// the gaps shrink or grow by one ratio, so at sdgcurve 1 the last gap is 1/32 of
// the first, at -1 32 times it. presets, by n: 0 bounce, 1 ratchet, 2 slowdown,
// 3 zipper, 4 crushed, 5 ping pong, 6 machine gun, 7 tape stop, 8 geiger, 9 flam. note
// tunes it; legato or sustain cut the roll short.
//
//   d1 $ s "sdgratchet ~ ~ ~" # pF "sdgcount" "<4 8 16>"
//   d1 $ s "[sdgratchet:1, sdgkick]" # pF "sdgcurve" (range (-1) 1 sine)
//
// examples/tidal/lessons/19-drums-small-machines.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMRatchet: played on its own there, here through SuperDirt
var voice = \DMRatchet.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
