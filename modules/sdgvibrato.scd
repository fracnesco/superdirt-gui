// modules/sdgvibrato.scd - vibrato that waits: long notes sing, short ones stay straight.
//
// category: modulation
//
// a singer or a violinist starts a note straight and lets the vibrato come in
// if the note is long; the Juno and the Prophet did the same with an LFO
// delay. here each note holds its pitch for sdgvibratodelay seconds, then the
// vibrato grows to its depth in sdgvibratorise, and its speed wanders a little
// (sdgvibratodrift). sixteenths never get there; a held note does. it works on
// any sound, a sample too: the pitch moves through a delay that swings, so a
// deep, slow vibrato makes the note late (35 ms at 2 st and 0.5 Hz; under 1 ms
// at the default). each note of a chord wobbles on its own.
//
// parameters:
//   sdgvibrato       0 to 2 st       how deep, in semitones each way (down exactly, up a little less)
//   sdgvibratorate   0.5 to 12 Hz    how fast
//   sdgvibratodelay  0 to 4 s        how long the note holds straight first
//   sdgvibratorise   0.01 to 4 s     how long it takes to grow
//   sdgvibratodrift  0 to 1          how unevenly the speed wanders
//
//   d1 $ note "e5 ~ ~ g5 a5 ~ ~ ~" # s "sdgsupersaw" # legato 1 # pF "sdgvibrato" 0.4
//   d1 $ note "a4*8 a4" # s "sdgsub" # legato 1 # pF "sdgvibrato" 0.3 # pF "sdgvibratodelay" 0.1
//   d1 $ s "pad" # legato 1 # pF "sdgvibrato" 0.2 # pF "sdgvibratorate" 4 # pF "sdgvibratodelay" 0.5
(
var numChannels = ~dirt.numChannels;

~dirt.addModule('sdgvibrato', { |dirtEvent|
	var dry = ~sustain;
	~sustain = ~sustain + 0.075;	// read later by dirt_gate: the delayed end still plays (up to 2A late)
	dirtEvent.sendSynth("sdgvibrato" ++ numChannels, [
		sdgvibrato: ~sdgvibrato, sdgvibratorate: ~sdgvibratorate ? 5.5,
		sdgvibratodelay: ~sdgvibratodelay ? 0.25, sdgvibratorise: ~sdgvibratorise ? 0.3,
		sdgvibratodrift: ~sdgvibratodrift ? 0.2, sdgdrylen: dry, out: ~out
	])
}, { ~sdgvibrato.notNil });

SynthDef("sdgvibrato" ++ numChannels, { |out, sdgdrylen = 1, sdgvibrato = 0.3, sdgvibratorate = 5.5,
	sdgvibratodelay = 0.25, sdgvibratorise = 0.3, sdgvibratodrift = 0.2|
	var sig = In.ar(out, numChannels)
		// a sample would start again once its own length is over (the gate now lives longer): stop it there
		* EnvGen.ar(Env([1, 1, 0], [(sdgdrylen - 0.004).max(0), 0.003]));
	var rate = sdgvibratorate.clip(0.5, 12);
	// a delay swinging by A at f Hz moves the pitch by 2 pi f A at most: A for the depth asked
	var amp = ((1 - sdgvibrato.clip(0, 2).neg.midiratio) / (2pi * rate)).min(0.035);
	var fade = EnvGen.kr(Env([0, 0, 1], [sdgvibratodelay.clip(0, 4), sdgvibratorise.clip(0.01, 4)], [0, 2]));
	var wob = rate * (1 + (LFNoise2.kr(2) * sdgvibratodrift.clip(0, 1) * 0.15));
	// the centre stays at A while it fades in; a phase of its own per note
	var d = amp * (1 + (SinOsc.ar(wob, Rand(0, 2pi)) * fade));
	ReplaceOut.ar(out, (DelayC.ar(sig, 0.08, d) * 0.5).softclip * 2);	// d swings 0..2A, A <= 35 ms
}).add;
)
