// =====================================================================
// SDGExpression - how a note is played, in words that mean the same on
// every sound: vel, acc, art, expr, and dyn for the whole band
//
//   d1 $ s "sdgkick*4" # vel "1 0.6 0.8 0.6"
//   d2 $ slice 8 "0 1 2 3" $ s "breaks125" # acc "1 0 0.5 -1"
//   d3 $ note "c4 e4 g4" # s "sdgpluck" # art "0.1 0.9" # expr (slow 8 sine)
//
//   vel   0 to 1, 0.8 as the sound was made: how hard. Each 0.1 is 3 dB,
//         and each sound also changes colour with it (a soft kick has less
//         click, a soft sample is darker)
//   acc   -1 to 1, 0 none: an accent on top of vel (1 is +0.3 of vel), -1 a
//         ghost note; a sound can answer an accent in its own way too
//   art   0 to 1, 0.5 as made: articulation, short and detached (0) to long
//         and joined (1) - the note's length and its own decay together
//   expr  0 to 1, 0.5 as made: intensity, one knob per sound - darker and
//         gentler below, brighter and harder above
//   dyn   0 to 1, 0.8 neutral: the conductor, added to every event's vel;
//         from Tidal's conduct, or a word of its own on one pattern
//
// What a word does to a sound beyond level and length is written in the
// sound's own file, under its parameters:
//
//   // expression:
//   //   vel   sdgtone   x0.5..x1.3
//   //   art   sdgdecay  x0.35..x1.8
//   //   expr  sdgdrive  -0.2..+0.4
//
// The range is what the parameter becomes at the word's low end (vel 0, acc
// -1, art 0, expr 0) and at its high end (1), the sound as it was at the
// neutral point in between: x for times (x0.5 halves it), + and - for an
// amount added. The parameter's value is the event's (a preset's, a
// pattern's), else its SynthDef default; `from 18000` gives one for a word
// no SynthDef has (cutoff). Samples share sampleProfile, a bank can have its
// own (setProfile). A sound with no line for expr gets a low pass below 0.5.
//
// A module in front of every other (sdgexpr) does it all, before 'sound' and
// the players read the event, so it works the same on synths, samples and
// sample players. dyn comes from the sound sdgconduct: an event of it sets
// the band's dynamics from its own time on, for every orbit.
// =====================================================================

SDGExpression {
	classvar <>moduleName = \sdgexpr;
	classvar <>conductName = \sdgconduct;
	classvar <>dbPerVel = 30;			// 0.1 of vel is 3 dB
	classvar <>accVel = 0.3;			// acc 1 adds this to vel
	classvar <>sampleProfileText = "
		vel   cutoff  x0.15..x1  from 18000
		acc   cutoff  x0.4..x1   from 18000
		expr  cutoff  x0.03..x1  from 18000
		expr  shape   0..+0.35   from 0
		expr  gain    x1..x0.93
	";

	var <sdg;
	var <profiles;			// sound name -> [line event], from the synths' files
	var <bankProfiles;		// bank name -> [line event], set by hand
	var <sampleProfile;
	var points;				// the conductor: [time, dyn] pairs, oldest first

	*new { |sdg| ^super.newCopyArgs(sdg).init }

	init {
		profiles = IdentityDictionary.new;
		bankProfiles = IdentityDictionary.new;
		sampleProfile = this.class.parseLines(sampleProfileText.split($\n));
		points = [];
		this.readProfiles;
		this.prInstall;
		sdg.addDependant(this);
	}

	dirt { ^sdg.dirt }
	library { ^this.dirt.soundLibrary }

	// a file read again, or all of them: the profiles follow, the module stays first
	update { |who, what|
		if(what == \loaded) { this.readProfiles; this.prPlaceModule }
	}

	free {
		sdg.removeDependant(this);
		this.dirt.removeModule(moduleName);
		if(this.library.synthEvents[conductName].notNil) { this.library.freeSynths(conductName) };
		points = [];
	}

	// ----- profiles

	// the lines under "// expression:" in a file's header, as line events
	*profileOfFile { |path|
		var lines, end, start;
		if(path.isNil or: { File.exists(path).not }) { ^[] };
		lines = File.readAllString(path).replace("\r", "").split($\n);
		end = lines.detectIndex { |line| line.beginsWith("//").not } ? lines.size;
		lines = lines.keep(end);
		start = lines.indexOfEqual("// expression:");
		if(start.isNil) { ^[] };
		lines = lines.drop(start + 1);
		lines = lines.keep(lines.detectIndex { |line| line.beginsWith("//   ").not } ? lines.size);
		^this.parseLines(lines.collect { |line| line.drop(2) })
	}

	// "vel  sdgtone  x0.5..x1.3  [from 18000]" -> (word:, param:, mul:, lo:, hi:, from:)
	*parseLines { |lines|
		var result = [];
		lines.do { |line|
			var cells = line.stripWhiteSpace.split($ ).reject(_.isEmpty), range, lo, hi, mul;
			if(cells.size >= 3 and: { this.words.includes(cells[0].asSymbol) }) {
				range = this.prSplitRange(cells[2]);
				range !? {
					#mul, lo, hi = range;
					result = result.add((word: cells[0].asSymbol, param: cells[1].asSymbol,
						mul: mul, lo: lo, hi: hi,
						from: if(cells[3] == "from") { cells[4] !? (_.asFloat) }))
				}
			} {
				if(line.stripWhiteSpace.notEmpty) {
					"SDGExpression: a profile line I cannot read: %".format(line.stripWhiteSpace).warn
				}
			}
		};
		^result
	}

	// "x0.5..x1.3" -> [true, 0.5, 1.3]; "-0.2..+0.4" -> [false, -0.2, 0.4]; nil if neither
	*prSplitRange { |text|
		var i = text.find(".."), a, b, mul;
		if(i.isNil) { ^nil };
		a = text.keep(i); b = text.drop(i + 2);
		mul = a.beginsWith("x");
		if(mul != b.beginsWith("x")) { ^nil };
		if(mul) { a = a.drop(1); b = b.drop(1) };
		if(a.beginsWith("+")) { a = a.drop(1) };
		if(b.beginsWith("+")) { b = b.drop(1) };
		^[mul, a.asFloat, b.asFloat]
	}

	*words { ^#[\vel, \acc, \art, \expr] }

	// [low end, neutral, high end] of a word
	*rangeOf { |word|
		^switch(word, \vel, { [0, 0.8, 1] }, \acc, { [-1, 0, 1] }, { [0, 0.5, 1] })
	}

	// -1 at the low end, 0 neutral, 1 at the high end
	*position { |word, value|
		var lo, mid, hi;
		#lo, mid, hi = this.rangeOf(word);
		value = value.clip(lo, hi);
		// a value from Tidal is a 32 bit float: 0.8 arrives as 0.80000001
		if((value - mid).abs < 1e-4) { ^0 };
		^if(value < mid) { (value - mid) / (mid - lo) } { (value - mid) / (hi - mid) }
	}

	// what the parameter becomes from base, at a position
	*applyLine { |line, position, base|
		var end = if(position < 0) { line[\lo] } { line[\hi] };
		^if(line[\mul]) { base * (end ** position.abs) } { base + (end * position.abs) }
	}

	// every synth file's lines, under the synth's name (the file's)
	readProfiles {
		var dict = IdentityDictionary.new;
		(sdg.dirFor(\synths) +/+ "*.scd").pathMatch.do { |path|
			var lines = this.class.profileOfFile(path);
			if(lines.notEmpty) { dict[path.basename.splitext[0].asSymbol] = lines }
		};
		profiles = dict;
	}

	// a bank's own lines, as text in the header's form (nil puts it back on sampleProfile)
	setProfile { |name, text|
		name = name.asSymbol;
		if(text.isNil) { bankProfiles.removeAt(name) } {
			bankProfiles[name] = this.class.parseLines(text.asString.split($\n))
		}
	}

	// the lines for an event's sound
	profileFor { |name, isSample|
		name = name.asSymbol;
		^profiles[name] ?? { bankProfiles[name] } ?? { if(isSample) { sampleProfile } { [] } }
	}

	// ----- the conductor

	// dyn from the conductor at a time (the newest point at or before it)
	conductorAt { |time|
		var value = 0.8;
		points.do { |p| if(p[0] <= time) { value = p[1] } };
		^value
	}

	// whether the conductor is anywhere but neutral, now or to come
	conducting {
		var now = Main.elapsedTime;
		^this.class.position(\vel, this.conductorAt(now)) != 0
		or: { points.any { |p| p[0] > now and: { this.class.position(\vel, p[1]) != 0 } } }
	}

	prConduct { |time, value|
		var now = Main.elapsedTime;
		points = points.reject { |p| p[0] >= time };	// a later point replaces what was planned after it
		points = points.add([time, value.clip(0, 1)]);
		// a point is dropped once the one after it is in force too
		while { points.size > 1 and: { points[1][0] <= now } } { points = points.drop(1) };
	}

	// ----- the module

	prInstall {
		var expression = this;
		this.dirt.addModule(moduleName, { |dirtEvent| expression.apply(dirtEvent) }, {
			~vel.notNil or: { ~acc.notNil } or: { ~art.notNil } or: { ~expr.notNil }
			or: { ~dyn.notNil } or: { expression.conducting }
		});
		this.prPlaceModule;
		if(this.library.buffers[conductName].notNil) {
			"SDGExpression: % is a sample bank, so it cannot also be the conductor".format(conductName).warn;
		};
		this.library.synthEvents.removeAt(conductName);
		this.library.addSynth(conductName, (
			play: {
				// an event plays nothing: its dyn holds from the event's own time on
				expression.prConduct(Main.elapsedTime + (~latency ? 0), ~dyn ? 0.8);
				true
			}
		));
	}

	// first of all modules: before the players and 'sound' read the event
	prPlaceModule {
		var modules = this.dirt.modules, mine = modules.detect { |m| m.name == moduleName };
		mine !? { this.dirt.modules = [mine] ++ modules.reject { |m| m.name == moduleName } }
	}

	// Runs inside the event (currentEnvironment), before any synth is sent.
	apply { |dirtEvent|
		var isSample = ~buffer.notNil, name = ~s, desc, profile, vel, pos, a, factor, s;
		var time = Main.elapsedTime + (~latency ? 0);
		var used = IdentitySet.new;
		// vel: the event's, an accent on it, the conductor's offset
		vel = (~vel ? 0.8) + ((~acc ? 0) * accVel) + ((~dyn ?? { this.conductorAt(time) }) - 0.8);
		vel = vel.clip(0, 1);
		if(this.class.position(\vel, vel) != 0) { ~gain = (~gain ? 1) * (10 ** ((vel - 0.8) * dbPerVel / 80)) };
		// the sound's own answer to each word
		profile = this.profileFor(name, isSample);
		desc = if(isSample.not) { SynthDescLib.global.at(~instrument.value ? name) };
		profile.do { |line|
			var value = switch(line[\word], \vel, { vel },
				\acc, { ~acc }, \art, { ~art }, \expr, { ~expr });
			var base, given;
			value !? {
				used.add(line[\word]);
				pos = this.class.position(line[\word], value);
				if(pos != 0) {
					given = currentEnvironment.at(line[\param]);
					base = given.value ?? {
						desc !? { |d| d.controlDict[line[\param]] !? { |c| c.defaultValue } }
					} ?? { line[\from] };
					base !? {
						factor = this.class.applyLine(line, pos, base);
						// a value only from `from` that came back unchanged: leave the word out
						if(given.notNil or: { factor != base } or: { line[\from].isNil }) {
							currentEnvironment.put(line[\param], factor)
						}
					}
				}
			}
		};
		// expr on a sound that says nothing about it: darker below the middle
		if(~expr.notNil and: { used.includes(\expr).not } and: { this.class.position(\expr, ~expr) < 0 }) {
			a = 18000 * (2 ** (-6 * this.class.position(\expr, ~expr).abs));
			~cutoff = min(~cutoff ? 18000, a);
		};
		// art: the note's length - a quarter at 0, twice at 1, never past a sample's end
		~art !? {
			factor = 2 ** (this.class.position(\art, ~art) * if(~art < 0.5) { 2 } { 1 });
			if(isSample) { factor = factor.min(1) };
			if(factor != 1) {
				s = ~sustain.value * factor;
				if(factor < 1) {
					~fadeTime = (s * 0.25).clip(0.002, 0.02);
					s = (s - ~fadeTime).max(0.005)
				};
				~sustain = s
			}
		};
	}
}
