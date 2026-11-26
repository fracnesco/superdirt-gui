// panels/sdgstrings.scd - what the string machine's window shows (SynthVoiceWindow): a saw
// and its octave, three delay lines bending the pitch for the chorus, the slow envelope.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var noteHz = { |p| 261.6256 * (2 ** ((p[\note] ? 0) / 12)) };
var cutAt = { |p| (p[\sdgcut] * ((noteHz.(p) / 261.6256) ** (p[\sdgkey] ? 0))).clip(30, 18000) };
// a delay moving at d s per s plays at 1 - d of the speed: the chorus as pitch, in semitones
var bend = { |t, p, k| var r = p[\sdgrate] ? 1, ph = k * 2pi / 3;
	(p[\sdgchorus] * ((0.002 * 2pi * 0.6 * r * cos((2pi * 0.6 * r * t) + ph)) + (0.0003 * 2pi * 6.3 * r * cos((2pi * 6.3 * r * t) + ph)))).neg * 17.312 };
var depth = { |p| p[\sdgchorus] * ((0.002 * 2pi * 0.6) + (0.0003 * 2pi * 6.3)) * (p[\sdgrate] ? 1) * 1731.2 };
(
	colour: \coral, key: 4,
	hint: "chorus - three delay lines a third of a turn apart, each bending the pitch a little; rate moves them faster",
	panes: [
		(type: \partials, w: 1.1, title: "saw and its octave", lo: 100, hi: 18000,
			list: { |p| var f0 = noteHz.(p); 24.collect { |i| var n = i + 1, f = f0 * n, lev;
				lev = (1 / n) + if(n.even) { p[\sdgbright] * 2 / n } { 0 };
				lev = lev / sqrt(1 + ((f / cutAt.(p)) ** 4)) / sqrt(1 + ((180 / f) ** 4)) / (1 + p[\sdgbright]);
				(hz: f, level: (lev.max(1e-4).ampdb + 48 / 48).clip(0, 1), colour: if(n.even and: { p[\sdgbright] > 0.05 }) { \id } { \wave },
					label: case { n == 1 } { "the note" } { n == 2 and: { p[\sdgbright] > 0.05 } } { "octave" } { nil }) }.reject { |e| e[\level] <= 0.01 } },
			readout: { |p| "octave % · low pass %".format(pct.(p[\sdgbright]), SynthVoicePanes.format(cutAt.(p), "Hz")) }),
		(type: \pitch, w: 1.0, title: "the chorus, three lines", len: 1, zero: "dry",
			func: { |t, p| bend.(t, p, 0) },
			more: [{ |t, p| bend.(t, p, 1) }, { |t, p| bend.(t, p, 2) }],
			range: { |p| var m = (depth.(p) / 100 * 1.2).max(0.1); [m.neg, m] },
			readout: { |p| "±% ct · sweep %".format(depth.(p).round.asInteger, SynthVoicePanes.format(0.6 * (p[\sdgrate] ? 1), "Hz")) }),
		(type: \env, w: 0.8, title: "note", len: { |p| p[\sustain] * 1.1 },
			readout: { |p| "% in, % out · curve %".format(SynthVoicePanes.format(p[\sdgatk], "s"), SynthVoicePanes.format(p[\sdgrel], "s"), p[\sdgcurve].round(0.1)) },
			curves: { |p| [(func: { |t| var sus = p[\sustain], a = p[\sdgatk].max(0.001), r = p[\sdgrel].max(0.005), fit = (sus / (a + r)).min(1), c = p[\sdgcurve].abs / 2;
				if(t < (a * fit)) { (t / (a * fit)) ** (1 / (1 + c)) } { if(t < (sus - (r * fit))) { 1 } { ((sus - t) / (r * fit)).clip(0, 1) ** (1 + c) } } }, label: "level")] })
	],
	macros: [
		(name: "brightness", text: "cutoff and octave", targets: [[\sdgcut, 0.35], [\sdgbright, 0.3]]),
		(name: "timbre", text: "deeper chorus, more octave", targets: [[\sdgchorus, 0.4], [\sdgbright, 0.2]]),
		(name: "time", text: "attack and release", targets: [[\sdgatk, 0.4], [\sdgrel, 0.45]]),
		(name: "movement", text: "the chorus faster, deeper", targets: [[\sdgrate, 0.4], [\sdgchorus, 0.3]])
	],
	cards: [
		(title: "ensemble", coloured: true, knobs: [
			(key: \sdgchorus, label: "chorus", size: \big, spec: ControlSpec(0, 1), box: \pct, sub: "how deep"),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.1, 4, \exp, 0, 1, "x"), sub: "1 as made")]),
		(title: "tone", coloured: true, knobs: [
			(key: \sdgbright, label: "octave", spec: ControlSpec(0, 1), box: \pct, sub: "the saw above"),
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 5000, "Hz"), sub: "Hz and its note"),
			(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5")]),
		(title: "amp", knobs: [
			(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 4, \exp, 0, 0.25, "s")),
			(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 4, \exp, 0, 0.5, "s")),
			(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -2), sub: "0 straight")])
	]
)
)
