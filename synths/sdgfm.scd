// synths/sdgfm.scd - two-operator FM: electric piano, bells, metal, all from where
// you put the two numbers. the brightness dies faster than the note.
//
// requires: SVFM (sc-synth-voices)
//
// parameters:
//   sdgratio   0.25 to 16 x  the modulator's pitch against the note: 1 e-piano, 3.5 a bell, 7.1 metal
//   sdgindex   0 to 10       how much it modulates: 0 a sine, 1 warm, 5 and up harsh
//   sdgdecay   0.01 to 4 s   how fast the brightness dies
//   sdgdetune  0 to 1        two carriers apart for a chorus, one each ear
//   sdgfloor   0 to 1        what is left of the index after the decay: 0.1 as made
//   sdgcarrier  0.5 to 2 x   the carrier's own ratio to the note
//   sdgfb      0 to 1        the modulator feeding back on itself: brighter, then rough
//   sdgkeyk    0 to 1        key scaling: high notes get less index, low ones more
//   sdgtone    100 to 20000 Hz  a low pass after it, open at 20 kHz
//   sdgwobble  0 to 1        a slow wobble in the index
//
// expression:
//   vel   sdgindex  x0.4..x1.3
//   acc   sdgindex  x0.8..x1.3
//   art   sdgdecay  x0.35..x2
//   expr  sdgindex  x0.4..x2.2
//
// presets, by n: 0 e-piano, 1 bell, 2 metal, 3 dx bass, 4 marimba, 5 tubular, 6 soft
// flute, 7 harsh lead, 8 clav, 9 chorus keys. a pattern's n picks one of them and note
// plays the pitch: s "sdgfm:1" # note "0 7".
//
//   d1 $ note (arp "up" "a'min7'6") # s "sdgfm" # legato 1
//   d1 $ note "c6 e6 g6" # s "sdgfm" # legato 2 # pF "sdgratio" 3.5 # pF "sdgindex" 3
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVFM: played on its own there, here through SuperDirt
var voice = \SVFM.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
