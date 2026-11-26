// synths/sdgclap.scd - a hand clap: noise through a band pass, struck as a few bursts a
// hand's width apart, the last one longer, with a short room after it. as in the 808 and
// 909; one burst and a narrow band make a finger snap.
//
// requires: DMClap (sc-drum-machine)
//
// parameters:
//   sdgfreq    300 to 4000 Hz  the band's centre at note 0
//   sdgq       0 to 1          how narrow the band is
//   sdgcount   1 to 8          how many hands, the bursts
//   sdgcolor   0 to 1          how loose they are: 4 to 24 ms apart, more uneven
//   sdgdecay   0.01 to 1 s     how long the last burst lasts
//   sdgtail    0 to 1          the room after it, louder and longer
//   sdgtone    0 to 1          dark to bright: air above the band
//   sdgspread  0 to 1          stereo width: each hand somewhere else
//   sdglevel   -36 to 6 dB     its level, 0 as measured
//
// expression:
//   vel   sdgtone   -0.2..+0.1
//   vel   sdgcount  x0.5..x1.25
//   art   sdgtail   x0.3..x1.8
//   art   sdgdecay  x0.5..x1.6
//   expr  sdgtone   -0.25..+0.3
//   expr  sdgspread -0.2..+0.4
//
// presets, by n: 0 808, 1 909, 2 tight, 3 big room, 4 snap, 5 trap, 6 real hands, 7 crowd,
// 8 lofi, 9 micro. note moves the band in semitones; legato or sustain shorten it, like a
// choke. every clap is a little different.
//
//   d1 $ s "~ sdgclap ~ sdgclap"
//   d1 $ s "~ sdgclap:3 ~ [sdgclap:4 sdgclap:4]" # pF "sdgspread" 0.6
//
// examples/tidal/lessons/16-drums-classic.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMClap: played on its own there, here through SuperDirt
var voice = \DMClap.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
