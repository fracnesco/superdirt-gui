// synths/example-synth.scd - a synth: a sine with a percussive envelope, played from tidal by its name.
//
// one SynthDef per tidal sound. SuperDirt hands the synth every argument it
// declares that the event carries: out (the orbit's bus, always), sustain, pan,
// freq (from n or note), accelerate, speed, begin, end, and any custom key you
// send from tidal with pF or pI. no gain here: SuperDirt applies it after us.
// DirtPan spreads the signal over the orbit's channels and applies the envelope.
//
// parameters:
//   sdgshape  0 to 1  how hard the sine is driven: more harmonics the higher it goes
//   sdgatk    0 to 0.5  the share of the note it takes to rise (0.01 as made)
//   sdgcurve  -8 to 8  the fall's bend: -4 as made (a hit that fades), 0 straight
//   sdgvib    0 to 1 semitones  vibrato depth (0 as made: none)
//   sdgrate   0.5 to 12 Hz  vibrato speed
//
//   d1 $ s "sdgsine" # n "0 7 12" # sustain 0.4
//   d1 $ s "sdgsine" # pF "sdgshape" 0.8
//
// new... in the window's modules tab copies a file like this one under another
// name. while the window is open, a file is read again when you save it.
(
SynthDef(\sdgsine, { |out, sustain = 1, pan = 0.5, freq = 440, accelerate = 0, sdgshape = 0.2,
	sdgatk = 0.01, sdgcurve = -4, sdgvib = 0, sdgrate = 5|
	var atk = sdgatk.clip(0, 0.5); // a share of the note, so the shape keeps with sustain
	var env = EnvGen.ar(Env.perc(atk, 1 - atk, 1, sdgcurve.clip(-8, 8)), timeScale: sustain, doneAction: 2);
	var glide = Line.kr(1, 1 + accelerate, sustain);
	var vib = (SinOsc.kr(sdgrate.clip(0.5, 12)) * sdgvib.clip(0, 1)).midiratio; // 1 at depth 0
	var sig = SinOsc.ar(freq * glide * vib);
	sig = (sig * (1 + (sdgshape * 6))).tanh; // more harmonics the higher sdgshape goes
	Out.ar(out, DirtPan.ar(sig, ~dirt.numChannels, pan, env));
}).add;
)
