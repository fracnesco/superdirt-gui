// modules/sdgunison.scd - one note becomes many, a few cents apart: a supersaw from any sound.
//
// category: modulation
//
// six copies of the event's sound, each held at its own pitch for the whole
// note, at the spacing Roland's JP-8000 used for its supersaw, three to each
// side so the sound keeps its place and widens. the copies come from a delay
// that changes at a steady rate, so nothing is cut into grains; they come in
// 15 ms after the note, like an ensemble. sdgunison is the mix: 0 dry, 1 the
// copies loudest. sdgunisonmode 1 is a string ensemble instead: three copies
// a side, swept by a slow and a fast wave (the Solina's chorus).
//
// parameters:
//   sdgunison        0 to 1          how much of the copies against the note
//   sdgunisondetune  0 to 50 cents   how far the outer copy is from the note
//   sdgunisonmode    0 or 1          0 spread, held pitches; 1 ensemble, moving
//   sdgunisonrate    0.05 to 3 Hz    the ensemble's slow sweep
//
//   d1 $ note "c'maj7 a'min7" # s "sdgpad" # legato 1 # pF "sdgunison" 0.6
//   d1 $ s "arpy*8" # n (irand 8) # pF "sdgunison" 0.7 # pF "sdgunisondetune" 25
//   d1 $ note "<c'min9 f'min9>" # s "sdgstrings" # legato 1 # pF "sdgunison" 0.5 # pF "sdgunisonmode" 1
(
var numChannels = ~dirt.numChannels;
var window = 0.03;	// the tape heads' window: a copy is read 0 to 30 ms late
// Szabo's JP-8000 offsets / 0.110 (the outer one is the given cents), left and right
var sides = [[-1, -0.177, 0.565], [-0.571, 0.181, 0.977]];

~dirt.addModule('sdgunison', { |dirtEvent|
	var mode = (~sdgunisonmode ? 0).asInteger.clip(0, 1);
	var dry = ~sustain;
	~sustain = ~sustain + [window, 0.012][mode] + 0.005;	// read later by dirt_gate: the late copies still play
	dirtEvent.sendSynth("sdgunison_" ++ mode ++ "_" ++ numChannels, [
		sdgunison: ~sdgunison, sdgunisondetune: ~sdgunisondetune ? 15, sdgunisonrate: ~sdgunisonrate ? 0.6,
		sdgdrylen: dry, out: ~out
	])
}, { ~sdgunison.notNil });

// one def per mode: sdgunison_<mode>_<channels>, 0 spread, 1 ensemble
2.do { |mode|
	SynthDef("sdgunison_" ++ mode ++ "_" ++ numChannels, { |out, sdgdrylen = 1, sdgunison = 0.5,
		sdgunisondetune = 15, sdgunisonrate = 0.6|
		var sig = In.ar(out, numChannels)
			// a sample would start again once its own length is over (the gate now lives longer): stop it there
			* EnvGen.ar(Env([1, 1, 0], [(sdgdrylen - 0.004).max(0), 0.003]));
		var m = sdgunison.clip(0, 1), cents = sdgunisondetune.clip(0, 50);
		var chans = sig.asArray;
		var wet = chans.collect { |ch, i|
			if(mode == 0) {
				// a delay that changes at a steady rate holds a pitch (Doppler: ratio = 1 - dD/dt); two heads
				// half a turn apart, each silent where its delay jumps, starting near the middle of the window
				sides.wrapAt(i).collect { |o|
					var r = (o * cents * 0.01).midiratio;
					var p = (Sweep.ar(0, ((1 - r).abs / window).max(1e-6)) + Rand(0.42, 0.58)).wrap(0, 1);
					var q = (p + 0.5).wrap(0, 1);
					var da = if(o < 0) { p * window } { (1 - p) * window };	// flat: growing; sharp: shrinking
					var db = if(o < 0) { q * window } { (1 - q) * window };
					(DelayC.ar(ch, window + 0.001, da) * (p * pi).sin.squared)
					+ (DelayC.ar(ch, window + 0.001, db) * (q * pi).sin.squared)
				}.sum / 3.sqrt
			} {
				// three swept delays a side, 120 degrees apart, the right 60 degrees on: peak deviation 2 pi f A
				var slow = sdgunisonrate.clip(0.05, 3), dev = cents * 0.000578;
				3.collect { |k|
					var ph = (k * 2pi / 3) + (i * pi / 3);
					DelayC.ar(ch, 0.012, 0.006
						+ ((dev / (2pi * slow)).min(0.004) * SinOsc.ar(slow, ph))
						+ ((dev * 0.3 / (2pi * slow * 10)).min(0.0005) * SinOsc.ar(slow * 10, ph)))
				}.sum / 3.sqrt
			}
		};
		// Szabo's mix shape, exactly dry at 0; the copies x 1.4 (the lab: sdgunison 0.5 had a median of -0.8 LU at 1,
		// +0.8 at 1.6); a low bass gains more (about +3 LU at 55 Hz: its copies beat slower than the note lasts, so they add in phase)
		var centre = 1 - (0.45 * m), side = ((1.25 * m) - (0.7 * m.squared)) * 1.4;
		ReplaceOut.ar(out, (((chans * centre) + (wet * side)) * 0.5).softclip * 2);
	}).add
};
)
