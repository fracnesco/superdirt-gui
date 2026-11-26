// panels/sdgsine.scd - what the sine's window shows (SynthVoiceWindow). The example synth:
// a driven sine on a percussive envelope, its rise a share of the note.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
// one envelope segment from a to b with SuperCollider's curve c, x 0..1
var seg = { |a, b, x, c| if(c.abs < 0.001) { a + ((b - a) * x) } { a + ((b - a) * ((1 - exp(c * x)) / (1 - exp(c)))) } };
var drive = { |ph, p| var g = 1 + (p[\sdgshape] * 6); (sin(ph * 2pi) * g).tanh / g.tanh };
(
	colour: \coral, key: 0,
	hint: "shape - the sine driven into tanh: odd harmonics come in as it rises",
	panes: [
		(type: \wave, w: 0.8, title: "the sine, driven", func: drive,
			ref: { |ph| sin(ph * 2pi) }, refLabel: "a pure sine", label: "with shape",
			readout: { |p| "drive x%".format((1 + (p[\sdgshape] * 6)).round(0.1)) }),
		(type: \partials, w: 0.9, title: "harmonics", lo: 150, hi: 8000,
			list: { |p| var g = 1 + (p[\sdgshape] * 6);
				6.collect { |n| var h = (2 * n) + 1;
					// odd harmonics of tanh(g sin), read from a 64-point sine transform
					var b = 64.collect { |i| var ph = i / 64; (sin(ph * 2pi) * g).tanh / g.tanh * sin(ph * 2pi * h) }.sum / 32;
					(hz: 261.63 * h, level: b.abs.clip(0, 1) ** 0.5, colour: if(n == 0) { \wave } { \id }, label: if(n == 0) { "the note" } { "x" ++ h }) } },
			readout: { |p| "odd harmonics of c5 · shape %".format(pct.(p[\sdgshape])) }),
		(type: \env, w: 0.8, title: "note", len: { |p| p[\sustain] * 1.05 },
			curves: { |p| var a = p[\sdgatk].clip(0, 0.5), c = p[\sdgcurve], sus = p[\sustain];
				[(func: { |t| var u = t / sus; if(u < a) { seg.(0, 1, u / a.max(1e-4), c) } { if(u < 1) { seg.(1, 0, (u - a) / (1 - a), c) } { 0 } } }, label: "level")] },
			readout: { |p| "rises in % · curve %".format(SynthVoicePanes.format(p[\sdgatk] * p[\sustain], "s"), p[\sdgcurve].round(0.1)) }),
		(type: \pitch, w: 0.75, title: "pitch", len: { |p| p[\sustain] },
			func: { |t, p| var r = (1 + (p[\accelerate] * t / p[\sustain].max(0.01))).max(0.06);
				(12 * log2(r)) + (p[\sdgvib] * sin(2pi * p[\sdgrate] * t)) },
			// while both are off, a dashed preview of a third of a semitone of vibrato at the rate
			more: [{ |t, p| if(p[\sdgvib] < 0.01 and: { p[\accelerate].abs < 0.01 }) { 0.33 * sin(2pi * p[\sdgrate] * t) } { 0 } }],
			range: { |p| var lo = (12 * log2((1 + p[\accelerate]).max(0.06))).min(0) - p[\sdgvib] - 1, hi = (12 * log2((1 + p[\accelerate]).max(0.06))).max(0) + p[\sdgvib] + 1; [lo, hi] },
			readout: { |p| if(p[\sdgvib] < 0.01 and: { p[\accelerate].abs < 0.01 }) { "steady · dashed: vibrato at % Hz".format(p[\sdgrate].round(0.1)) } {
				"glide % st · vibrato ±% st at % Hz".format((12 * log2((1 + p[\accelerate]).max(0.06))).round(0.1), p[\sdgvib].round(0.01), p[\sdgrate].round(0.1)) } })
	],
	macros: [
		(name: "brightness", text: "the drive", targets: [[\sdgshape, 0.5]]),
		(name: "timbre", text: "struck ↔ blown, a little drive", targets: [[\sdgcurve, 0.45], [\sdgshape, 0.2]]),
		(name: "time", text: "a slower rise", targets: [[\sdgatk, 0.45], [\sdgcurve, 0.2]]),
		(name: "movement", text: "vibrato comes in", targets: [[\sdgvib, 0.4], [\sdgrate, 0.25]])
	],
	cards: [
		(title: "tone", coloured: true, knobs: [
			(key: \sdgshape, label: "shape", size: \big, spec: ControlSpec(0, 1), box: \pct, sub: "sine ↔ driven")]),
		(title: "shape in time", coloured: true, knobs: [
			(key: \sdgatk, label: "attack", size: \big, spec: ControlSpec(0, 0.5, \amp, 0, 0.01), box: \pct, sub: "share of the note"),
			(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -4), sub: "-4 a hit, 0 straight")]),
		(title: "pitch", knobs: [
			(key: \sdgvib, label: "vibrato", spec: ControlSpec(0, 1, \amp, 0, 0, "st"), sub: "depth"),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.5, 12, \exp, 0, 5, "Hz")),
			(key: \accelerate, label: "glide", spec: ControlSpec(-1, 1, \lin, 0, 0), sub: "over the note", vary: false)])
	]
)
)
