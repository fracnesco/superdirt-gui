// modules/sdgscoop.scd - the note bends into its pitch, and can fall off (or rise) at its end.
//
// category: pitch
//
// brass and singers rarely hit a note dead on: they scoop up into it, and let
// it fall at the end of a phrase. each event starts sdgscoop semitones away
// and lands on its note in sdgscooptime; its last sdgscoopfalltime seconds
// bend sdgscoopfall semitones down (a fall) or up (a doit). a pattern of
// scoops is a slide: sdgscoop "0 -5 0 7" glides into each note from that far.
// a delay that changes speed does it, so any sound bends, a sample too; the
// price is time: a scoop from below makes the note a few ms late, a big one
// tens of ms. for a fall alone, give sdgscoop 0. a deep fall must be short:
// -12 st up to about 1.4 s, -24 st up to about 0.4 s; longer, it is made
// shallower to fit.
//
// parameters:
//   sdgscoop          -24 to 24 st    where the note starts, below if negative
//   sdgscooptime      0.005 to 1 s    how long it takes to land
//   sdgscoopfall      -24 to 12 st    where it ends: down a fall, up a doit
//   sdgscoopfalltime  0.01 to 2 s     how much of the end bends
//
//   d1 $ note "c4 ~ eb4 g4" # s "sdglead" # legato 1 # pF "sdgscoop" (-3) # pF "sdgscooptime" 0.07
//   d1 $ s "pad" # legato 1 # pF "sdgscoop" 0 # pF "sdgscoopfall" (-12) # pF "sdgscoopfalltime" 0.4
//   d1 $ note "a2 a2 c3 e3" # s "sdgsub" # legato 1 # pF "sdgscoop" "0 0 -3 -4" # pF "sdgscooptime" 0.06
(
var numChannels = ~dirt.numChannels;
var maxDelay = 0.5;
// the pitch in semitones over the note: from s0 onto the note in t0, held, then to s1 in the last t1
var shape = { |s0, t0, s1, t1, len| Env([s0, 0, 0, s1], [t0, (len - t0 - t1).max(0), t1], [-3, 0, 3]) };

~dirt.addModule('sdgscoop', { |dirtEvent|
	var dry = ~sustain.max(0.01);
	var s0 = (~sdgscoop ? -2).clip(-24, 24), s1 = (~sdgscoopfall ? 0).clip(-24, 12);
	var t0 = (~sdgscooptime ? 0.08).clip(0.005, 1), t1 = (~sdgscoopfalltime ? 0.15).clip(0.01, 2);
	// a short note: the times shrink together; the fall's time counts only when there is a fall
	var fit = (dry / (t0 + if(s1 != 0) { t1 } { 0 })).min(1), lead, endD, tail, tries = 0, ok = false;
	t0 = t0 * fit; t1 = t1 * fit;
	// the delay is the integral of (1 - ratio): a pitch above the note needs a lead (a delay cannot read
	// the future). the delay must stay under half a second; if not, both bends get shallower
	while { ok.not and: { tries < 10 } } {
		var env = shape.(s0, t0, s1, t1, dry), hold = (dry - t0 - t1).max(0), a0, acc, lo, hi;
		// the sum of 1 - ratio over one bend, in 100 steps of its own (a sum over the whole note in fixed
		// steps missed a 5 ms scoop on a 2 s note: the review's fine integral). between the bends the ratio
		// is 1 and the delay holds; within one it moves one way, so its extremes are at the bends' ends
		var bend = { |from, len| var h = len / 100, a = 0;
			if(len > 0) { 100.do { |i| a = a + ((1 - env.at(from + ((i + 0.5) * h)).midiratio) * h) } }; a };
		a0 = bend.(0, t0); acc = a0 + bend.(t0 + hold, t1);
		lo = [0, a0, acc].minItem; hi = [0, a0, acc].maxItem;
		lead = lo.neg; endD = lead + acc; tail = endD.max(0) / s1.midiratio;
		// the most delay during the note, and the delay when the tail ends (it keeps moving at s1 after L)
		ok = ((lead + hi) <= 0.48) and: { tail <= 0.48 };
		if(ok.not) { s0 = s0 * 0.8; s1 = s1 * 0.8; tries = tries + 1 };
	};
	~sustain = dry + tail.min(0.48) + 0.005;	// read later by dirt_gate: what was delayed still plays
	dirtEvent.sendSynth("sdgscoop" ++ numChannels, [
		sdgscoop: s0, sdgscooptime: t0, sdgscoopfall: s1, sdgscoopfalltime: t1,
		sdgscooplead: lead, sdgdrylen: dry, out: ~out
	])
}, { ~sdgscoop.notNil });

SynthDef("sdgscoop" ++ numChannels, { |out, sdgdrylen = 1, sdgscoop = -2, sdgscooptime = 0.08,
	sdgscoopfall = 0, sdgscoopfalltime = 0.15, sdgscooplead = 0|
	var sig = In.ar(out, numChannels)
		// a sample would start again once its own length is over (the gate now lives longer): stop it there
		* EnvGen.ar(Env([1, 1, 0], [(sdgdrylen - 0.004).max(0), 0.003]));
	var ratio = EnvGen.ar(shape.(sdgscoop.clip(-24, 24), sdgscooptime.clip(0.005, 1),
		sdgscoopfall.clip(-24, 12), sdgscoopfalltime.clip(0.01, 2), sdgdrylen.max(0.01))).midiratio;
	// read at ratio: the delay grows by 1 - ratio every second, from the lead
	var delay = (sdgscooplead.clip(0, 0.48) + Integrator.ar((1 - ratio) * SampleDur.ir, 1)).clip(0, maxDelay - 0.01);
	ReplaceOut.ar(out, (DelayC.ar(sig, maxDelay, delay) * 0.5).softclip * 2);
}).add;
)
