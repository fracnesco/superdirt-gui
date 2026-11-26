// synths/sdgcymbal.scd - cymbals, gongs and bells: a wash of six square waves
// at the 808's out-of-tune ratios, multiplied in pairs and mixed with noise, under
// an FM bell that gives the ping. the wash darkens as it rings, and can swell in.
//
// requires: DMCymbal (sc-drum-machine)
//
// parameters:
//   sdgfreq    40 to 2000 Hz    its pitch at note 0: the squares start here, the bell an octave up
//   sdgdecay   0.1 to 8 s       how long it rings
//   sdgcolor   0 to 1           wash against bell: 0 a crash, 0.4 a ride, 1 a bell
//   sdgmetal   0 to 1           0 the wash is noise, 1 pure metal; a second, wilder modulator on the bell
//   sdgtone    0 to 1           dark to bright
//   sdgbloom   0 to 1           how slowly it swells in: 0 struck, 1 a two-second swell like a gong roll
//   sdgratio   0.5 to 8 x       the bell's modulator against its pitch: 1.41 a bell, 2.2 sheet metal
//   sdgindex   0 to 12          how hard the bell modulates at its brightest
//   sdgclick   0 to 1           the stick's tick at the strike
//   sdgdrive   0 to 1           saturation: trashier, a china
//   sdgspread  0 to 1           stereo width of the wash
//   sdglevel   -36 to 6 dB      its level, 0 as measured
//
// presets, by n: 0 ride, 1 crash, 2 china, 3 gong, 4 bell, 5 splash, 6 sizzle ride,
// 7 swell, 8 dark crash, 9 singing bowl. note tunes it in semitones from its own pitch.
// it rings up to 10 seconds: legato or sustain shorten it, like a hand that grabs the
// cymbal.
//
//   d1 $ s "sdgcymbal*8" # legato 1
//   d1 $ s "sdgcymbal:1" # pF "sdgbloom" "<0 0.5>"
//
// examples/tidal/lessons/17-drums-fm.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMCymbal: played on its own there, here through SuperDirt
var voice = \DMCymbal.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
