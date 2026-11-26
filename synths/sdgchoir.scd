// synths/sdgchoir.scd - a choir pad: three slightly different voices through the
// formants of a vowel, with some breath on top.
//
// requires: SVChoir (sc-synth-voices)
//
// parameters:
//   sdgvowel   0 to 4            which vowel, 0 a, 1 e, 2 i, 3 o, 4 u; in between it morphs
//   sdgbreath  0 to 1            how much breath
//   sdgdetune  0 to 1            how far the voices disagree
//   sdgvib     0 to 1 semitones  vibrato depth
//   sdgrate    0.1 to 12 Hz      vibrato speed
//   sdgatk     0 to 4 s          attack
//   sdgrel     0 to 4 s          release
//   sdgcurve   -8 to 8           the release's bend: -2 rounded (as made), 0 straight
//   sdgformant  0.5 to 2 x       moves the three formants: under 1 a bigger, darker singer, over 1 a smaller one
//
// presets, by n: 0 ahh, 1 ooh, 2 eeh, 3 cathedral, 4 whisper, 5 solo voice, 6 big
// chorus, 7 staccato, 8 slow swell, 9 robot. a pattern's n picks one of them and note
// plays the pitch: s "sdgchoir:1" # note "0 7".
//
// attack and release happen inside sustain, shortened together if a note is too
// short for both.
//
//   d1 $ slow 2 $ note "a'min7 f'maj7" # s "sdgchoir" # legato 1
//   d1 $ slow 2 $ note "a'min7" # s "sdgchoir" # legato 1 # pF "sdgvowel" "<0 3 4>"
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVChoir: played on its own there, here through SuperDirt
var voice = \SVChoir.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
