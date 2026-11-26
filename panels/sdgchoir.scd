// panels/sdgchoir.scd - what the choir pad's window shows (SynthVoiceWindow): three
// voices and breath through the three formants of a vowel.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
// the def's formant table (a e i o u), morphed as LinSelectX does, moved by sdgformant
var table = #[[800, 400, 300, 450, 325], [1150, 1700, 1870, 800, 700], [2800, 2600, 3000, 2830, 2530]];
var formants = { |p| var v = p[\sdgvowel].clip(0, 4), i = v.floor.asInteger.min(3), f = v - i;
	table.collect { |row| blend(row[i], row[i + 1], f) * p[\sdgformant] } };
var seg = { |a, b, x, c| if(c.abs < 0.001) { a + ((b - a) * x) } { a + ((b - a) * ((1 - exp(c * x)) / (1 - exp(c)))) } };
var held = { |p| { |t| var sus = p[\sustain], a = p[\sdgatk].max(0.001), r = p[\sdgrel].max(0.005), fit = (sus / (a + r)).min(1), c = p[\sdgcurve];
	if(t < (a * fit)) { seg.(0, 1, t / (a * fit), c.neg) } { if(t < (sus - (r * fit))) { 1 } { seg.(1, 0, ((t - (sus - (r * fit))) / (r * fit)).clip(0, 1), c) } } } };
(
	colour: \coral, key: 7,
	hint: "vowel - a e i o u along the knob, morphing in between; formant moves all three up or down: the singer's size",
	panes: [
		(type: \stops, w: 0.95, title: "vowel", names: ["a", "e", "i", "o", "u"], pos: { |p| p[\sdgvowel] / 4 },
			// the three formants as the def has them, on log Hz from 100 Hz to 6 kHz
			glyph: { |u, pos, p| var f = formants.(p), hz = u.linexp(0, 1, 100, 6000);
				(f.collect { |fc, i| [1, 0.5, 0.2][i] / (1 + ((hz - fc) / (fc * 0.06)).squared) }.sum.clip(0, 1) * 2) - 1 },
			readout: { |p| "F1 % · F2 % · F3 % Hz".format(*formants.(p).round(10).collect(_.asInteger)) }),
		(type: \partials, w: 1, title: "sung through", lo: 100, hi: 6000,
			list: { |p| var f = formants.(p), hz = 392.0;
				15.collect { |n| var h = hz * (n + 1), lvl = f.collect { |fc, i| [1, 0.5, 0.2][i] / (1 + ((h - fc) / (fc * 0.06)).squared) }.sum;
					(hz: h, level: (lvl / (n + 1).sqrt).clip(0, 1) ** 0.4, colour: \wave, width: 2.5) }
				++ f.collect { |fc, i| (hz: fc, level: [1, 0.75, 0.5][i], width: 1.2, fade: 0.8, label: ["F1", "F2", "F3"][i]) } },
			readout: { |p| "the harmonics of g5 · formants x%".format(p[\sdgformant].round(0.01)) }),
		(type: \voices, w: 0.8, title: "voices, breath", range: 20,
			voices: { |p| [-1, 0, 1].collect { |d| (ct: d * p[\sdgdetune] * 15, level: 0.8, main: d == 0) }
				++ [(ct: 16, level: p[\sdgbreath].max(0.04), shape: \noise, label: "breath")] },
			readout: { |p| "±% ct apart · vibrato % st at % Hz".format((p[\sdgdetune] * 15).round.asInteger, p[\sdgvib].round(0.01), p[\sdgrate].round(0.1)) }),
		(type: \env, w: 0.75, title: "note", len: { |p| p[\sustain] * 1.1 },
			curves: { |p| [(func: held.(p), label: "level")] },
			readout: { |p| "in % · out % · curve %".format(SynthVoicePanes.format(p[\sdgatk], "s"), SynthVoicePanes.format(p[\sdgrel], "s"), p[\sdgcurve].round(0.1)) })
	],
	macros: [
		(name: "brightness", text: "a smaller singer, more breath", targets: [[\sdgformant, 0.3], [\sdgbreath, 0.25]]),
		(name: "timbre", text: "the vowel moves", targets: [[\sdgvowel, 0.5]]),
		(name: "time", text: "slower in and out", targets: [[\sdgatk, 0.4], [\sdgrel, 0.45]]),
		(name: "movement", text: "vibrato and disagreement", targets: [[\sdgvib, 0.4], [\sdgdetune, 0.35]])
	],
	cards: [
		(title: "voice", coloured: true, knobs: [
			(key: \sdgvowel, label: "vowel", size: \big, spec: ControlSpec(0, 4, \lin, 0, 0), sub: "a e i o u"),
			(key: \sdgformant, label: "formant", spec: ControlSpec(0.5, 2, \exp, 0, 1, "x"), sub: "bigger ↔ smaller"),
			(key: \sdgbreath, label: "breath", spec: ControlSpec(0, 1), box: \pct, sub: "noise in the vowel"),
			(key: \sdgdetune, label: "detune", spec: ControlSpec(0, 1, \amp), box: \pct, sub: "three disagree")]),
		(title: "vibrato", knobs: [
			(key: \sdgvib, label: "depth", spec: ControlSpec(0, 1, \amp, 0, 0.08, "st")),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.1, 12, \exp, 0, 4.8, "Hz"))]),
		(title: "amp", knobs: [
			(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 4, \exp, 0, 0.5, "s")),
			(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 4, \exp, 0, 0.7, "s")),
			(key: \sdgcurve, label: "curve", spec: ControlSpec(-8, 8, \lin, 0, -2), sub: "0 straight")])
	]
)
)
