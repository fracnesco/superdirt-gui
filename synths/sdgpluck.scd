// synths/sdgpluck.scd - a plucked string: a burst of noise rings in a short delay
// (Karplus-Strong). guitars, harps, kalimbas, depending on the two knobs.
//
// requires: SVPluck (sc-synth-voices)
//
// parameters:
//   sdgdecay   0.1 to 10 s  how long the string rings
//   sdgdamp    0 to 1       how fast the highs die, 0 bright to 1 dull
//   sdgbright  0 to 1       how sharp the pluck is, 0 soft to 1 hard
//   sdgpos     0 to 0.5     where it is plucked: 0 at the end (as made), 0.5 the middle, hollow
//   sdgwood    0 to 1       a wooden body under the string: two low resonances blended in (0 as made)
//   sdgdrift   0 to 1       the string wanders slowly in pitch (0 as made)
//
// expression:
//   vel   sdgbright -0.35..+0.2
//   vel   sdgdamp   +0.25..-0.1
//   acc   sdgbright -0.2..+0.2
//   art   sdgdecay  x0.25..x2
//   expr  sdgdamp   +0.35..-0.25
//   expr  sdgbright -0.2..+0.25
//
// presets, by n: 0 guitar, 1 harp, 2 kalimba, 3 muted, 4 steel, 5 nylon, 6 koto,
// 7 pizzicato, 8 bass, 9 ringing. a pattern's n picks one of them and note plays the
// pitch: s "sdgpluck:1" # note "0 7".
//
// a note ends at the end of its sustain whatever is still ringing, so let it
// have some legato.
//
//   d1 $ note (arp "up" "a'min7'8") # s "sdgpluck" # legato 2
//   d1 $ note (arp "updown" "a'min7'8") # s "sdgpluck" # legato 2 # pF "sdgdamp" 0.7
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVPluck: played on its own there, here through SuperDirt
var voice = \SVPluck.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
