// synths/sdgfm.scd - two-operator FM: electric piano, bells, metal, all from where
// you put the two numbers. the brightness dies faster than the note.
//
// parameters:
//   sdgratio   0.25 to 16 x  the modulator's pitch against the note: 1 e-piano, 3.5 a bell, 7.1 metal
//   sdgindex   0 to 10       how much it modulates: 0 a sine, 1 warm, 5 and up harsh
//   sdgdecay   0.01 to 4 s   how fast the brightness dies
//   sdgdetune  0 to 1        two carriers apart for a chorus, one each ear
//   sdgfloor   0 to 1        what is left of the index after the decay: 0.1 as made
//   sdgcarrier  0.5 to 2 x   the carrier's own ratio to the note
//   sdgfb      0 to 1        the modulator feeding back on itself: brighter, then rough
//   sdgkeyk    0 to 1        key scaling: high notes get less index, low ones more
//   sdgtone    100 to 20000 Hz  a low pass after it, open at 20 kHz
//   sdgwobble  0 to 1        a slow wobble in the index
//
// expression:
//   vel   sdgindex  x0.4..x1.3
//   acc   sdgindex  x0.8..x1.3
//   art   sdgdecay  x0.35..x2
//   expr  sdgindex  x0.4..x2.2
//
// presets, by n: 0 e-piano, 1 bell, 2 metal, 3 dx bass, 4 marimba, 5 tubular, 6 soft
// flute, 7 harsh lead, 8 clav, 9 chorus keys. a pattern's n picks one of them and note
// plays the pitch: s "sdgfm:1" # note "0 7".
//
//   d1 $ note (arp "up" "a'min7'6") # s "sdgfm" # legato 1
//   d1 $ note "c6 e6 g6" # s "sdgfm" # legato 2 # pF "sdgratio" 3.5 # pF "sdgindex" 3
//
// examples/tidal/lessons/14-synths.tidal plays it.
(
SynthDef(\sdgfm, { |out, sustain = 1, pan = 0.5, freq = 440, accelerate = 0,
	sdgratio = 1, sdgindex = 1.5, sdgdecay = 0.4, sdgdetune = 0.1,
	sdgfloor = 0.1, sdgcarrier = 1, sdgfb = 0, sdgkeyk = 0, sdgtone = 20000, sdgwobble = 0|
	var env = EnvGen.ar(Env([0, 1, 0], [0.002, (sustain - 0.002).max(0.001)], -3), doneAction: 2);
	// the brightness falls to sdgfloor of the index (a tenth, as made) in sdgdecay
	var bright = EnvGen.ar(Env([1, sdgfloor.clip(0, 1)], [sdgdecay], -4));
	var pitch = freq * Line.kr(1, 1 + accelerate, sustain);
	// key scaling: the index falls by (c5 / pitch) ** sdgkeyk above c5, rises below; 0 as made
	var keyed = (261.6256 / pitch) ** sdgkeyk.clip(0, 1);
	var wobble = 1 + (SinOsc.kr(0.31, 0.5pi) * sdgwobble.clip(0, 1) * 0.5);
	// the modulator feeding back on itself: a plain sine at 0, as made
	var plain = SinOsc.ar(pitch * sdgratio), fed = SinOscFB.ar(pitch * sdgratio, sdgfb.clip(0, 1) * 1.4);
	var modulator = (plain + ((fed - plain) * (sdgfb > 0))) * sdgindex * bright * keyed * wobble;
	var sig = SinOsc.ar(pitch * sdgcarrier.clip(0.25, 4) * ([-0.2, 0.2] * sdgdetune).midiratio, modulator);
	sig = sig * 0.7;
	// a low pass after it: a second, safe handle on brightness; out of the way at 20 kHz
	sig = sig + ((LPF.ar(sig, sdgtone.clip(100, 20000)) - sig) * (sdgtone < 19999));
	Out.ar(out, DirtPan.ar(sig, ~dirt.numChannels, pan, env));
}).add;
// the presets, by n: note plays the pitch, n picks one of these
[
	(presetName: "e-piano"),	// 0 e-piano: the def's defaults
	(presetName: "bell", sdgratio: 3.5, sdgindex: 3, sdgdecay: 1.5, sdgdetune: 0.05),	// 1 bell
	(presetName: "metal", sdgratio: 7.1, sdgindex: 5, sdgdecay: 0.6, sdgdetune: 0.1),	// 2 metal
	(presetName: "dx bass", sdgratio: 0.5, sdgindex: 4, sdgdecay: 0.15, sdgdetune: 0),	// 3 dx bass
	(presetName: "marimba", sdgratio: 4, sdgindex: 2, sdgdecay: 0.08, sdgdetune: 0),	// 4 marimba
	(presetName: "tubular", sdgratio: 1.4, sdgindex: 4, sdgdecay: 2.5, sdgdetune: 0.15),	// 5 tubular
	(presetName: "soft flute", sdgratio: 2, sdgindex: 0.4, sdgdecay: 1, sdgdetune: 0.2),	// 6 soft flute
	(presetName: "harsh lead", sdgratio: 2, sdgindex: 6, sdgdecay: 2, sdgdetune: 0.3),	// 7 harsh lead
	(presetName: "clav", sdgratio: 3, sdgindex: 6, sdgdecay: 0.05, sdgdetune: 0),	// 8 clav
	(presetName: "chorus keys", sdgratio: 1, sdgindex: 2.5, sdgdecay: 0.8, sdgdetune: 0.8)	// 9 chorus keys
].do { |preset, i|
	~dirt.soundLibrary.addSynth(\sdgfm, (instrument: \sdgfm, note: 0) ++ preset, appendToExisting: i > 0)
};
)
