// panels/sdgpad.scd - what the pad's window shows (SynthVoiceWindow): two saws and a pulse
// per side, drifting, under a low pass that moves slowly, each ear on its own phase.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var hz = { |f| SynthVoicePanes.format(f, "Hz") ++ if(f < 16000) { " · " ++ SynthVoicePanes.noteName(f) } { "" } };
var seg = { |a, b, x, c| if(c.abs < 0.001) { a + ((b - a) * x) } { a + ((b - a) * ((1 - exp(c * x)) / (1 - exp(c)))) } };
var held = { |p| { |t| var sus = p[\sustain], a = p[\sdgatk].max(0.001), r = p[\sdgrel].max(0.005), fit = (sus / (a + r)).min(1), c = p[\sdgcurve];
	if(t < (a * fit)) { seg.(0, 1, t / (a * fit), c.neg) } { if(t < (sus - (r * fit))) { 1 } { seg.(1, 0, ((t - (sus - (r * fit))) / (r * fit)).clip(0, 1), c) } } } };
(
	colour: \coral, key: 4,
	hint: "cutoff and move - the low pass swings either way around cutoff at rate, each ear on its own phase",
	panes: [
		(type: \voices, w: 0.8, title: "oscillators", range: 40,
			voices: { |p| var d = p[\sdgdetune];
				[(ct: -30 * d, level: 0.7, label: "L"), (ct: -15 * d, level: 0.7, label: "R"), (ct: 0, level: 0.45, shape: \square, main: true, label: "pulse"),
					(ct: 15 * d, level: 0.7, label: "L"), (ct: 30 * d, level: 0.7, label: "R")] },
			stereo: { |p| [-1, 1, 0, -1, 1] * 0.85 },
			readout: { |p| "±% ct · drift ±% ct".format((30 * p[\sdgdetune]).round.asInteger, (8 * p[\sdgdetune]).round.asInteger) }),
		(type: \filter, w: 1.15, title: "filter, moving", cut: { |p| p[\sdgcut] }, q: { |p| p[\sdgq] }, fund: 329.63,
			move: { |p| if(p[\sdgmove] > 0.01) { p[\sdgmove] } },
			readout: { |p| "% · ±% oct every % · res %".format(hz.(p[\sdgcut]), p[\sdgmove].round(0.1),
				SynthVoicePanes.format(1 / p[\sdgrate].max(0.001), "s"), pct.(p[\sdgq])) }),
		(type: \env, w: 0.8, title: "note", len: { |p| p[\sustain] * 1.1 },
			curves: { |p| var lvl = held.(p); [(func: lvl, label: "level"), (func: { |t| if(t < p[\sustain]) { (lvl.(t) * 0.5) + 0.5 } { 0 } }, label: "cutoff x")] },
			readout: { |p| "in % · out % · curve %".format(SynthVoicePanes.format(p[\sdgatk], "s"), SynthVoicePanes.format(p[\sdgrel], "s"), p[\sdgcurve].round(0.1)) })
	],
	macros: [
		(name: "brightness", text: "cutoff and res", targets: [[\sdgcut, 0.4], [\sdgq, 0.2]]),
		(name: "timbre", text: "drift apart, drive", targets: [[\sdgdetune, 0.4], [\sdgdrive, 0.3]]),
		(name: "time", text: "slower in and out", targets: [[\sdgatk, 0.4], [\sdgrel, 0.45]]),
		(name: "movement", text: "the filter swings wider", targets: [[\sdgmove, 0.45], [\sdgrate, 0.25]])
	],
	cards: [
		(title: "osc", coloured: true, knobs: [
			(key: \sdgdetune, label: "drift", size: \big, spec: ControlSpec(0, 1, \amp), box: \pct, sub: "never still")]),
		(title: "filter", coloured: true, knobs: [
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 1400, "Hz"), sub: "Hz and its note"),
			(key: \sdgq, label: "res", spec: ControlSpec(0, 1), box: \pct),
			(key: \sdgmove, label: "move", spec: ControlSpec(0, 3, \amp, 0, 0.5, "oct"), sub: "either way"),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.01, 2, \exp, 0, 0.15, "Hz"), sub: "how fast"),
			(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5")]),
		(title: "amp", knobs: [
			(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 8, \exp, 0, 0.6, "s")),
			(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 8, \exp, 0, 0.8, "s")),
			(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -2), sub: "0 straight"),
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "30 % as made")])
	]
)
)
