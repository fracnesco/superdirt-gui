// panels/sdglead.scd - what the mono lead's window shows (SynthVoiceWindow): two saws and
// a square an octave down, a low pass each note opens, delayed vibrato and slide.
(
var pct = { |v| (v * 100).round.asInteger.asString ++ " %" };
var hz = { |f| SynthVoicePanes.format(f, "Hz") ++ if(f < 16000) { " · " ++ SynthVoicePanes.noteName(f) } { "" } };
var fall = { |decay| { |t| exp(t.neg * 6.9 / decay.max(0.001)) } };
// the pitch in semitones: the slide home, then the vibrato fading in after its delay (as the def's Env)
var slide = { |t, p| if(t < p[\sdgglide]) { p[\sdgslide] * (1 - (t / p[\sdgglide].max(0.001))) } { 0 } };
var vib = { |t, p| p[\sdgvib] * sin(2pi * p[\sdgrate] * t) * ((t - p[\sdgvibdelay]) / 0.2).clip(0, 1) };
(
	colour: \coral, key: 9,
	hint: "cutoff and env - each note opens the low pass and it closes in decay; vibrato waits its delay, then fades in",
	panes: [
		(type: \voices, w: 0.8, title: "oscillators", range: 60,
			voices: { |p| [(ct: p[\sdgdetune] * -50, level: 0.5, label: "saw"), (ct: p[\sdgdetune] * 50, level: 0.5, label: "saw"),
				(ct: 0, level: p[\sdgsquare].max(0.04), shape: \square, main: true, label: "square -1 oct")] },
			readout: { |p| "saws ±% ct · square %".format((p[\sdgdetune] * 50).round.asInteger, pct.(p[\sdgsquare])) }),
		(type: \filter, w: 1.15, cut: { |p| p[\sdgcut] }, q: { |p| p[\sdgq] }, fund: 220,
			open: { |p| if(p[\sdgenv] > 0.01) { p[\sdgcut] * (2 ** (p[\sdgenv] * 6)) } }, openLabel: "each note",
			readout: { |p| "% · res % · back in %".format(hz.(p[\sdgcut]), pct.(p[\sdgq]), SynthVoicePanes.format(p[\sdgdecay], "s")) }),
		(type: \pitch, w: 0.9, title: "pitch", len: { |p| (p[\sdgvibdelay] + 0.8).max(p[\sdgglide] * 1.5).min(3) },
			func: { |t, p| slide.(t, p) + vib.(t, p) },
			// with vibrato off, a dashed third of a semitone shows when it would come in
			more: [{ |t, p| if(p[\sdgvib] < 0.01) { 0.33 * sin(2pi * p[\sdgrate] * t) * ((t - p[\sdgvibdelay]) / 0.2).clip(0, 1) } { 0 } }],
			range: { |p| var m = (p[\sdgslide].abs + p[\sdgvib]).max(1) + 1; [m.neg, m] },
			readout: { |p| "vibrato % st at % Hz after % · slide % st".format(p[\sdgvib].round(0.01), p[\sdgrate].round(0.1),
				SynthVoicePanes.format(p[\sdgvibdelay], "s"), p[\sdgslide].round(0.1)) })
	],
	macros: [
		(name: "brightness", text: "cutoff and env", targets: [[\sdgcut, 0.35], [\sdgenv, 0.3]]),
		(name: "timbre", text: "detune, square, drive", targets: [[\sdgdetune, 0.35], [\sdgsquare, 0.3], [\sdgdrive, 0.25]]),
		(name: "time", text: "slower filter, softer ends", targets: [[\sdgdecay, 0.4], [\sdgatk, 0.3], [\sdgrel, 0.35]]),
		(name: "movement", text: "vibrato and glide", targets: [[\sdgvib, 0.4], [\sdgrate, 0.2], [\sdgglide, 0.25]])
	],
	cards: [
		(title: "osc", knobs: [
			(key: \sdgdetune, label: "detune", spec: ControlSpec(0, 1, \amp), box: \pct, sub: "fine half first"),
			(key: \sdgsquare, label: "square", spec: ControlSpec(0, 1), box: \pct, sub: "an octave down")]),
		(title: "filter", coloured: true, knobs: [
			(key: \sdgcut, label: "cutoff", size: \big, spec: ControlSpec(30, 18000, \exp, 0, 1200, "Hz"), sub: "env closed"),
			(key: \sdgq, label: "res", spec: ControlSpec(0, 1), box: \pct),
			(key: \sdgenv, label: "env", spec: ControlSpec(0, 1), box: \pct, sub: "up to 6 oct"),
			(key: \sdgdecay, label: "decay", spec: ControlSpec(0.01, 2, \exp, 0, 0.25, "s"), sub: "env closes"),
			(key: \sdgdrive, label: "drive", spec: ControlSpec(0, 1), box: \pct, sub: "saturation")]),
		(title: "vibrato", coloured: true, knobs: [
			(key: \sdgvib, label: "depth", size: \big, spec: ControlSpec(0, 1, \amp, 0, 0, "st"), sub: "semitones"),
			(key: \sdgrate, label: "rate", spec: ControlSpec(0.1, 12, \exp, 0, 5.5, "Hz")),
			(key: \sdgvibdelay, label: "delay", spec: ControlSpec(0, 2, \amp, 0, 0.25, "s"), sub: "then fades in")]),
		(title: "slide", knobs: [
			(key: \sdgslide, label: "slide", spec: ControlSpec(-24, 24, \lin, 0, 0, "st"), sub: "starts this far"),
			(key: \sdgglide, label: "glide", spec: ControlSpec(0.01, 1, \exp, 0, 0.06, "s"), sub: "home in")])
	],
	fold: (title: "more", knobs: [
		(key: \sdgkey, label: "keytrack", spec: ControlSpec(0, 1), box: \pct, sub: "around c5"),
		(key: \sdgatk, label: "attack", spec: ControlSpec(0.001, 2, \exp, 0, 0.004, "s")),
		(key: \sdgrel, label: "release", spec: ControlSpec(0.005, 2, \exp, 0, 0.02, "s"))])
)
)
