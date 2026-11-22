// =====================================================================
// SDGMidi - controllers on SuperDirtGUI, through the Mapper
//
//   m = ~sdg.midi;                                  // one per SuperDirtGUI
//   m.useKtl(\m1, "akai-midimix");                  // MKtl(\m1), made if it is not there
//   m.map(\m1, \sl_1, [\fader, 0]);                 // the first fader is orbit 0's
//   m.map(\m1, \kn_1_1, [\param, 0, \global_sdgecho, \sdgfb], 0, 0.9, \exp);
//   m.map(\m1, \bt_1_1, [\mute, 0]);                // a button flips mute
//   m.map(\m1, \kn_2_1, [\tidal, \cut]);            // Tidal's cF 0 "cut"
//   m.map(\m1, \kn_3_1, [\insert, 'orbit 0', \growl, 0, \drive1]);   // an insert's own knob
//   m.learn([\solo, 0]);                            // the next element anyone moves solos orbit 0
//   m.code.postln;                                  // all of it, as the lines above
//   m.gui;                                          // controllers, learn, mappings: the Mapper's window
//   m.save(path); m.load(path);                     // a file of those lines
//
// The mapping itself is the Mapper's now (the sc-mapper extension): one
// mapper for the mixer, the effects and every module, so one controller can
// reach all of them, and one of its knobs several things at once. This is
// SuperDirtGUI's side of it. It registers the mixer as the provider \sdg
// (SDGMapProvider) and keeps the messages and the addresses SuperDirtGUI has
// always had: an address here is the Mapper's without the \sdg in front,
// so the window, the sessions and every midi.scd written before work as
// they did. What changed: an element keeps what it already moves when it is
// mapped to something else - take a mapping away to free it.
//
// A session keeps the code as midi.scd, and running that file puts the
// mappings back; the Mapper's own file leaves SuperDirtGUI's out. The Tidal
// controls mapped through here are SuperDirtGUI's too (claimed on the
// Mapper); those mapped in the Mapper's own window stay the Mapper's, and
// clear and free leave them alone. Says again
// whatever the Mapper says: \maps, \map, \moved, \learn, \ktls, \devices,
// \learnMode.
//
// Without sc-mapper there are no controllers and nothing else changes;
// without Modality, Tidal controls still work.
// =====================================================================

SDGMidi {
	var <sdg, <provider, mapper;
	var learnModeOn = false;		// this turned the Mapper's learn mode on
	var claimed;					// Tidal addresses mapped here, for a Mapper from before it kept claims

	*mapperClass { ^\Mapper.asClass }
	*modality { ^\MKtl.asClass }
	*isAvailable { ^this.modality.notNil and: { this.mapperClass.notNil } }

	// whether there is a Mapper to map with at all (without Modality only Tidal
	// controls) - a session asks before it writes midi.scd
	*hasMapper { ^this.mapperClass.notNil }

	*tidalPort { ^this.mapperClass !? (_.tidalPort) ? 6010 }
	*tidalPort_ { |port| this.mapperClass !? { |c| c.tidalPort = port } }

	*codeOf { |x| ^this.mapperClass !? { |c| c.codeOf(x) } ?? { x.asCompileString } }

	*new { |sdg| ^super.newCopyArgs(sdg).init }

	init {
		var cl = this.class.mapperClass;
		if (cl.isNil) {
			"SuperDirtGUI: controllers need the sc-mapper extension (Mapper)".warn;
			^this
		};
		mapper = cl.default;
		claimed = List.new;
		provider = SDGMapProvider(sdg);
		mapper.register(\sdg, provider);
		mapper.addDependant(this);
	}

	mapper { ^mapper }

	// this one maps: there is a Mapper, and it has not been freed
	canMap { ^mapper.notNil }

	// the Mapper says something: so does this, to whoever listens here
	update { |who, what ... args|
		if (who === mapper) {
			if (what == \learnMode and: { args[0] != true }) { learnModeOn = false };
			this.changed(what, *args)
		};
	}

	// ----------------------------------------------------------- addresses

	// an address as SuperDirtGUI says it -> as the Mapper does
	prAddr { |address|
		address = address.asArray.collect { |x| if (x.isString) { x.asSymbol } { x } };
		^if (address[0] == \tidal) { address } { [\sdg] ++ address }
	}

	prStrip { |address| ^if (address[0] == \sdg) { address.drop(1) } { address } }

	// SuperDirtGUI's: the mixer's, and the Tidal controls this mapped. Other
	// Tidal mappings are the Mapper's own, saved in its own file
	prMine { |m| ^this.prMineAddress(m.target.address) }

	prMineAddress { |address|
		^switch(address[0],
			\sdg, { true },
			\tidal, { mapper.notNil and: { this.prIsClaimed(address) } },
			{ false })
	}

	// a Tidal control mapped from here: saved in midi.scd, so the Mapper's file leaves it out
	prClaim { |address|
		if (address[0] != \tidal) { ^this };
		if (this.prMapperClaims) { ^mapper.claim(address, \sdg) };
		if (claimed.includesEqual(address).not) { claimed.add(address) };
	}

	// a Mapper from before it kept claims: its file holds the Tidal mappings made
	// here too, and which ones they are is known only while this runs
	prMapperClaims { ^mapper.respondsTo(\claimsOf) }

	prIsClaimed { |address|
		^if (this.prMapperClaims) { mapper.claimOf(address) == \sdg } { claimed.includesEqual(address) }
	}

	prUnclaimAll {
		var tidal = if (this.prMapperClaims) { mapper.claimsOf(\sdg) } { claimed };
		tidal.copy.do { |a|
			mapper.unmap(a);
			if (this.prMapperClaims) { mapper.unclaim(a) };
		};
		claimed = List.new;
	}

	// ------------------------------------------------------------ controllers

	useKtl { |name, desc| ^mapper !? { mapper.useKtl(name, desc) } }
	forgetKtl { |name| mapper !? { mapper.forgetKtl(name) } }
	availableKtls { ^mapper !? { mapper.availableKtls } ? [] }
	ktl { |name| ^mapper !? { mapper.ktl(name) } }
	ktlState { |name| ^mapper !? { mapper.ktlState(name) } ? \missing }
	ktls { ^mapper !? { mapper.ktls } ?? { IdentityDictionary.new } }
	findDevices { |protocols = #[\midi, \hid], post = true| ^mapper !? { mapper.findDevices(protocols, post) } ? [] }
	devices { |protocols = #[\midi, \hid]| ^mapper !? { mapper.devices(protocols) } ? [] }
	ktlOnDevice { |lookupName| ^mapper !? { mapper.ktlOnDevice(lookupName) } }
	suggestName { |device, desc| ^mapper !? { mapper.suggestName(device, desc) } }
	connect { |device, name, desc| ^mapper !? { mapper.connect(device, name, desc) } }
	isButton { |ktl, element| ^mapper !? { mapper.isButton(ktl, element) } }

	// ---------------------------------------------------------------- mapping

	// SuperDirtGUI's mappings, and Tidal's: the ones a session saves
	maps { ^mapper !? { mapper.maps.select { |m| this.prMine(m) } } ?? { List.new } }

	// Answers the MapperMap. address is SuperDirtGUI's - an SDGMidiTarget's, or
	// [\insert, where, kind, n, key]; lo and hi are in the target's own units
	// (nil: its whole range)
	map { |ktl, element, address, lo, hi, curve, invert, takeover, mode|
		var kind;
		if (mapper.isNil) { ^nil };
		address = address.asArray;
		kind = address.first !? (_.asSymbol);
		// a kind there is no longer (a file from a version with group tracks): skipped,
		// so the mappings after it still land
		if (SDGMidiTarget.kinds[kind].isNil) {
			"SuperDirtGUI midi: no such target %, mapping skipped".format(address.asCompileString).warn;
			^nil
		};
		address = this.prAddr(address);
		this.prClaim(address);
		^mapper.map(ktl, element, address, lo, hi, curve, invert, takeover, mode)
	}

	unmap { |address| mapper !? { mapper.unmap(this.prAddr(address)) } }
	unmapElement { |ktl, element|
		mapper !? {
			this.maps.select { |m| m.ktl == ktl.asSymbol and: { m.element == element.asSymbol } }
				.do { |m| mapper.remove(m) }
		}
	}
	remove { |map| mapper !? { mapper.remove(map) } }

	// SuperDirtGUI's mappings only: what a file of them starts with. The
	// controllers stay - other things may be mapped on them - and so do the
	// Tidal mappings made in the Mapper's own window or file
	clear {
		if (mapper.isNil) { ^this };
		this.cancelLearn;
		mapper.clearProvider(\sdg);
		this.prUnclaimAll;
	}

	mapFor { |address| ^mapper !? { mapper.mapFor(this.prAddr(address)) } }
	mapsOf { |ktl, element| ^mapper !? { mapper.mapsOf(ktl, element).select { |m| this.prMine(m) } } ? [] }

	// ---------------------------------------------------------------- the window

	// the Mapper's window: controllers, learn, every mapping
	gui { ^mapper !? { mapper.gui } }
	window { ^mapper !? { mapper.window } }

	// that window, on the mapping of this address
	edit { |address| this.gui !? { |w| w.select(this.prAddr(address)) } }

	// ---------------------------------------------------------------- learning

	learn { |address, action|
		if (this.class.isAvailable.not) {
			"SuperDirtGUI: MIDI learn needs the Modality toolkit and sc-mapper".warn; ^this
		};
		address = this.prAddr(address);
		mapper.learn(address, { |m| if (m.notNil) { this.prClaim(address) }; action.value(m) });
	}

	// only a learn that was for something of SuperDirtGUI's
	cancelLearn { if (this.prArmedHere) { mapper.cancelLearn } }

	isLearning { ^this.prArmedHere }

	// a learn for something of the mixer's, an insert's or a Tidal control: the
	// Mapper's own window arms Tidal controls too, so those count as well
	prArmedHere {
		var t = mapper !? { mapper.armed };
		^t.notNil and: { #[\sdg, \tidal].includes(t.providerKey) }
	}

	// what is waiting for the controller, as an SDGMidiTarget ([\insert, ...]
	// among them); nil when nothing of SuperDirtGUI's is
	armed {
		var a;
		if (this.prArmedHere.not) { ^nil };
		a = this.prStrip(mapper.armed.address);
		^if (SDGMidiTarget.kinds[a[0]].notNil) { try { SDGMidiTarget(sdg, a) } }
	}

	learnMode { ^mapper !? { mapper.learnMode } ? false }
	learnMode_ { |bool|
		if (mapper.isNil) { ^this };
		bool = bool == true;
		// remembered, so free turns off only a learn mode this turned on
		if (bool and: { mapper.learnMode.not }) { learnModeOn = true };
		mapper.learnMode = bool;
		if (bool.not) { learnModeOn = false };
	}

	// ------------------------------------------------------------------- Tidal

	sendTidal { |name, value| mapper !? { mapper.sendTidal(name, value) } }
	tidalValues { ^mapper !? { mapper.tidalValues } ?? { IdentityDictionary.new } }
	tidalPort_ { |port| this.class.tidalPort = port; mapper !? { mapper.tidalPort = port } }

	// -------------------------------------------------------------------- code

	// the mappings as code that makes them again: what midi.scd holds
	code {
		var lines = List[
			"// SuperDirtGUI MIDI mappings - run it (the whole file) to put them back",
			"// ~sdg.midi.map(ktl, element, target, lo, hi, curve:, invert:, takeover:, mode:) - see SDGMidi's help",
			"~sdg.midi.clear;"
		];
		var maps = this.maps, used = maps.collect(_.ktl).asSet;
		this.ktls.keys.asArray.sort.do { |k|
			if (used.includes(k)) {
				lines.add("~sdg.midi.useKtl(%, %);".format(this.class.codeOf(k), this.ktls[k].asCompileString))
			};
		};
		maps.do { |m| lines.add(this.lineOf(m)) };
		^lines.join("\n") ++ "\n"
	}

	// one mapping as the line midi.scd holds for it: ~sdg.midi.map(...), its
	// address SuperDirtGUI's (no \sdg in front)
	lineOf { |map| ^map.asCode("~sdg.midi", this.prStrip(map.target.address)) }

	// the code made first, written beside the file and moved over it: a failure
	// leaves the file as it was
	save { |path|
		var text, tmp, f;
		path = path.standardizePath;
		text = this.code;
		tmp = path ++ ".writing";
		f = File(tmp, "w");
		if (f.isOpen.not) { "SuperDirtGUI: could not write %".format(tmp).warn; ^false };
		f.write(text);
		f.close;
		if (File.fileSize(tmp) != text.size) {
			"SuperDirtGUI: % came out short; % is as it was".format(tmp, path).warn;
			File.delete(tmp);
			^false
		};
		if ("mv -f % %".format(tmp.shellQuote, path.shellQuote).systemCmd != 0) {
			"SuperDirtGUI: could not replace % (the new text is in %)".format(path, tmp).warn;
			^false
		};
		^true
	}

	// a file of mappings, in place of the ones there are: an empty file, or one
	// that is not there, clears them. Answers false when the file does not run
	load { |path|
		path = path.standardizePath;
		if (File.exists(path).not) { this.clear; ^true };
		^this.loadCode(File.readAllString(path), path)
	}

	// the mappings saved with another session, in place of these; the rest of
	// the mixer stays as it is
	loadSession { |name|
		if (SDGSession.exists(name).not) { "SuperDirtGUI: no session called %".format(name.asCompileString).warn; ^false };
		^this.load(SDGSession.midiPathOf(name))
	}

	// the file speaks of ~sdg: this one, whatever the environment holds
	loadCode { |text, where = "the mappings"|
		if (text.isNil or: { text.every(_.isSpace) }) { this.clear; ^true };
		if (mapper.isNil) { ^false };
		if (thisProcess.interpreter.compile(text).isNil) {
			"SuperDirtGUI: % does not compile".format(where).warn; ^false
		};
		this.clear;
		^mapper.loadCode(text, where, (sdg: sdg, dirt: sdg.dirt))
	}

	// ---------------------------------------------------------------------------

	// SuperDirtGUI's mappings go (midi.scd has them); the Mapper's own stay. A
	// learn mode this turned on goes off, and a learn armed for the mixer
	free {
		if (mapper.isNil) { ^this };
		if (learnModeOn and: { mapper.learnMode }) { mapper.learnMode = false };
		learnModeOn = false;
		this.clear;
		mapper.removeDependant(this);
		if (mapper.providers[\sdg] === provider) { mapper.unregister(\sdg) };
		provider.free;
		mapper = nil;
	}
}
