// synths/sdgsnare.scd - a snare drum: two tuned shells and a burst of filtered noise, the
// snares. sdgcolor goes from the 808, clean shells nearly an octave apart, to the 909,
// shaped shells a fifth apart whose noise holds a moment before it falls.
//
// requires: DMSnare (sc-drum-machine)
//
// parameters:
//   sdgfreq    80 to 500 Hz       the low shell at note 0
//   sdgdecay   0.03 to 1 s        how long the shells ring (to -60 dB)
//   sdgsnap    0 to 1             shells against noise, the 808's snappy
//   sdgnoise   0.02 to 1 s        how long the noise lasts
//   sdgtone    0 to 1             dark to bright: the upper shell and the noise band
//   sdgpunch   0 to 24 semitones  how far above its pitch the hit starts
//   sdgcolor   0 to 1             0 the 808, 1 the 909
//   sdgdrive   0 to 1             saturation of the shells
//   sdglevel   -36 to 6 dB        its level, 0 as measured
//
// expression:
//   vel   sdgtone   -0.2..+0.1
//   vel   sdgsnap   -0.15..+0.1
//   vel   sdgpunch  x0.5..x1.3
//   acc   sdgsnap   -0.2..+0.15
//   art   sdgdecay  x0.4..x1.8
//   art   sdgnoise  x0.35..x2
//   expr  sdgtone   -0.25..+0.3
//   expr  sdgdrive  -0.1..+0.4
//
// presets, by n: 0 808, 1 909, 2 tight, 3 piccolo, 4 fat, 5 rimshot crack, 6 brush,
// 7 trap, 8 lofi dusty, 9 gated 80s. note tunes the shells and, half as far, the noise;
// legato or sustain shorten it, like a choke.
//
//   d1 $ s "~ sdgsnare ~ sdgsnare"
//   d1 $ s "~ sdgsnare:1 ~ [~ sdgsnare:2]" # pF "sdgsnap" "0.7 0.4"
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMSnare: played on its own there, here through SuperDirt
var voice = \DMSnare.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
