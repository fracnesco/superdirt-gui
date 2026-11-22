// modules/sdglpg.scd - a low-pass gate: any held sound becomes a pluck that darkens as it fades.
//
// category: filter
//
// Buchla's 292 drove a filter and a VCA with one vactrol, a lamp shining on a
// photoresistor: struck, it lights at once and fades slowly, slower near the
// top, so the sound gets quieter and darker together, like a struck bar or a
// bongo. here every event strikes it; sdglpgdecay is about how long the pluck
// is heard. a pad or a drone sample becomes a marimba or a kalimba. with
// sdglpgsus the gate settles on a quieter, darker level instead of closing, so
// a pad becomes a pluck that holds. with sdglpgretrig 1 it strikes again on
// every hit it hears inside the event, so a break or a loop is plucked hit by
// hit; notes that run into each other (a legato phrase) are too smooth to strike
// it. a pluck longer than the note is cut with it.
//
// parameters:
//   sdglpg        0 to 1         how much of the gate against the dry sound
//   sdglpgdecay   0.03 to 4 s    about how long the pluck is heard
//   sdglpgres     0 to 1         resonance of the gate's filter
//   sdglpgretrig  0 or 1         1 strikes again on each hit found in the event
//   sdglpgsus     0 to 1         where it settles while the note holds; 0 it dies away
//
//   d1 $ note "c e g b" # s "sdgpad" # legato 1 # pF "sdglpg" 1 # pF "sdglpgdecay" 0.3
//   d1 $ note "a2 [~ a2] c3 e2" # s "sdgreese" # pF "sdglpg" 1 # pF "sdglpgdecay" 0.25 # pF "sdglpgres" 0.6
//   d1 $ note "<c'maj7 a'min7>" # s "sdgpad" # legato 1 # pF "sdglpg" 1 # pF "sdglpgdecay" 0.2 # pF "sdglpgsus" 0.3
//   d1 $ s "breaks125" # legato 1 # pF "sdglpg" 0.8 # pF "sdglpgretrig" 1 # pF "sdglpgdecay" 0.15
(
var numChannels = ~dirt.numChannels;

~dirt.addModule('sdglpg', { |dirtEvent|
	dirtEvent.sendSynth("sdglpg" ++ numChannels, [
		sdglpg: ~sdglpg, sdglpgdecay: ~sdglpgdecay ? 0.4, sdglpgres: ~sdglpgres ? 0.2,
		sdglpgretrig: ~sdglpgretrig ? 0, sdglpgsus: ~sdglpgsus ? 0, out: ~out
	])
}, { ~sdglpg.notNil });

SynthDef("sdglpg" ++ numChannels, { |out, sdglpg = 1, sdglpgdecay = 0.4, sdglpgres = 0.2, sdglpgretrig = 0,
	sdglpgsus = 0|
	var sig = In.ar(out, numChannels);
	var mono = sig.asArray.sum / numChannels;
	// a hit inside the event: the fast follower jumps past twice the slow one. the lab: with 1.6 and a slow
	// release of 0.2 s a held supersaw's beating struck it 8 times in 1.5 s; with 2 and 0.4 s once, and a
	// break still 4 to 6 times
	var fast = Amplitude.ar(mono, 0.0005, 0.03), slow = Amplitude.ar(mono, 0.01, 0.4);
	var again = Trig1.ar((fast > (slow * 2)) * (fast > 0.003), 0.05) * (sdglpgretrig > 0.5);
	var dec = sdglpgdecay.clip(0.03, 4) * 2;	// the gate's length: heard for about half of it
	var sus = sdglpgsus.clip(0, 1);
	// the vactrol: lit in 3 ms, a quick first fall, then the long tail; ends on an exact 0 (no denormals),
	// or on the sustain floor. struck again, it rises from where it is
	var v = sus + ((1 - sus) * EnvGen.ar(Env([0, 1, 0.35, 0], [0.003, dec * 0.15, dec * 0.85], [-2, -3, -4]),
		Impulse.ar(0) + again));
	// Plaits' cutoff law, its floor lowered for basses: 13.9 kHz lit, 450 Hz at 0.35, 40 Hz dark
	var cutoff = (40 + (600 * v) + (13230 * v.pow(4))).min(18000);
	var rq = sdglpgres.clip(0, 1).linexp(0, 1, 1.4, 0.12);
	var wet = RLPF.ar(sig, cutoff, rq.blend(1.4, 1 - v)) * v;	// the resonance falls as it closes
	var a = sdglpg.clip(0, 1);
	wet = (sig * (1 - a).sqrt) + (wet * a.sqrt);
	wet = (wet * 0.5).softclip * 2;
	// held wide open (sdglpgsus 1) the filter rings into denormals when the sound stops dead: flush them
	ReplaceOut.ar(out, wet * (wet.abs > 1e-25));
}).add;
)
