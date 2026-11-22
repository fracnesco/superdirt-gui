// modules/sdgmouth.scd - the note says a vowel, and moves to another: a talking bass, a wah per note.
//
// category: filter
// requires: Vowel
//
// a mouth is five resonances, the formants, and a vowel is where they sit. each
// event goes through a mouth that starts on sdgmouthfrom and moves to
// sdgmouthto in sdgmouthtime (0 a, 1 e, 2 i, 3 o, 4 u; anything between blends),
// or, with sdgmouthrate, swings between the two that many times a cycle. stock
// vowel holds one vowel for the whole event; the talkbox sound is the move.
// sdgmouthsize makes the mouth smaller or bigger. it needs a sound rich in
// harmonics: a saw bass talks, a sine hardly does.
//
// parameters:
//   sdgmouth      0 to 1            how much of the mouth against the dry sound
//   sdgmouthfrom  0 to 4            the vowel at the start: 0 a, 1 e, 2 i, 3 o, 4 u
//   sdgmouthto    0 to 4            the vowel it moves to
//   sdgmouthtime  0.005 to 8 s      how long the move takes
//   sdgmouthrate  0 to 16           back and forth this many times a cycle; 0 moves once
//   sdgmouthsize  -1 to 1           a smaller or bigger mouth
//   sdgmouthq     0 to 1            how sharp the formants are
//
//   d1 $ note "a2 a2 c3 e2" # s "sdgreese" # pF "sdgmouth" 0.8 # pF "sdgmouthfrom" 3 # pF "sdgmouthto" 0 # pF "sdgmouthtime" 0.2
//   d1 $ note "c3*8" # s "sdgacid" # pF "sdgmouth" 0.7 # pF "sdgmouthfrom" "0 2" # pF "sdgmouthto" 4
//   d1 $ note "<c'min7 f'min7>" # s "sdgsupersaw" # legato 1 # pF "sdgmouth" 0.6 # pF "sdgmouthrate" 4
(
var numChannels = ~dirt.numChannels;
// per vowel [freqs, amps, rqs], the tenor table of the Vowel quark: rq is width / freq (NOT Vowel's rqs,
// which is 1 / width in Hz), and the amps are scaled so every vowel passes the same energy of pink noise
// (energy ~ amp^2 x width / freq)
var vowels = [\a, \e, \i, \o, \u].collect { |v|
	var w = Vowel(v, \tenor), e = (w.amps.squared * w.widths / w.freqs).sum.sqrt;
	[w.freqs, w.amps / e, w.widths / w.freqs]
};

~dirt.addModule('sdgmouth', { |dirtEvent|
	dirtEvent.sendSynth("sdgmouth" ++ numChannels, [
		sdgmouth: ~sdgmouth, sdgmouthfrom: ~sdgmouthfrom ? 0, sdgmouthto: ~sdgmouthto ? 3,
		sdgmouthtime: ~sdgmouthtime ? 0.3, sdgmouthhz: (~sdgmouthrate ? 0).clip(0, 16) * (~cps ? 0.5),
		sdgmouthsize: ~sdgmouthsize ? 0, sdgmouthq: ~sdgmouthq ? 0.5, out: ~out
	])
}, { ~sdgmouth.notNil });

SynthDef("sdgmouth" ++ numChannels, { |out, sdgmouth = 0.7, sdgmouthfrom = 0, sdgmouthto = 3, sdgmouthtime = 0.3,
	sdgmouthhz = 0, sdgmouthsize = 0, sdgmouthq = 0.5|
	var sig = In.ar(out, numChannels);
	var from = sdgmouthfrom.clip(0, 4), to = sdgmouthto.clip(0, 4);
	// one move from a vowel to the other, or a swing between them sdgmouthhz times a second
	var move = EnvGen.kr(Env([from, to], [sdgmouthtime.clip(0.005, 8)], \sin));
	var swing = SinOsc.kr(sdgmouthhz.clip(0, 40), -0.5pi).linlin(-1, 1, from, to);
	var pos = Select.kr(sdgmouthhz > 0, [move, swing]);
	var shift = 2 ** (sdgmouthsize.clip(-1, 1) * 0.5);
	// frequencies blended in log, amps and rqs linearly
	var freqs = 5.collect { |k| (LinSelectX.kr(pos, vowels.collect { |v| v[0][k].log }).exp * shift).clip(60, 16000) };
	var amps = 5.collect { |k| LinSelectX.kr(pos, vowels.collect { |v| v[1][k] }) };
	var qs = sdgmouthq.clip(0, 1).linexp(0, 1, 2, 0.5);
	var rqs = 5.collect { |k| LinSelectX.kr(pos, vowels.collect { |v| v[2][k] }) } * qs;
	// + 6 dB, and sharper formants made up so q does not change the level
	var wet = sig.asArray.collect { |ch| BPF.ar(ch, freqs, rqs, amps).sum } * 2 * qs.reciprocal.sqrt;
	// how loud a mouth is depends on where the note's harmonics fall against the formants (the lab, default
	// 0.7: +7.4 LU on a c5 pad, -4.8 on a 55 Hz sub): follow the dry level, within 12 dB either way, so the
	// vowel changes the colour and the move is heard as a move, not as a jump in level
	var lvDry = Amplitude.ar(sig.asArray.sum, 0.05, 0.3), lvWet = Amplitude.ar(wet.asArray.sum, 0.05, 0.3);
	var a = sdgmouth.clip(0, 1);
	// x 0.7: the mouth and the note are partly in phase, and the mix sums them (+1.3 LU median at 1)
	wet = wet * ((lvDry + 1e-4) / (lvWet + 1e-4)).clip(0.25, 4) * 0.7;
	wet = (sig * (1 - a).sqrt) + (wet * a.sqrt);
	ReplaceOut.ar(out, (wet * 0.5).softclip * 2);
}).add;
)
