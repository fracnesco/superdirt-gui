// synths/sdgslam.scd - a hyper-real kick, the slam: a driven sine that dives a long way
// in pitch, a struck metal clang over it and a gated burst of noise, squashed flat by a
// drive, an eq and a limiter inside the synth. loud at a modest peak, like a mastered hit.
//
// requires: DMSlam (sc-drum-machine)
//
// parameters:
//   sdgfreq      20 to 200 Hz       where the dive lands, before note
//   sdgdecay     0.03 to 3 s        how long the body holds before it is cut
//   sdgpunch     0 to 48 semitones  how far above sdgfreq the dive starts
//   sdgbend      0.005 to 1.5 s     how long the dive takes; long is the swoop
//   sdgclick     0 to 1             a bright tick at the front
//   sdgdrive     0 to 1             how hard the body is driven, 0 a sine to 1 a square
//   sdgwavefold  0 to 1             a folded, metallic copy of the body on top
//   sdgmetal     0 to 1             the clang: louder and longer
//   sdgcolor     0 to 1             the clang's pitch, a low gong to thin steel
//   sdgsnap      0 to 1             the gated noise
//   sdgnoise     0.005 to 1 s       how long the noise gate stays open
//   sdgtone      0 to 1             dark to bright, the eq's top end and the noise
//   sdglevel     -36 to 6 dB        its level after the limiter, 0 as measured
//
// presets, by n: 0 slam, 1 dive, 2 clank, 3 gated, 4 crunch, 5 boom, 6 sub drop,
// 7 industrial, 8 hardstyle, 9 soft thud. note tunes it in semitones; legato or sustain
// shorten it, like a choke. it is louder than its peak suggests: the limiter leaves
// only a few dB between peak and body.
//
//   d1 $ s "sdgslam ~ ~ sdgslam ~ ~ sdgslam ~" # note "-2"
//   d1 $ s "sdgslam:1" # pF "sdgbend" "<0.3 0.8>" # pF "sdgmetal" 0.6
//
// examples/tidal/lessons/18-drums-hyperreal.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMSlam: played on its own there, here through SuperDirt
var voice = \DMSlam.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
