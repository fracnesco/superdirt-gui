// panels/sdgreese.scd - what the reese bass's window shows (SynthVoiceWindow): four saws
// beating in pairs, a sine under them, a low pass that each note opens.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var hz = { |f| SynthVoicePanes.format(f, "Hz") ++ if(f < 16000) { " · " ++ SynthVoicePanes.noteName(f) } { "" } };
var noteHz = { |p| 261.6256 * (2 ** ((p[\note] ? 0) / 12)) };
// what the filter does at the lit note, keytrack included
var cutAt = { |p| (p[\sdgcut] * ((noteHz.(p) / 261.6256) ** (p[\sdgkey] ? 0))).clip(30, 18000) };
// each side holds a saw at +d and one at -0.6 d: they beat at the note times their spacing
var beats = { |p, f| f * ((2 ** (p[\sdgdetune] * 1.6 / 12)) - 1) };
// the time the beating pane shows: about three beats
var span = { |p| (3 / beats.(p, noteHz.(p)).max(0.01)).clip(0.2, 4) };
(
	colour: \rose, key: -12,
	hint: "detune - how far apart the saws are, in semitones: 0.1 a slow beat, 0.5 nasty; the fine half comes first",
	panes: [
		(type: \voices, w: 0.85, title: "four saws and a sine", range: 100,
			voices: { |p| var d = p[\sdgdetune] * 100; [
				(ct: d, level: 0.75), (ct: d * -0.6, level: 0.75),
				(ct: 0, level: p[\sdgsub].max(0.04), shape: \sine, main: true, label: "sine"),
				(ct: d.neg, level: 0.75), (ct: d * 0.6, level: 0.75)] },
			stereo: { |p| [-1, -1, 0, 1, 1] },
			readout: { |p| "±% ct · sine %".format((p[\sdgdetune] * 100).round.asInteger, pct.(p[\sdgsub])) }),
		(type: \wave, w: 0.8, title: "the beating", cycles: 1,
			func: { |ph, p| sin(ph * 2pi * 28) * cos(pi * beats.(p, noteHz.(p)) * span.(p) * ph).abs.linlin(0, 1, 0.06, 1) },
			label: "loud, quiet, loud",
			readout: { |p| "% beats/s at % · % shown".format(beats.(p, noteHz.(p)).round(0.1), SynthVoicePanes.noteName(noteHz.(p)), SynthVoicePanes.format(span.(p), "s")) }),
		(type: \filter, w: 1.15, cut: cutAt, q: { |p| p[\sdgq] }, fund: noteHz,
			open: { |p| if(p[\sdgenv] > 0.01) { cutAt.(p) * (2 ** (p[\sdgenv] * 6)) } },
			readout: { |p| "% · res %%".format(hz.(cutAt.(p)), pct.(p[\sdgq]),
				if(p[\sdgenv] > 0.01) { " · opens %, back in %".format(SynthVoicePanes.format((cutAt.(p) * (2 ** (p[\sdgenv] * 6))).min(18000), "Hz"), SynthVoicePanes.format(p[\sdgdecay], "s")) } { "" }) })
	],
	macros: [
		(name: "brightness", text: "cutoff and env", targets: [[\sdgcut, 0.35], [\sdgenv, 0.3]]),
		(name: "timbre", text: "detune and drive", targets: [[\sdgdetune, 0.35], [\sdgdrive, 0.3]]),
		(name: "time", text: "how fast the filter closes", targets: [[\sdgdecay, 0.5]]),
		(name: "movement", text: "the saws drift, wider", targets: [[\sdgdrift, 0.6], [\sdgdetune, 0.2]])
	],
	cards: [
		(title: "saws", coloured: true, knobs: [
			(key: \sdgdetune, label: "detune", size: \big, spec: ControlSpec(0, 1, \amp, 0, 0.2, "st"), dec: 2, sub: "0.1 slow, 0.5 nasty"),
			(key: \sdgsub, label: "sub", spec: ControlSpec(0, 1), box: \pct, sub: "the sine under"),
			(key: \sdgdrift, label: "drift", spec: ControlSpec(0, 1), box: \pct, sub: "slow wander")]),
		(title: "filter", coloured: true, knobs: [
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 500, "Hz"), sub: "Hz and its note"),
			(key: \sdgq, label: "res", spec: ControlSpec(0, 1), box: \pct),
			(key: \sdgenv, label: "env", spec: ControlSpec(0, 1), box: \pct, sub: "up to 6 oct"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 2, \exp, 0, 0.2, "s"), sub: "env closes"),
			(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5")]),
		(title: "out", knobs: [
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "always a little")])
	]
)
)
