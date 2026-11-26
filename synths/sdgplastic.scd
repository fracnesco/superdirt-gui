// synths/sdgplastic.scd - hyper-real material percussion: bubbles, latex, squeaks,
// plastic knocks and drips. a sine whose pitch moves a long way very fast, bent by fm
// and folding, through a resonant filter that follows it, and squashed at the end.
//
// requires: DMPlastic (sc-drum-machine)
//
// parameters:
//   sdgfreq      30 to 9000 Hz      the pitch, before note
//   sdgdecay     0.005 to 2 s       how long it rings
//   sdgatk       0.0005 to 0.5 s    how it starts: a rub swells, a snap does not
//   sdgpunch     0 to 48 semitones  how far above its pitch it starts: a snap
//   sdgbend      0.001 to 1 s       how long that fall takes
//   sdgrise      0 to 36 semitones  how far it rises as it dies: a bubble
//   sdgwobble    0 to 1             a wobble in pitch that dies away, rubber
//   sdgslip      0 to 1             catches and slips, the stick-slip of a squeak
//   sdgcolor     0 to 1             how fast the wobble and the slips go, 6 to 160 Hz
//   sdgratio     0.25 to 8 x        fm: the modulator against the pitch
//   sdgindex     0 to 10            fm: how much, falling over the hit
//   sdgwavefold  0 to 1             folding: shine
//   sdgq         0 to 1             resonance of the filter; high, it pings
//   sdgtone      0 to 1             the filter, from the pitch to 16 times it
//   sdgclick     0 to 1             a knock: the strike's own hollow modes
//   sdgdrive     0 to 1             how hard it is squashed at the end
//   sdglevel     -36 to 6 dB        its level, 0 as measured
//
// presets, by n: 0 bubble, 1 latex snap, 2 squeak, 3 plastic clank, 4 drip, 5 rubber,
// 6 cork pop, 7 balloon rub, 8 boing, 9 bottle tap. note tunes it in semitones; legato
// or sustain shorten it, like a choke.
//
//   d1 $ s "sdgplastic*8" # note (irand 12) # pan rand
//   d1 $ s "sdgplastic:1 ~ sdgplastic:3 sdgplastic:1" # pF "sdgwobble" "<0.2 0.8>"
//
// examples/tidal/lessons/18-drums-hyperreal.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMPlastic: played on its own there, here through SuperDirt
var voice = \DMPlastic.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
