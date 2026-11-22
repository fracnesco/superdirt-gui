// modules/sdgoctave.scd - an octave (or two) under the note, and one over: a sub that stays in tune.
//
// category: pitch
//
// two ways to make the octave down. a sine locked to the event's note: exact
// on a synth, and on every note of a chord, since each note is its own event.
// or the Boss OC-2's divider, which follows the sound itself: the fundamental
// is squared up and halved, and the sound is flipped at that rate, so the sub
// keeps the note's own shape (it wants a single strong note: chords make it
// stutter). sdgoctavesine picks; when it is not given it is the sine on a synth
// note or on a sample whose note sdgroot gives, the divider on anything else.
// a sub under 25 Hz is played an octave higher: under an e2 the sine doubles
// the note. sdgoctaveup adds the octave above, clean. any of sdgoctave,
// sdgoctavedown2 and sdgoctaveup switches the module on; the others are 0.
//
// parameters:
//   sdgoctave       0 to 1          the octave down
//   sdgoctavedown2  0 to 1          two octaves down
//   sdgoctaveup     0 to 1          the octave up
//   sdgoctavesine   0 to 1          1 a sine on the note, 0 the divider following the sound
//   sdgroot         -48 to 24 st    a sample's own note, 0 is C5 (-36 is C2)
//
//   d1 $ note "a3 ~ c4 e3" # s "sdgacid" # pF "sdgoctave" 0.6
//   d1 $ n "1 2" # s "moog" # pF "sdgroot" "-24 -12" # pF "sdgoctave" 0.7
//   d1 $ note "<c4 eb4 g4>" # s "sdgsupersaw" # legato 1 # pF "sdgoctave" 0.4 # pF "sdgoctavedown2" 0.3
//   d1 $ s "jvbass*4" # n "0 2 4 5" # pF "sdgoctave" 0.5 # pF "sdgoctavesine" 0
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

~dirt.addModule('sdgoctave', { |dirtEvent|
	// known only with its octave: a tagged pitch class would put the sine above the note
	var p = pitchOf.value, known = rootKnown.(true);
	dirtEvent.sendSynth("sdgoctave" ++ numChannels, [
		sdgoctave: ~sdgoctave ? 0, sdgoctavedown2: ~sdgoctavedown2 ? 0, sdgoctaveup: ~sdgoctaveup ? 0,
		sdgoctavesine: ~sdgoctavesine ?? { if(known) { 1 } { 0 } },
		sdgoctavelp: if(known) { (p * 1.5).clip(60, 1200) } { 350 },
		sdgnotehz: p, sdgnotehzend: pitchEndOf.(p), sustain: ~sustain, out: ~out
	])
}, { ~sdgoctave.notNil or: { ~sdgoctaveup.notNil } or: { ~sdgoctavedown2.notNil } });

SynthDef("sdgoctave" ++ numChannels, { |out, sustain = 1, sdgnotehz = 261.6256, sdgnotehzend = 261.6256,
	sdgoctave = 0.5, sdgoctavedown2 = 0, sdgoctaveup = 0, sdgoctavesine = 1, sdgoctavelp = 350|
	var sig = In.ar(out, numChannels);
	var mono = sig.asArray.sum / numChannels;
	var track = Line.kr(sdgnotehz.clip(20, 8000), sdgnotehzend.clip(20, 8000), sustain.max(0.01));
	// a sub under 25 Hz goes up by octaves until it is not
	var fold = { |x| x * (2 ** (25 / x).log2.ceil.max(0)) };
	// keep the fundamental, normalise it (an AGC): the divider and the octave up work on that
	var lpf = sdgoctavelp.clip(60, 1200);
	var lp = LPF.ar(LPF.ar(mono, lpf), lpf);
	var env = Amplitude.ar(lp, 0.002, 0.06) + 1e-4;
	var n = (lp / env).clip(-1.5, 1.5);
	// the OC-2: a Schmidt trigger with hysteresis (harmonics cannot fire it twice), halved by a flip-flop;
	// the fundamental switched between itself and its inverse keeps the note's own envelope
	var t1 = ToggleFF.ar(Schmidt.ar(n, -0.3, 0.3));
	var flip = (t1 * 2) - 1, flip2 = (ToggleFF.ar(t1) * 2) - 1;
	var s = sdgoctavesine.clip(0, 1);
	// 2.4: a sine sub at sdgoctave 0.5 adds about +1.3 LU on sdgsub at a3, up to +2 on a pad chord (the lab; 1.4 gave +0.6, 2.8 +1.9 / +2.5)
	var down = (lp * flip * (1 - s)) + (SinOsc.ar(fold.(track * 0.5)) * env * 2.4 * s);
	var down2 = (lp * flip2 * (1 - s)) + (SinOsc.ar(fold.(track * 0.25)) * env * 2.4 * s);
	// Chebyshev T2 of the normalised fundamental: the octave above alone
	var up = LeakDC.ar(((2 * n.squared) - 1) * env);
	var wet = (LPF.ar(down, (track * 2).clip(80, 2000)) * sdgoctave.clip(0, 1))
		+ (LPF.ar(down2, track.clip(60, 1000)) * sdgoctavedown2.clip(0, 1))
		+ (up * 0.9 * sdgoctaveup.clip(0, 1));	// 0.9: the lab had the juno sample at +4.1 LU with 1
	// 4 poles at 25 Hz: the divider's subsonic octaves; nothing under the floor (the AGC would blow noise up)
	wet = HPF.ar(HPF.ar(wet, 25), 25) * (env > 2e-4);
	ReplaceOut.ar(out, ((sig + (wet ! numChannels)) * 0.5).softclip * 2);
}).add;
)
