// panels/sdgacid.scd - what the 303-like bass's window shows (SynthVoiceWindow): one
// oscillator, a resonant low pass that each note opens, accent and slide.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var hz = { |f| SynthVoicePanes.format(f, "Hz") ++ if(f < 16000) { " · " ++ SynthVoicePanes.noteName(f) } { "" } };
// SuperCollider's envelope curve c from 1 to 0, x 0..1
var fallc = { |x, c| if(c.abs < 0.001) { 1 - x } { 1 - ((1 - exp(c * x)) / (1 - exp(c))) } };
var opens = { |p| (p[\sdgcut] * (2 ** ((p[\sdgenv] + (p[\sdgaccent] * 0.4)) * 6))).min(18000) };
var dec = { |p| p[\sdgdecay] * (1 - (p[\sdgaccent] * 0.5)) };
(
	colour: \rose, key: -12,
	hint: "cutoff and res - the 303's pair: the envelope opens the filter on each note, accent opens it further and shortens it",
	panes: [
		(type: \wave, w: 0.6, title: "oscillator", func: { |ph, p| blend((ph * 2) - 1, if(ph < 0.5) { 1 } { -1 }, p[\sdgwave]) },
			ref: { |ph| (ph * 2) - 1 }, refLabel: "saw", label: "the blend",
			readout: { |p| "% saw · % square".format(pct.(1 - p[\sdgwave]), pct.(p[\sdgwave])) }),
		(type: \filter, w: 1.2, title: "filter", cut: { |p| p[\sdgcut] }, q: { |p| p[\sdgq] }, fund: 130.81,
			open: { |p| if((p[\sdgenv] + p[\sdgaccent]) > 0.01) { opens.(p) } }, openLabel: "each note",
			readout: { |p| "% → % · res %".format(hz.(p[\sdgcut]), SynthVoicePanes.format(opens.(p), "Hz"), pct.(p[\sdgq])) }),
		(type: \env, w: 0.85, title: "the note", len: { |p| (dec.(p) * 4).max(0.1).min(p[\sustain] * 1.1) },
			curves: { |p| var sus = p[\sustain], d = dec.(p).max(0.001);
				[(func: { |t| if(t < 0.002) { t / 0.002 } { if(t < (sus - 0.01)) { 1 } { ((sus - t) / 0.01).clip(0, 1) } } }, label: "level"),
				(func: { |t| ((p[\sdgenv] + (p[\sdgaccent] * 0.4)).min(1)) * if(t < d) { fallc.(t / d, p[\sdgcurve]) } { 0 } }, label: "filter")] },
			readout: { |p| "filter back in % · curve %".format(SynthVoicePanes.format(dec.(p), "s"), p[\sdgcurve].round(0.1)) }),
		(type: \pitch, w: 0.75, title: "slide", len: { |p| (p[\sdgglide] * 1.6).max(0.1) },
			func: { |t, p| if(t < p[\sdgglide]) { p[\sdgslide] * (1 - (t / p[\sdgglide].max(0.001))) } { 0 } },
			// without a slide, a dashed one from an octave down shows what the glide time does
			more: [{ |t, p| if(p[\sdgslide].abs < 0.05) { if(t < p[\sdgglide]) { -12 * (1 - (t / p[\sdgglide].max(0.001))) } { 0 } } { 0 } }],
			range: { |p| var m = if(p[\sdgslide].abs < 0.05) { 12 } { p[\sdgslide].abs.max(2) } + 1; [m.neg, m] },
			readout: { |p| if(p[\sdgslide].abs < 0.05) { "no slide · dashed: -12 st home in %".format(SynthVoicePanes.format(p[\sdgglide], "s")) } {
				"from % st, home in %".format(p[\sdgslide].round(0.1), SynthVoicePanes.format(p[\sdgglide], "s")) } })
	],
	macros: [
		(name: "brightness", text: "cutoff and env", targets: [[\sdgcut, 0.35], [\sdgenv, 0.3]]),
		(name: "timbre", text: "squelch: res and drive", targets: [[\sdgq, 0.35], [\sdgdrive, 0.3]]),
		(name: "time", text: "the filter's decay", targets: [[\sdgdecay, 0.45], [\sdgcurve, 0.2]]),
		(name: "movement", text: "accent and a longer glide", targets: [[\sdgaccent, 0.45], [\sdgglide, 0.3]])
	],
	cards: [
		(title: "osc", knobs: [
			(key: \sdgwave, label: "wave", spec: ControlSpec(0, 1), box: \pct, sub: "saw ↔ square")]),
		(title: "filter", coloured: true, knobs: [
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 300, "Hz"), sub: "env closed"),
			(key: \sdgq, label: "res", size: \big, spec: ControlSpec(0, 1), box: \pct, sub: "squelch near 1"),
			(key: \sdgenv, label: "env", spec: ControlSpec(0, 1), box: \pct, sub: "up to 6 oct"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 2, \exp, 0, 0.15, "s"), sub: "env closes")]),
		(title: "bite", knobs: [
			(key: \sdgaccent, label: "accent", spec: ControlSpec(0, 1), box: \pct, sub: "louder, brighter"),
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "50 % as made")]),
		(title: "slide", knobs: [
			(key: \sdgslide, label: "slide", spec: ControlSpec(-24, 24, \lin, 0, 0, "st"), sub: "starts this far"),
			(key: \sdgglide, label: "glide", spec: ControlSpec(0.01, 1, \exp, 0, 0.06, "s"), sub: "home in")])
	],
	fold: (title: "more", knobs: [
		(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5"),
		(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -4), sub: "filter env, 0 straight")])
)
)
