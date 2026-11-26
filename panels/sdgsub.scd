// panels/sdgsub.scd - what the sub bass's window shows (SynthVoiceWindow): a sine that
// drops onto the note, drive and an octave up for the harmonics, a low pass after them.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var noteHz = { |p| 261.6256 * (2 ** ((p[\note] ? 0) / 12)) };
var shape = { |x, p| var k = 1 + (p[\sdgdrive] * 6); (x * k).tanh };
var osc = { |ph, p| sin(ph * 2pi) + (sin(ph * 4pi) * p[\sdgupper] * 0.5) };
// what is left of a harmonic after the 12 dB/oct low pass
var lp = { |f, p| 1 / sqrt(1 + ((f / p[\sdgtone]) ** 4)) };
(
	colour: \rose, key: -12,
	hint: "punch - how far above the note it starts; the drop is a straight line in semitones, over the drop time",
	panes: [
		(type: \pitch, w: 0.85, title: "the front", len: { |p| (p[\sdgdecay] * 2.5).clip(0.05, 1.25) },
			func: { |t, p| p[\sdgpunch] * (1 - (t / p[\sdgdecay].max(0.001))).max(0) },
			range: { |p| [-2, (p[\sdgpunch] * 1.15).max(6)] },
			readout: { |p| "starts % st up, on the note in %".format(p[\sdgpunch].round(0.1), SynthVoicePanes.format(p[\sdgdecay], "s")) }),
		(type: \wave, w: 0.7, title: "the wave", func: { |ph, p| shape.(osc.(ph, p), p) / shape.(1 + (p[\sdgupper] * 0.5), p).max(0.01) },
			ref: { |ph| sin(ph * 2pi) }, refLabel: "a clean sine", label: "driven, octave up",
			readout: { |p| "drive % · octave up %".format(pct.(p[\sdgdrive]), pct.(p[\sdgupper])) }),
		(type: \partials, w: 1.0, title: "what small speakers hear", lo: 30, hi: 12000,
			list: { |p| var f0 = noteHz.(p); 10.collect { |i| var n = i + 1, lev;
				lev = case { n == 1 } { 1 } { n == 2 } { p[\sdgupper] * 0.5 } { n.odd } { p[\sdgdrive] * 1.3 / n } { p[\sdgupper] * p[\sdgdrive] * 0.6 / n };
				(hz: f0 * n, level: ((lev * lp.(f0 * n, p)).max(1e-4).ampdb + 48 / 48).clip(0, 1), colour: if(n == 1) { \wave } { \id }, label: if(n == 1) { "the note" } { if(n == 2 and: { p[\sdgupper] > 0.05 }) { "octave" } }) }.reject { |e| e[\level] <= 0.01 } },
			readout: { |p| "harmonics in dB · low pass at %".format(SynthVoicePanes.format(p[\sdgtone], "Hz")) }),
		(type: \env, w: 0.7, title: "note", len: { |p| p[\sustain] * 1.1 },
			curves: { |p| [(func: { |t| var sus = p[\sustain], a = p[\sdgatk].max(0.001), r = p[\sdgrel].max(0.005);
				case { t < a } { t / a } { t < (sus - r).max(a) } { 1 } { ((sus - t) / r).clip(0, 1) } }, label: "level")] },
			readout: { |p| "% in, % out".format(SynthVoicePanes.format(p[\sdgatk], "s"), SynthVoicePanes.format(p[\sdgrel], "s")) })
	],
	macros: [
		(name: "brightness", text: "drive and the low pass", targets: [[\sdgdrive, 0.3], [\sdgtone, 0.4]]),
		(name: "timbre", text: "octave up, a little drive", targets: [[\sdgupper, 0.45], [\sdgdrive, 0.2]]),
		(name: "time", text: "attack and release", targets: [[\sdgatk, 0.3], [\sdgrel, 0.45]]),
		(name: "movement", text: "how far and slow it drops", targets: [[\sdgpunch, 0.35], [\sdgdecay, 0.45]])
	],
	cards: [
		(title: "front", coloured: true, knobs: [
			(key: \sdgpunch, label: "punch", size: \big, spec: ControlSpec(0, 24, \lin, 0, 7, "st"), sub: "starts above"),
			(key: \sdgdecay, label: "drop", spec: ControlSpec(0.01, 0.5, \exp, 0, 0.04, "s"), sub: "onto the note")]),
		(title: "body", coloured: true, knobs: [
			(key: \sdgdrive, label: "drive", size: \big, spec: ControlSpec(0, 1), box: \pct, sub: "sine ↔ square"),
			(key: \sdgupper, label: "octave", spec: ControlSpec(0, 1), box: \pct, sub: "a sine above"),
			(key: \sdgtone, label: "tone", spec: ControlSpec(100, 8000, \exp, 0, 1500, "Hz"), sub: "low pass")]),
		(title: "amp", knobs: [
			(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 2, \exp, 0, 0.002, "s")),
			(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 4, \exp, 0, 0.02, "s"), sub: "inside sustain")])
	]
)
)
