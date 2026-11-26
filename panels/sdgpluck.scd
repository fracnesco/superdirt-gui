// panels/sdgpluck.scd - what the plucked string's window shows (SynthVoiceWindow): a burst
// of noise, plucked at a place on the string, ringing in a Karplus-Strong loop.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var fall = { |decay| { |t| exp(t.neg * 6.9 / decay.max(0.001)) } };
var f0 = 261.63, sr = 48000;
var cut = { |p| 800 * (2 ** (p[\sdgbright] * 4.5)) };
// a harmonic's level as plucked: the burst's low pass, the comb of the place
var plucked = { |n, p| var f = f0 * n, lp = 1 / (1 + ((f / cut.(p)) ** 4)).sqrt;
	lp * if(p[\sdgpos] > 0.005) { (sin(pi * n * p[\sdgpos]) * 2).abs.min(1) } { 1 } };
// what the loop's filter leaves of harmonic n against the fundamental after t seconds
var damped = { |n, p, t| var c = p[\sdgdamp].clip(0, 0.99), h = { |k| var w = 2pi * k * f0 / sr; (1 - c) / (1 - (2 * c * cos(w)) + (c * c)).sqrt };
	((h.(n) / h.(1)) ** (f0 * t)) * fall.(p[\sdgdecay]).(t) };
(
	colour: \coral, key: 0,
	hint: "decay and damp - how long the string rings, and how much sooner its highs go than its lows",
	panes: [
		(type: \filter, w: 0.75, title: "the pluck", cut: { |p| cut.(p) }, q: { 0 }, fund: nil, openLabel: "",
			readout: { |p| "a noise burst under % · %".format(SynthVoicePanes.format(cut.(p), "Hz"),
				if(p[\sdgpos] > 0.005) { "plucked at % of the string".format(pct.(p[\sdgpos])) } { "plucked at the end" }) }),
		(type: \partials, w: 1.2, title: "now, and half a second on", lo: 150, hi: 12000,
			list: { |p| 24.collect { |i| var n = i + 1; (hz: f0 * n, level: (plucked.(n, p) / n.sqrt).clip(0, 1) ** 0.6, colour: \wave, width: 4, fade: 0.4) }
				++ 24.collect { |i| var n = i + 1; (hz: f0 * n, level: ((plucked.(n, p) / n.sqrt) * damped.(n, p, 0.5)).clip(0, 1) ** 0.6, width: 1.8) } },
			band: { |p| if(p[\sdgwood] > 0.02) { [150, 520, (p[\sdgwood] * 0.5).clip(0.06, 0.5), "wood"] } },
			readout: { |p| "damp %: the highs go first · c5".format(pct.(p[\sdgdamp])) }),
		(type: \env, w: 0.8, title: "the string", len: { |p| max(p[\sdgdecay], p[\sustain]).min(6) * 1.05 },
			curves: { |p| [(func: { |t| if(t < p[\sustain]) { fall.(p[\sdgdecay]).(t) } { 0 } }, label: "level"),
				(func: fall.(p[\sdgdecay]), label: "with more legato")] },
			readout: { |p| "rings % · this note ends at %".format(SynthVoicePanes.format(p[\sdgdecay], "s"), SynthVoicePanes.format(p[\sustain], "s")) })
	],
	macros: [
		(name: "brightness", text: "harder, livelier", targets: [[\sdgbright, 0.45], [\sdgdamp, -0.35]]),
		(name: "timbre", text: "hollow and woody", targets: [[\sdgpos, 0.4], [\sdgwood, 0.4]]),
		(name: "time", text: "rings longer", targets: [[\sdgdecay, 0.45]]),
		(name: "movement", text: "the string wanders", targets: [[\sdgdrift, 0.5]])
	],
	cards: [
		(title: "string", coloured: true, knobs: [
			(key: \sdgdecay, label: "decay", size: \big, spec: ControlSpec(0.1, 10, \exp, 0, 2.5, "s"), sub: "to -60 dB"),
			(key: \sdgdamp, label: "damp", size: \big, spec: ControlSpec(0, 1), box: \pct, sub: "bright ↔ dull")]),
		(title: "pluck", knobs: [
			(key: \sdgbright, label: "pluck", spec: ControlSpec(0, 1), box: \pct, sub: "soft ↔ hard"),
			(key: \sdgpos, label: "place", spec: ControlSpec(0, 0.5), box: \pct, sub: "end ↔ middle")]),
		(title: "body", knobs: [
			(key: \sdgwood, label: "wood", spec: ControlSpec(0, 1), box: \pct, sub: "low resonances"),
			(key: \sdgdrift, label: "drift", spec: ControlSpec(0, 1), box: \pct, sub: "slow wander")])
	]
)
)
