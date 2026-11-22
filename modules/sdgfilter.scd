// modules/sdgfilter.scd - a filter that opens and closes on every note: plucks, squelch, swells.
//
// category: filter
//
// each event gets its own filter and its own envelope: the cutoff starts at
// sdgfiltercut, jumps sdgfilter octaves up (down if negative) in sdgfilteratk,
// falls back to the sustain level in sdgfilterdec, and closes again in
// sdgfilterrel at the end of the note. it follows the note: with sdgfilterkey 1
// the cutoff moves an octave for every octave played, so a bassline keeps one
// brightness (the Minimoog's keyboard tracking). sdgfilteraccent is the 303's:
// a shorter, deeper, louder sweep, and accents close together climb. on a
// sample the note is what it was recorded at, C5 unless sdgroot says otherwise.
// with sdgfilterfollow 1 the sound's own loudness opens it instead (an
// auto-wah): a loop or a sung phrase opens it on every hit, inside one event.
// stock lpf, if there, runs first: the two are in series.
//
// parameters:
//   sdgfilter        -8 to 8 oct       how far each note opens the filter; 0 holds it at the cutoff
//   sdgfiltercut     20 to 18000 Hz    the cutoff closed, at note 0
//   sdgfilterq       0 to 1            resonance
//   sdgfiltertype    0 to 3            0 ladder low pass, 1 12 dB low pass, 2 band pass, 3 high pass
//   sdgfilteratk     0.001 to 4 s      how fast it opens
//   sdgfilterdec     0.005 to 8 s      how fast it falls to the sustain level
//   sdgfiltersus     0 to 1            where it stays while the note holds
//   sdgfilterrel     0.003 to 4 s      how fast it closes at the end of the note
//   sdgfilterkey     0 to 1.5          how much it follows the note: 1 is an octave per octave
//   sdgfilteraccent  0 to 1            a 303 accent; accents under 0.35 s apart build up
//   sdgfilterdrive   0 to 1            saturation before the filter
//   sdgfilterfollow  0 to 1            0 the envelope opens it, 1 the sound's own loudness (auto-wah)
//   sdgroot          -48 to 24 st      a sample's own note, 0 is C5 (-36 is C2)
//
//   d1 $ note "a2*8" # s "sdgsub" # pF "sdgfilter" 5 # pF "sdgfilterq" 0.7
//   d1 $ n "0 1 2 3" # s "moog" # pF "sdgroot" "-36 -24 -12 -41" # pF "sdgfilter" 4 # pF "sdgfilterdec" 0.12 # pF "sdgfilteraccent" "0 0 1 1"
//   d1 $ s "breaks125" # legato 1 # pF "sdgfilter" 4 # pF "sdgfilterfollow" 1 # pF "sdgfilterq" 0.6
//   d1 $ note "c'maj7 e'min7" # s "sdgsupersaw" # legato 1 # pF "sdgfilter" 3 # pF "sdgfilteratk" 0.8 # pF "sdgfiltersus" 1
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
var lastAccent = IdentityDictionary.new;   // orbit index -> [onset time, charge]

~dirt.addModule('sdgfilter', { |dirtEvent|
	var type = (~sdgfiltertype ? 0).asInteger.clip(0, 3);
	var p = pitchOf.value;
	var acc = (~sdgfilteraccent ? 0).clip(0, 1);
	var key = dirtEvent.orbit.orbitIndex, prev = lastAccent[key];
	// the OSC time SuperDirt stored (SuperDirt.sc: event[\timeStamp] = time): not thisThread.seconds +
	// ~latency, which lag/offset change and which SuperDirt sets to 0.2 for a late message
	var now = ~timeStamp ?? { thisThread.seconds + (~latency ? 0) }, gap;
	if(acc > 0) {
		gap = prev !? { now - prev[0] };
		case
		{ gap.notNil and: { gap.abs < 0.01 } } { acc = max(acc, prev[1]) }	// a chord: same charge, kept
		{ gap.notNil and: { gap.inclusivelyBetween(0.01, 0.35) } } {
			acc = (acc + (prev[1] * 0.5)).min(1.5); lastAccent[key] = [now, acc] }
		{ lastAccent[key] = [now, acc] };
	};
	dirtEvent.sendSynth("sdgfilter_" ++ type ++ "_" ++ numChannels, [
		sdgfilter: ~sdgfilter, sdgfiltercut: ~sdgfiltercut ? 200, sdgfilterq: ~sdgfilterq ? 0.3,
		sdgfilteratk: ~sdgfilteratk ? 0.003, sdgfilterdec: ~sdgfilterdec ? 0.2,
		sdgfiltersus: ~sdgfiltersus ? 0, sdgfilterrel: ~sdgfilterrel ? 0.05,
		sdgfilterkey: ~sdgfilterkey ? 0.5, sdgfilteraccent: acc, sdgfilterdrive: ~sdgfilterdrive ? 0,
		sdgfilterfollow: ~sdgfilterfollow ? 0,
		sdgnotehz: p, sdgnotehzend: pitchEndOf.(p), sustain: ~sustain, out: ~out
	])
}, { ~sdgfilter.notNil });

// one def per filter type: sdgfilter_<type>_<channels>
[\ladder, \lp, \bp, \hp].do { |kind, type|
	SynthDef("sdgfilter_" ++ type ++ "_" ++ numChannels, { |out, sustain = 1,
		sdgnotehz = 261.6256, sdgnotehzend = 261.6256, sdgfilter = 4, sdgfiltercut = 200, sdgfilterq = 0.3,
		sdgfilteratk = 0.003, sdgfilterdec = 0.2, sdgfiltersus = 0, sdgfilterrel = 0.05,
		sdgfilterkey = 0.5, sdgfilteraccent = 0, sdgfilterdrive = 0, sdgfilterfollow = 0|
		var sig = In.ar(out, numChannels);
		var mono = sig.asArray.sum / numChannels;
		var acc = sdgfilteraccent.clip(0, 1.5);
		var len = sustain.max(0.01);
		var a = sdgfilteratk.clip(0.001, 4), r = sdgfilterrel.clip(0.003, 4);
		var d = sdgfilterdec.clip(0.005, 8) * (1 - (acc.min(1) * 0.6));
		var fit = (len / (a + r)).min(1);	// a short note: attack and release shrink together
		var ad = EnvGen.kr(Env([0, 1, sdgfiltersus.clip(0, 1)], [a * fit, d], [2, -4]));
		var rel = EnvGen.kr(Env([1, 1, 0], [(len - (r * fit)).max(0), r * fit], [0, -4]));
		var track = Line.kr(sdgnotehz.clip(20, 8000), sdgnotehzend.clip(20, 8000), len) / 261.6256;
		// the follower: the input's level, -40 dBFS closed to -10 dBFS fully open
		var fol = Amplitude.kr(mono, a, d).max(1e-5).ampdb.linlin(-40, -10, 0, 1);
		var shape = (ad * rel).blend(fol * rel, sdgfilterfollow.clip(0, 1));
		// in octaves, so the sweep is heard as a sweep
		var octaves = (shape * sdgfilter.clip(-8, 8) * (1 + (0.5 * acc)))
			+ (track.log2 * sdgfilterkey.clip(0, 1.5));
		var freq = (sdgfiltercut.clip(20, 18000) * (2 ** octaves)).clip(20, (SampleRate.ir * 0.45).min(18000));
		var q = sdgfilterq.clip(0, 1);
		// the 12 dB filters: -6 dB at full resonance, nothing at the default (the lab: a linear law had the open
		// filter -1.6 dB at q 0.3, where the spec wants it within 0.5 LU of dry)
		var makeup = 1 - (0.5 * q.squared);
		var dr = (sdgfilterdrive.clip(0, 1) + (acc * 0.3)).clip(0, 1), g = 1 + (dr * 7);
		// the saturation comes in with the drive: at 0 the note goes in as it is (the lab: an always-on tanh
		// took 1.3 dB off a loud bass with the filter wide open)
		var x = sig + ((((sig * g).tanh / g.sqrt) - sig) * dr.sqrt);
		var wet = switch(kind,
			// MoogFF's DC gain is 1/(1+k): (1 + k) keeps the passband level; its peak at the cutoff is then
			// +15 dB at k 3 (+22.6 at 3.6, measured), so k stops at 3 and 1 - 0.6 q^2 takes 8 dB off at full
			// resonance: a resonant sweep over a partial stays under +6 LU (the lab: moog C2, a 110 Hz sine)
			\ladder, { var k = q * 3.0; MoogFF.ar(x, freq, k) * (1 + k) * (1 - (0.6 * q.squared)) },
			\lp, { RLPF.ar(x, freq, q.linexp(0, 1, 1.0, 0.12)) * (1 - (0.55 * q.squared)) },
			\bp, { BBandPass.ar(x, freq, q.linexp(0, 1, 2.0, 0.15)) * q.linlin(0, 1, 1.5, 3) },
			\hp, { RHPF.ar(x, freq, q.linexp(0, 1, 1.0, 0.12)) * makeup }
		);
		wet = (wet * (1 + (acc * 0.15)) * 0.5).softclip * 2;	// 0.15: a run of accents (1.5) stays under +6 LU
		// held wide open the ladder rings into denormals when the sound stops dead: flush them
		ReplaceOut.ar(out, wet * (wet.abs > 1e-25));
	}).add
};
)
