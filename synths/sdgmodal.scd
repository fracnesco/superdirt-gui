// synths/sdgmodal.scd - a struck object, modelled: ten resonant modes hit by a
// mallet (the Machinedrum's PI machines, the Syntakt's). one knob morphs the
// material from a tuned drum through a skin, a marimba bar and a free bar to a
// plate; others choose where it is hit and with what.
//
// requires: DMModal (sc-drum-machine)
//
// parameters:
//   sdgfreq    30 to 4000 Hz      its pitch at note 0
//   sdgdecay   0.05 to 6 s        how long the lowest mode rings; the higher ones die sooner
//   sdgmetal   0 to 1             the material: 0 tuned (tabla), 0.25 skin, 0.5 marimba bar, 0.75 free bar (glass), 1 plate
//   sdgcolor   0 to 1             where it is hit: 0 the centre, round and dull, 1 near the edge, ringing
//   sdgtone    0 to 1             the mallet: 0 soft felt, 1 a hard stick
//   sdgpunch   0 to 24 semitones  a hard hit stretches the skin: the pitch starts this far up
//   sdgbend    0.001 to 1 s       how long it takes to settle
//   sdgsnap    0 to 1             snare wires that rattle as long as the body rings
//   sdglevel   -36 to 6 dB        its level, 0 as measured
//
// presets, by n: 0 drum (a tom-like skin), 1 marimba, 2 glass, 3 metal plate, 4 tabla,
// 5 wood, 6 vibes, 7 kalimba, 8 steel pan, 9 snare drum. note tunes it in semitones
// from its own pitch; legato or sustain shorten it, like a hand on the head.
//
//   d1 $ s "sdgmodal*4" # note "0 5 7 12"
//   d1 $ s "sdgmodal*8" # pF "sdgmetal" (slow 4 saw) # pF "sdgcolor" "0 0.5 1 0.3"
//
// examples/tidal/lessons/17-drums-fm.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMModal: played on its own there, here through SuperDirt
var voice = \DMModal.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
