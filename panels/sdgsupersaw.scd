// panels/sdgsupersaw.scd - what the supersaw's window shows (SynthVoiceWindow). One Event:
// the display's panes, four macros, the knobs in cards. Values are the def's controls.
(
var fall = { |decay| { |t| exp(t.neg * 6.9 / decay.max(0.001)) } };
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var hz = { |f| SynthVoicePanes.format(f, "Hz") ++ if(f < 16000) { " · " ++ SynthVoicePanes.noteName(f) } { "" } };
var offsets = #[-0.11002313, -0.06288439, -0.01952356, 0, 0.01991221, 0.06216538, 0.10745242];
(
	colour: \coral, key: 4,
	hint: "detune - a squared curve: the first half of the knob is the fine half, where trance lives",
	panes: [
		(type: \voices, w: 0.95, range: 120,
			voices: { |p| offsets.collect { |o, i| (ct: 1200 * log2(1 + (o * p[\sdgdetune])), level: if(i == 3) { 1 - (p[\sdgmix] * 0.5) } { p[\sdgmix] }, main: i == 3) } },
			stereo: { |p| 7.collect { |i| ((i / 6 * 2) - 1) * p[\sdgwidth] } },
			readout: { |p| "±% ct · sides %".format((1200 * log2(1 + (0.10745242 * p[\sdgdetune]))).round.asInteger, pct.(p[\sdgmix])) }),
		(type: \filter, w: 1.15, cut: { |p| p[\sdgcut] }, q: { |p| p[\sdgq] }, fund: 261.63,
			open: { |p| if(p[\sdgenv] > 0.01) { p[\sdgcut] * (2 ** (p[\sdgenv] * 6)) } },
			readout: { |p| "% · res % · keytrack %".format(hz.(p[\sdgcut]), pct.(p[\sdgq]), pct.(p[\sdgkey])) }),
		(type: \env, w: 0.8, title: "note", len: { |p| p[\sustain] * 1.1 },
			readout: { |p| "release curve %".format(p[\sdgcurve].round(0.1)) },
			curves: { |p| [
				(func: { |t| var sus = p[\sustain], a = p[\sdgatk].max(0.001), r = p[\sdgrel].max(0.005), fit = (sus / (a + r)).min(1);
					if(t < (a * fit)) { t / (a * fit) } { if(t < (sus - (r * fit))) { 1 } { ((sus - t) / (r * fit)).clip(0, 1) ** (1 + (p[\sdgcurve].abs / 2)) } } }, label: "level"),
				(func: { |t| p[\sdgenv] * fall.(p[\sdgdecay]).(t) }, label: "filter")] })
	],
	macros: [
		(name: "brightness", text: "cutoff and env", targets: [[\sdgcut, 0.35], [\sdgenv, 0.3]]),
		(name: "timbre", text: "detune and sides", targets: [[\sdgdetune, 0.4], [\sdgmix, 0.3]]),
		(name: "time", text: "attack, release, decay", targets: [[\sdgatk, 0.4], [\sdgrel, 0.45], [\sdgdecay, 0.35]]),
		(name: "movement", text: "the saws drift", targets: [[\sdgdrift, 0.8], [\sdgwidth, 0.2]])
	],
	cards: [
		(title: "saws", coloured: true, knobs: [
			(key: \sdgdetune, label: "detune", size: \big, spec: ControlSpec(0, 1, \amp), box: \pct, sub: "fine half first"),
			(key: \sdgmix, label: "sides", spec: ControlSpec(0, 1), box: \pct, sub: "centre ↔ sides"),
			(key: \sdgwidth, label: "width", spec: ControlSpec(0, 1), box: \pct, sub: "mono ↔ wide"),
			(key: \sdgdrift, label: "drift", spec: ControlSpec(0, 1), box: \pct, sub: "slow wander")]),
		(title: "filter", coloured: true, knobs: [
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 7000, "Hz"), sub: "Hz and its note"),
			(key: \sdgq, label: "res", spec: ControlSpec(0, 1), box: \pct),
			(key: \sdgenv, label: "env", spec: ControlSpec(0, 1), box: \pct, sub: "up to 6 oct"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 2, \exp, 0, 0.3, "s"), sub: "env closes"),
			(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5")]),
		(title: "amp", knobs: [
			(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 4, \exp, 0, 0.005, "s")),
			(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 4, \exp, 0, 0.05, "s")),
			(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -2), sub: "0 straight"),
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "0 clean, 30 % as made")])
	]
)
)
