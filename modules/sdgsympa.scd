// modules/sdgsympa.scd - strings tuned to every note ring along with it, like a sitar's.
//
// category: resonator
//
// a sitar has strings nobody plucks: they ring because the played ones are in
// tune with them. here each event gets its own strings, tuned to its note and
// to a chord on it (sdgsympachord: the note, an octave, a fifth, major, minor,
// a tanpura), so they follow the melody, which a fixed resonator cannot. the
// event's sound feeds them all the time, and like real strings they answer
// only what is in tune with them: on a break or a noise they hardly sound.
// with sdgsympastrike 1 the sound's hits pluck them instead, so a break or a
// noise turns into plucked notes. the event lasts
// sdgsympadecay longer, so the strings ring out. on a sample the note is what
// it was recorded at (C5 unless sdgroot says otherwise); sdgsympanote moves
// the strings without moving the sample.
//
// parameters:
//   sdgsympa        0 to 1          how much of the strings against the dry sound
//   sdgsympachord   0 to 5          0 note, 1 octave, 2 fifth, 3 major, 4 minor, 5 tanpura
//   sdgsympadecay   0.05 to 6 s     how long they ring, to -60 dB
//   sdgsympabright  0 to 1          dull to bright
//   sdgsympastrike  0 or 1          0 the sound feeds them, 1 its hits pluck them
//   sdgsympanote    -24 to 24 st    the strings this far from the note
//   sdgroot         -48 to 24 st    a sample's own note, 0 is C5 (-36 is C2)
//
//   d1 $ note "c a f e" # s "sdgpluck" # pF "sdgsympa" 0.5 # pF "sdgsympachord" 5
//   d1 $ s "breaks125" # legato 1 # pF "sdgsympa" 0.6 # pF "sdgsympastrike" 1 # pF "sdgsympanote" "<0 3 5>"
//   d1 $ note "a2 e2" # s "sdgsub" # legato 1 # pF "sdgsympa" 0.4 # pF "sdgsympachord" 4 # pF "sdgsympadecay" 3
(
var numChannels = ~dirt.numChannels;
// ---- the pitch of an event: same in sdgfilter, sdgoctave, sdgsympa: change all together
var sdg = ~sdg;   // captured at load: at event time currentEnvironment is the event
// the root of a sample, (st: semitones from c5, octave: true when its octave is known), or nil: sdgroot
// (always with its octave); else what sdg.sampleRootOf(buffer) answers, a hook for a key set by hand in
// the tags that SuperDirtGUI does not have yet (tryPerform answers nil without it)
var rootOf = {
	if(~sdgroot.notNil) { (st: ~sdgroot.clip(-48, 24), octave: true) } {
		if(~buffer.notNil) { sdg !? { sdg.tryPerform(\sampleRootOf, ~bufferObject) } }
	}
};
// a player took the sample (it set ~diversion = true before us): its def's controls say how it reads it.
// with sdgpitch (sdgwarp, sdgcloud, sdgsmear, playGrain) the pitch is c5 x sdgpitch, with sdgscan it is
// sdgscan in Hz; freq, speed, accelerate are time on both. the others read at speed x freq, as
// SuperDirt's own sample synth does
var playerControls = {
	if(~buffer.notNil and: { ~diversion.value == true }) {
		var player = sdg !? { sdg.samplePlayerFor(currentEnvironment) };
		var desc = player !? { SynthDescLib.global.at(player.instrumentFor(currentEnvironment)) };
		desc !? { desc.controlNames.collect(_.asSymbol) }
	} ? []
};
var granular = { var c = playerControls.value; c.includes(\sdgpitch) or: { c.includes(\sdgscan) } };
// is the sound a note at ~freq? a sample yes; a synth only with a freq control and no sdgfreq (drum voices)
var isNote = {
	~buffer.notNil or: {
		var desc = SynthDescLib.global.at((~instrument ? ~s).asSymbol), names;
		names = desc !? { desc.controlNames.collect(_.asSymbol) } ? [];
		names.includes(\freq) and: { names.includes(\sdgfreq).not }
	}
};
// the pitch the event sounds at, in Hz: a synth's freq; a sample's freq x metatune x its root x speed (by now
// ~speed is the rate it is read at: DirtEvent:calcTimeSpan made it speed x cps x length under loopAt, and
// timescale stretches without changing it); a grain player's c5 x metatune x its root x sdgpitch
var pitchOf = {
	var f = ~freq.value ? 261.6256, root = (rootOf.value !? { |r| r[\st] } ? 0).midiratio, c = playerControls.value;
	case
	{ c.includes(\sdgscan) } { f = (~sdgscan ? 110).max(1) }
	{ c.includes(\sdgpitch) } { f = 261.6256 * (~metaDataTuneRatio.value ? 1) * root * (~sdgpitch ? 1).clip(0.25, 4) }
	{ ~buffer.notNil } { f = f * (~metaDataTuneRatio.value ? 1) * root * (~speed ? 1).abs.max(0.01) };
	f.clip(20, 8000)
};
// accelerate moves the pitch by (1 + accelerate) over the event, samples and synths alike; not on a grain player
var pitchEndOf = { |p| if(granular.value) { p } { (p * (1 + (~accelerate ? 0)).abs.max(0.01)).clip(20, 8000) } };
// a synth note always knows its pitch; a sample only with a root (with its octave, when asked)
var rootKnown = { |needOctave = false|
	isNote.value and: { ~buffer.isNil or: {
		rootOf.value !? { |r| needOctave.not or: { r[\octave] } } ? false } }
};
// ---- end of the shared part
// the strings of each chord, in semitones over the note: one def per chord, sdgsympa_<chord>_<channels>
var chords = [[0], [0, 12], [0, 7, 12], [0, 4, 7, 12], [0, 3, 7, 12], [0, 7, 12, 24]];

// one string: a Pluck tuned to f whose fundamental takes dec to fall 60 dB at any pitch
var string = { |mono, f, dec, bright, struck, hits|
	var w = 2pi * f * SampleDur.ir;
	var share = bright.linlin(0, 1, 0.5, 0.05);	// the loop filter's part of the -60 dB budget
	var gf = 10 ** (-3 * share / (dec * f));	// its loss per pass at the fundamental
	var a = (1 - gf.squared).max(1e-9), b = 2 - (2 * gf.squared * cos(w));
	// the one-pole coef whose gain at w is gf: (1-c)^2 = gf^2 (1 - 2c cos w + c^2), the smaller root
	var cK = (b - (b.squared - (4 * a.squared)).max(0).sqrt) / (2 * a);
	var coef = cK.min(bright.linlin(0, 1, 0.7, 0.05)).max(0);
	var hc = (1 - coef) / (1 - (2 * coef * cos(w)) + coef.squared).sqrt;	// what the filter really loses
	var lag = atan2(coef * sin(w), 1 - (coef * cos(w))) / w;	// its delay, in samples
	var dt = (f.reciprocal - (lag * SampleDur.ir)).max(SampleDur.ir * 4);
	// Pluck's feedback is 0.001 ** (dt / decaytime): with the filter, the loop loses exactly 60 dB in dec
	var pdec = dt / ((dec * f).reciprocal + (hc.log10 / 3)).max(1e-6);
	// the bass under a string does not drive it
	var ex = HPF.ar(LPF.ar(mono, (f * 8).min(16000)), f * 0.7);
	// feed: a tone on the string comes out at its level (6.9), x 3 so the default adds to an in-tune note (the
	// lab, sdgsympa 0.4: in-tune sources -1.5 to -0.3 LU at 6.9, +1.5 to +4.1 at 24); struck: 2 puts breaks125
	// at +2.9 LU (3 gave +6.1)
	var gain = Select.kr(struck, [21 / (dec * f), 2]);
	// feed: a rising edge every 4 samples keeps the string taking the input, with no gaps; struck: each hit
	Pluck.ar(ex, Select.ar(struck, [Impulse.ar(SampleRate.ir * 0.25), hits]), 1/30, dt, pdec, coef) * gain
};

~dirt.addModule('sdgsympa', { |dirtEvent|
	var decay = (~sdgsympadecay ? 1.5).clip(0.05, 6);
	var chord = (~sdgsympachord ? 2).asInteger.clip(0, 5);
	var dry = ~sustain;
	~sustain = dry + decay;	// read later by dirt_gate: the strings ring out after the note
	dirtEvent.sendSynth("sdgsympa_" ++ chord ++ "_" ++ numChannels, [
		sdgsympa: ~sdgsympa, sdgsympadecay: decay, sdgsympabright: ~sdgsympabright ? 0.5,
		sdgsympastrike: ~sdgsympastrike ? 0,
		sdgnotehz: (pitchOf.value * (~sdgsympanote ? 0).clip(-24, 24).midiratio).clip(30, 4000),
		sdgdrylen: dry, out: ~out
	])
}, { ~sdgsympa.notNil });

chords.do { |ivs, c|
	SynthDef("sdgsympa_" ++ c ++ "_" ++ numChannels, { |out, sdgdrylen = 1, sdgnotehz = 261.6256,
		sdgsympa = 0.4, sdgsympadecay = 1.5, sdgsympabright = 0.5, sdgsympastrike = 0|
		var sig = In.ar(out, numChannels)
			// a sample would start again once its own length is over (the gate now lives longer): stop it there
			* EnvGen.ar(Env([1, 1, 0], [(sdgdrylen - 0.004).max(0), 0.003]));
		var mono = sig.asArray.sum / numChannels;
		// the hits: a fast follower past twice a slow one, plus the event's start
		var fast = Amplitude.ar(mono, 0.0005, 0.03), slow = Amplitude.ar(mono, 0.01, 0.2);
		var hits = Trig1.ar((fast > (slow * 2)) * (fast > 0.003), 0.03) + Impulse.ar(0);
		var dec = sdgsympadecay.clip(0.05, 6), bright = sdgsympabright.clip(0, 1);
		var struck = sdgsympastrike > 0.5;
		var note = sdgnotehz.clip(30, 4000);
		var strings = ivs.collect { |iv| string.(mono, (note * iv.midiratio).clip(30, 4000), dec, bright, struck, hits) };
		var ring = if(numChannels == 2) {
			strings.collect { |s, k| Pan2.ar(s, if(ivs.size == 1) { 0 } { k.linlin(0, ivs.size - 1, -0.5, 0.5) }) }.sum
		} { strings.sum ! numChannels };
		var a = sdgsympa.clip(0, 1);
		ring = LeakDC.ar(ring) / ivs.size.sqrt;
		ring = (sig * (1 - a).sqrt) + (ring * a.sqrt);
		ring = (ring * 0.5).softclip * 2;
		// a short ring falls into denormals long before a long event ends (decay 0.05 s: under 1e-38 in 0.6 s): flush them
		ReplaceOut.ar(out, ring * (ring.abs > 1e-25));
	}).add
};
)
