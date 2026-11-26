// synths/sdgcollide.scd - a struck, bowed or blown object, modelled after Ableton's Collision: a
// mallet and a noise exciter play one or two resonators - beam, marimba bar, string, membrane,
// plate, pipe or tube - in series (a bar over its tube) or side by side.
//
// requires: SVCollide (sc-synth-voices)
//
// parameters:
//   sdgmallet  0 to 4               how hard the mallet strikes: 1 as made, 0 not at all
//   sdgstiff   0 to 1               the mallet: 0 soft felt, a long dull impact; 1 hard, short and bright
//   sdgclick   0 to 1               the strike's own noise, a felt mallet's chiff
//   sdgbreath  0 to 4               the noise exciter: bowing, blowing, rubbing, held as long as the note; 0 none
//   sdgcolor   0 to 1               the noise exciter's band, dark to bright
//   sdgq       0 to 1               how narrow that band is
//   sdgatk     0 to 4 s             the noise exciter's attack
//   sdgrel     0 to 4 s             its release, inside the note
//   sdgtype    0 to 6               the object: 0 beam, 1 marimba bar, 2 string, 3 membrane, 4 plate, 5 pipe, 6 tube
//   sdgdecay   0.05 to 20 s         how long it rings, its lowest mode to -60 dB
//   sdgmetal   0 to 1               the material: 0 wood, the highs die first; 1 metal or glass, they ring on
//   sdgbright  0 to 1               how loud the upper modes are
//   sdginharm  -1 to 1              the modes squeezed (below 0) or stretched (above)
//   sdgpos     0 to 1               where it is hit: 0 the centre, odd modes only; 1 the edge, all of them
//   sdgwidth   0 to 1               stereo width: the modes heard from two places
//   sdgtype2   0 to 6               the second object, the same seven
//   sdgtune2   -24 to 24 semitones  the second object's pitch against the note
//   sdgdecay2  0.05 to 20 s         how long the second rings
//   sdgmetal2  0 to 1               the second's material
//   sdgmix2    0 to 1               how loud the second object is, 0 not at all
//   sdgcouple  0 to 1               0 both objects struck side by side, 1 the first rings into the second (a bar over its tube)
//
// presets, by n: 0 marimba, 1 vibraphone, 2 glass, 3 bell, 4 kalimba, 5 steel drum, 6 bowed bar,
// 7 blown pipe, 8 plucked string, 9 membrane. n picks one, note plays the pitch. The struck ones
// ring out past the step, as a marimba does (legato or sustain shorten them); the bowed bar and
// the blown pipe last as long as the note.
//
//   d1 $ n "0" # s "sdgcollide" # note "c a f e"
//   d1 $ s "sdgcollide:1" # note "<c'maj7 a'min7>" # legato 2
//   d1 $ s "sdgcollide:7" # note "c4 g4" # legato 1 # pF "sdgcolor" (range 0.2 0.7 sine)
//   d1 $ s "sdgcollide" # note "0 7 12" # pF "sdgtype" "<0 1 3 4>" # pF "sdgmetal" 0.9
(
// the sound lives in sc-synth-voices, as SVCollide: played on its own there, here through SuperDirt
var voice = \SVCollide.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
