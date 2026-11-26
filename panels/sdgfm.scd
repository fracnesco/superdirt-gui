// panels/sdgfm.scd - what the FM synth's window shows (SynthVoiceWindow). The ratio steps
// through a list (\sdgratio) and a fine knob (\ui_fine) moves off it: derive sends their sum.
(
var fall = { |decay| { |t| exp(t.neg * 6.9 / decay.max(0.001)) } };
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var ratios = [0.5, 1, 1.41, 2, 2.76, 3, 3.5, 4, 5, 6, 7, 7.1, 8];
(
	colour: \aqua, key: 12,
	links: (sdgindex: [\ui_end]),
	hint: "ratio - steps through whole numbers and four chosen inharmonic ones; fine moves off the list",
	derive: { |v| (sdgratio: (v[\sdgratio] ? 1) + (v[\ui_fine] ? 0), sdgfloor: ((v[\ui_end] ? 0.15) / (v[\sdgindex] ? 1.5).max(0.01)).clip(0, 1)) },
	split: { |v| var r = v[\sdgratio] ? 1, near = ratios[ratios.indexIn(r)];
		v[\sdgratio] = near; v[\ui_fine] = r - near; v[\ui_end] = (v[\sdgindex] ? 1.5) * (v[\sdgfloor] ? 0.1) },
	panes: [
		(type: \fm, w: 1.3, title: "two operators", reflect: true, carrier: { |p| p[\sdgcarrier] }, ratio: { |p| p[\sdgratio] + (p[\ui_fine] ? 0) }, index: { |p| p[\sdgindex] },
			extra: { |p| "carrier x% · modulator x%".format(p[\sdgcarrier], (p[\sdgratio] + (p[\ui_fine] ? 0)).round(0.01)) }),
		(type: \env, title: "the modulator", len: 2,
			curves: { |p| [(func: fall.(4), label: "level"),
				(func: { |t| var f = (p[\ui_end] ? 0.15) / p[\sdgindex].max(0.01); f + ((1 - f) * (1 - (t / p[\sdgdecay]).min(1)).squared) }, label: "index")] },
			readout: { |p| "index % → % in %".format(p[\sdgindex].round(0.1), (p[\ui_end] ? 0.15).round(0.01), SynthVoicePanes.format(p[\sdgdecay], "s")) }),
		(type: \curve, w: 0.9, title: "index across the keys", xs: ["c2", "c3", "c4", "c5", "c6", "c7"],
			func: { |u, p| (2 ** (((60 - (36 + (u * 60))) / 12) * p[\sdgkeyk])) / 2.4 }, ref: { 1 / 2.4 }, mark: { 0.4 },
			label: "with key scaling", refLabel: "without", readout: { |p| "% · an octave up: x%".format(pct.(p[\sdgkeyk]), (2 ** p[\sdgkeyk].neg).round(0.01)) })
	],
	macros: [
		(name: "brightness", text: "index and tone", targets: [[\sdgindex, 0.35], [\sdgtone, 0.3]]),
		(name: "timbre", text: "fine ratio and feedback", targets: [[\ui_fine, 0.25], [\sdgfb, 0.4]]),
		(name: "time", text: "brightness decay", targets: [[\sdgdecay, 0.45]]),
		(name: "movement", text: "detune and index wobble", targets: [[\sdgdetune, 0.4], [\sdgwobble, 0.6]])
	],
	cards: [
		(title: "operators", coloured: true, knobs: [
			(key: \sdgcarrier, label: "carrier", switch: ["½", "1", "2"], values: [0.5, 1, 2], sub: "its ratio"),
			(key: \sdgratio, label: "ratio", size: \big, steps: ratios, sub: "a list"),
			(key: \ui_fine, label: "fine", spec: ControlSpec(-0.5, 0.5, \lin, 0, 0), sub: "off the list", text: "moves the ratio off the list, ±0.5")]),
		(title: "brightness", coloured: true, knobs: [
			(key: \sdgindex, label: "index", size: \big, spec: ControlSpec(0.05, 14, \exp, 0, 1.5), floor: "off", sub: "exponential"),
			(key: \ui_end, label: "index end", spec: ControlSpec(0.01, 14, \exp, 0, 0.15), sub: "after the decay", text: "the index the decay falls to"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 4, \exp, 0, 0.4, "s"), sub: "brightness only"),
			(key: \sdgfb, label: "feedback", spec: ControlSpec(0, 1), box: \pct, sub: "brighter, rough")]),
		(title: "touch", knobs: [
			(key: \sdgkeyk, label: "key→index", spec: ControlSpec(0, 1), box: \pct, sub: "high is calmer")]),
		(title: "out", knobs: [
			(key: \sdgdetune, label: "detune", spec: ControlSpec(0, 1, \amp), box: \pct, sub: "two carriers"),
			(key: \sdgwobble, label: "wobble", spec: ControlSpec(0, 1), box: \pct, sub: "slow index"),
			(key: \sdgtone, label: "tone", spec: ControlSpec(100, 20000, \exp, 0, 20000, "Hz"), sub: "open at 20 kHz")])
	]
)
)
