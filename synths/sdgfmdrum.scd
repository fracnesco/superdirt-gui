// synths/sdgfmdrum.scd - a whole drum kit from one FM voice, the Elektron way
// (Machinedrum EFM, Digitone FM drum, Model:Cycles): a sine carrier with a
// pitch sweep, a modulator with feedback and its own envelope, a noise part
// that can clap, and a click. every knob does something big, so changing one
// per step turns a kick into a tom into a clank.
//
// requires: DMFMDrum (sc-drum-machine)
//
// parameters:
//   sdgfreq    20 to 5000 Hz      its pitch at note 0
//   sdgdecay   0.02 to 3 s        how long the body rings
//   sdgpunch   0 to 48 semitones  how far above its pitch the hit starts
//   sdgbend    0.001 to 1 s       how long that drop takes
//   sdgratio   0.125 to 16 x      the modulator against the carrier: 1 round, 1.41 or 2.76 a knock
//   sdgindex   0 to 25            how hard it modulates at the strike: 1 warm, 4 knock, 10 and up a crash
//   sdgcolor   0 to 1             how long the modulation lasts: 0 only the strike, past 0.5 it colours the tail
//   sdgfb      0 to 1             modulator feedback: brighter up to 0.3, wild, then noise from about 0.9
//   sdgmetal   0 to 1             a second modulator off the harmonic grid, metal and bells
//   sdgsnap    0 to 1             noise against the body, 0 all body, 1 all noise
//   sdgnoise   0.01 to 2 s        how long the noise rings
//   sdgtone    0 to 1             the noise's colour, dark to bright
//   sdgcount   1 to 8             the noise comes as this many bursts, 11 ms apart: a clap
//   sdgclick   0 to 1             the click at the strike
//   sdgdrive   0 to 1             saturation
//   sdglevel   -36 to 6 dB        its level, 0 as measured
//
// presets, by n: 0 FM kick, 1 FM snare, 2 FM tom, 3 FM clap, 4 FM metal, 5 perc (Cycles
// PERC, a struck signpost), 6 FM hat, 7 FM zap, 8 FM rim, 9 FM hard kick. note tunes it
// in semitones from its own pitch; legato or sustain shorten it, like a choke.
//
//   d1 $ s "sdgfmdrum*4"
//   d1 $ s "sdgfmdrum:0 sdgfmdrum:2 sdgfmdrum:1 sdgfmdrum:4" # pF "sdgcolor" "0.1 0.5 0.2 0.9"
//
// examples/tidal/lessons/17-drums-fm.tidal plays it.
(
// the sound lives in sc-drum-machine, as DMFMDrum: played on its own there, here through SuperDirt
var voice = \DMFMDrum.asClass;
voice.dirtDef(~dirt.numChannels).add;
voice.presets.do { |preset, i|
	~dirt.soundLibrary.addSynth(voice.voiceName, voice.dirtPreset(preset), appendToExisting: i > 0, useSynthDefSustain: true)
};
)
