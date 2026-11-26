// panels/sdgsync.scd - what the hard sync lead's window shows (SynthVoiceWindow): the second
// oscillator cut short by the note, its sweep down onto the ratio, the filter.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var noteHz = { |p| 261.6256 * (2 ** ((p[\note] ? 0) / 12)) };
var cutAt = { |p| (p[\sdgcut] * ((noteHz.(p) / 261.6256) ** (p[\sdgkey] ? 0))).clip(30, 18000) };
// Env.perc's fall, curve -4, over the decay
var perc = { |t, d| var u = (t / d.max(0.001)).clip(0, 1); 1 - ((1 - exp(-4 * u)) / (1 - exp(-4))) };
var ratioAt = { |t, p| p[\sdgsync].max(1) + (p[\sdgsweep] * perc.(t, p[\sdgdecay])) };
var drive = { |p| 1.2 * (2 ** (((p[\sdgdrive] ? 0.3) - 0.3) * 10)) };
(
	colour: \coral, key: 9,
	hint: "ratio - where the second oscillator sits against the note; sweep starts it higher and decay brings it down",
	panes: [
		(type: \wave, w: 1.0, title: "hard sync", cycles: 2,
			func: { |ph, p| var g = drive.(p); ((((ph * p[\sdgsync].max(1)) % 1) * 2 - 1) * g).tanh / g.tanh },
			ref: { |ph, p| ((ph * ratioAt.(0, p)) % 1) * 2 - 1 }, refLabel: "as the note starts", label: "settled, driven",
			readout: { |p| "x% → x% · drive %".format(ratioAt.(0, p).round(0.01), p[\sdgsync].max(1).round(0.01), pct.(p[\sdgdrive])) }),
		(type: \pitch, w: 0.9, title: "the second oscillator", len: { |p| (p[\sdgdecay] * 1.4).clip(0.05, 3) },
			func: { |t, p| 12 * log2(ratioAt.(t, p)) },
			range: { |p| [-2, (12 * log2(ratioAt.(0, p))).max(12) * 1.1] },
			readout: { |p| "% st over the note, sweeps down in %".format((12 * log2(p[\sdgsync].max(1))).round(0.1), SynthVoicePanes.format(p[\sdgdecay], "s")) }),
		(type: \filter, cut: cutAt, q: { |p| p[\sdgq] }, fund: noteHz, w: 1.1,
			readout: { |p| "% · res % · keytrack %".format(SynthVoicePanes.format(cutAt.(p), "Hz"), pct.(p[\sdgq]), pct.(p[\sdgkey])) })
	],
	macros: [
		(name: "brightness", text: "cutoff and sweep", targets: [[\sdgcut, 0.35], [\sdgsweep, 0.3]]),
		(name: "timbre", text: "ratio and drive", targets: [[\sdgsync, 0.4], [\sdgdrive, 0.25]]),
		(name: "time", text: "sweep decay and glide", targets: [[\sdgdecay, 0.45], [\sdgglide, 0.3]]),
		(name: "movement", text: "vibrato, deeper and faster", targets: [[\sdgvib, 0.4], [\sdgrate, 0.3]])
	],
	cards: [
		(title: "sync", coloured: true, knobs: [
			(key: \sdgsync, label: "ratio", size: \big, spec: ControlSpec(1, 8, \exp, 0, 1.5, "x"), sub: "of the note"),
			(key: \sdgsweep, label: "sweep", size: \big, spec: ControlSpec(0, 10, \lin, 0, 3, "x"), sub: "starts higher"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 2, \exp, 0, 0.3, "s"), sub: "comes down")]),
		(title: "filter", knobs: [
			(key: \sdgcut, label: "cutoff", spec: ControlSpec(30, 18000, \exp, 0, 7000, "Hz"), sub: "Hz and its note"),
			(key: \sdgq, label: "res", spec: ControlSpec(0, 1), box: \pct),
			(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5"),
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "30 % as made")]),
		(title: "pitch", knobs: [
			(key: \sdgvib, label: "vibrato", spec: ControlSpec(0, 1, \amp, 0, 0, "st"), dec: 2),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.1, 12, \exp, 0, 5.5, "Hz"))])
	],
	fold: (title: "slide", knobs: [
		(key: \sdgslide, label: "slide", spec: ControlSpec(-24, 24, \lin, 0, 0, "st"), sub: "starts away"),
		(key: \sdgglide, label: "glide", spec: ControlSpec(0.01, 1, \exp, 0, 0.06, "s"), sub: "home in")])
)
)
