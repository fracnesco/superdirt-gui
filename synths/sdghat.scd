// synths/sdghat.scd - a hi-hat: the 808's six square oscillators, a band pass
// around 7 kHz and a high pass, through a swing VCA. closed, pedal and open by
// decay; noise in place of the squares for the sampled 909 kind.
//
// requires: DMHat (sc-drum-machine)
//
// parameters:
//   sdgdecay   0.02 to 2 s  how long it rings: 0.1 closed, 0.5 and up open
//   sdgtone    0 to 1       dark to bright: the high pass from 3 to 10 kHz, the 3.4 kHz band under it
//   sdgmetal   0 to 1       0 white noise, 1 the six squares only
//   sdgcolor   0 to 1       the squares' spread: 0 the 808's 205 to 800 Hz, 1 the 606's tighter 245 to 619
//   sdgclick   0 to 1       a sharp tick on top of the first 10 ms; 0 a soft "chick"
//   sdgbits    0 to 1       the 909's sampled grit: fewer bits and a lower rate, 0 clean
//   sdgtune    -24 to 24 semitones  tunes the squares and, half as far, the filters, as note does
//   sdglevel   -36 to 6 dB  its level, 0 as measured
//
// expression:
//   vel   sdgtone   -0.25..+0.1
//   vel   sdgclick  -0.4..+0.3
//   acc   sdgclick  -0.3..+0.3
//   art   sdgdecay  x0.4..x3
//   expr  sdgtone   -0.3..+0.2
//   expr  sdgbits   0..+0.4
//
// presets, by n: 0 808 closed, 1 pedal, 2 808 open, 3 909 closed, 4 909 open,
// 5 606 closed, 6 606 open, 7 shaker, 8 crushed, 9 dark open. note shifts the squares
// and half as much the filters. put closed and open in one cut group and a closed hat
// chokes the open one:
//
//   d1 $ s "sdghat*8" # n "0 0 2 0 0 1 2 0" # cut 1
//   d1 $ s "sdghat:3*16" # gain "1 0.9" # pF "sdgdecay" (range 0.05 0.2 sine)
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMHat: played on its own there, here through SuperDirt
var voice = \DMHat.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
