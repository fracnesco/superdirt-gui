// synths/sdgping.scd - pinged resonant filters: one click rings three tuned
// resonators at once, and their pitch sweeps as they ring. blips, droplets,
// metallic ticks, wood and rubber.
//
// requires: DMPing (sc-drum-machine)
//
// parameters:
//   sdgfreq    40 to 12000 Hz        the main resonator's pitch at note 0
//   sdgdecay   0.005 to 2 s          how long it rings
//   sdgpunch   -24 to 48 semitones   where the pitch starts: above it falls, below it rises (a droplet)
//   sdgbend    0.001 to 1 s          how long the pitch takes to arrive
//   sdgmetal   0 to 1                the other two resonators: 0 harmonic (2, 3), 1 a struck bar (2.76, 5.4)
//   sdgtone    0 to 1                0 a soft mallet and a dark ring, 1 a hard click and bright partials
//   sdgindex   0 to 8                FM on the main resonator: 0 a pure ping, up to a clangy blip
//   sdgratio   0.25 to 8             the FM's modulator, as a ratio of the pitch
//   sdgcolor   0 to 1                rattle: the resonators are hit again and again while they ring
//   sdgclick   0 to 1                a short noisy tick on top
//   sdgfmtime  0.05 to 2             how long the FM's brightness lasts, as a share of the decay
//   sdglevel   -36 to 6 dB           its level, 0 as measured
//
// presets, by n: 0 blip, 1 droplet, 2 metal tick, 3 wood, 4 zap, 5 rubber, 6 sonar,
// 7 laser, 8 bar, 9 glitch rattle. note tunes it in semitones from its own pitch;
// legato or sustain shorten it, like a choke.
//
//   d1 $ s "sdgping*8" # n "<0 2>" # note "0 7 12 3"
//   d1 $ s "sdgping:1(5,8)" # note (range (-5) 12 rand) # pF "sdgdecay" 0.1
//
// examples/tidal/lessons/19-drums-small-machines.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMPing: played on its own there, here through SuperDirt
var voice = \DMPing.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
