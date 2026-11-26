// synths/sdgsub.scd - a sub bass: a sine, a quick drop in pitch to give it a
// front, and drive for the harmonics that let small speakers hear it.
//
// requires: SVSub (sc-synth-voices)
//
// parameters:
//   sdgpunch  0 to 24 semitones  how far above the note it starts
//   sdgdecay  0.01 to 0.5 s      how fast it falls to the note
//   sdgdrive  0 to 1             saturation, 0 a clean sine, 1 nearly a square
//   sdgupper  0 to 1             a sine an octave up, under the drive: small speakers hear it
//   sdgtone   100 to 8000 Hz     the low pass after the drive, 1500 as made
//   sdgatk    0.001 to 2 s       attack, 2 ms as made
//   sdgrel    0.005 to 4 s       release, 20 ms as made (the note's sustain still ends it)
//
// presets, by n: 0 sub, 1 clean sine, 2 808 bass, 3 punchy, 4 dirty, 5 square, 6 slow
// drop, 7 click, 8 warm, 9 dive. a pattern's n picks one of them and note plays the
// pitch: s "sdgsub:1" # note "0 7".
//
//   d1 $ note "a2 ~ a2 c3" # s "sdgsub" # legato 0.9
//   d1 $ note "e2*2" # s "sdgsub" # legato 1 # pF "sdgpunch" 24 # pF "sdgdrive" 0.5
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
// the sound lives in sc-synth-voices, as SVSub: played on its own there, here through SuperDirt
var voice = \SVSub.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0)
};
)
