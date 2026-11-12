// =====================================================================
// SDGSettings - SuperDirtGUI's preferences on this computer, kept between
// runs in one file: <folder>/settings.scd, an Event as code
//
//   SDGSettings.at(\sleepAfter, 4);     // the value, or the default
//   SDGSettings.put(\sleepAfter, 10);   // written at once
//   SDGSettings.folder.openOS;
//
// Not in a session: a session is the mixer, these are how the machine
// runs it. Checks set SDGSettings.folder to their scratchpad, so the
// user's own file is never touched.
// =====================================================================

SDGSettings {
	classvar folder, cache;
	classvar refused;		// settings files no copy could be kept of: not written this session

	*folder { ^folder ?? { Platform.userAppSupportDir +/+ "superdirt-gui-settings" } }
	*folder_ { |path| folder = path; cache = nil }
	*path { ^this.folder +/+ "settings.scd" }

	*all { ^cache ?? { cache = this.prRead } }
	*at { |key, default| ^this.all[key] ? default }
	*put { |key, value| this.all.put(key, value); this.prWrite }

	*prRead {
		var path = this.path, tmp = path ++ ".tmp", value, fromTmp;
		value = this.prReadFile(path);
		if(value.notNil) { ^value };
		// a write cut short: the whole new file is the .tmp
		fromTmp = this.prReadFile(tmp);
		if(fromTmp.notNil) {
			if(File.exists(path) and: { this.prKeepAside(path).isNil }) { ^fromTmp };
			"SuperDirtGUI: the settings in % taken from %, a write cut short".format(path, tmp).warn;
			this.prPlace(tmp, path, fromTmp.size);
			^fromTmp
		};
		// kept aside before the next put writes over it with one key
		if(File.exists(path)) { this.prKeepAside(path) };
		^()
	}

	// the Dictionary a settings file holds, or nil
	*prReadFile { |path|
		var value;
		if(File.exists(path).not) { ^nil };
		value = try { File.readAllString(path).interpret };
		^if(value.isKindOf(Dictionary)) { value } { nil }
	}

	// an unreadable settings.scd: copied aside, left where it is for the next
	// write to replace; with no copy, nothing is written over it this session
	*prKeepAside { |path|
		var aside = this.keepAside(path);
		if(aside.notNil) {
			"SuperDirtGUI: could not read the settings in % - using the defaults; the file is kept as %".format(path, aside).warn;
		} {
			refused = (refused ?? { Set.new }).add(path);
			"SuperDirtGUI: could not read the settings in % and could not copy it - using the defaults, and not saving them this session".format(path).warn;
		};
		^aside
	}

	// path copied to path.unreadable (.unreadable2, 3 ... if taken), the
	// original left in place. Answers the copy - the newest one already there
	// when it holds the same text - or nil when no copy could be made.
	// SDGSampleTags keeps a damaged tags.tsv the same way
	*keepAside { |path|
		var text = try { File.readAllString(path) }, aside = path ++ ".unreadable", last, n = 1;
		if(text.isNil) { ^nil };
		while { File.exists(aside) } { last = aside; n = n + 1; aside = path ++ ".unreadable" ++ n };
		if(last.notNil and: { File.readAllString(last) == text }) { ^last };
		if((try { File.copy(path, aside); true } ? false)
			and: { File.exists(aside) } and: { File.readAllString(aside) == text }) { ^aside };
		^nil
	}

	// tmp over path once it reads back with size keys, tmp deleted once path
	// does too (File.copy cannot write over a file)
	*prPlace { |tmp, path, size|
		var whole = { |p| this.prReadFile(p) !? { |v| v.size == size } ? false };
		if(whole.(tmp).not) {
			^"SuperDirtGUI: % came out short - % left as it was".format(tmp, path).warn
		};
		try {
			if(File.exists(path)) { File.delete(path) };
			File.copy(tmp, path);
		} {
			^"SuperDirtGUI: could not write the settings to % - they are in %".format(path, tmp).warn
		};
		if(whole.(path).not) {
			^"SuperDirtGUI: % came out short - the whole settings are in %".format(path, tmp).warn
		};
		File.delete(tmp);
	}

	*prWrite {
		var path = this.path, tmp = path ++ ".tmp", file, all = this.all;
		if(refused.notNil and: { refused.includes(path) }) { ^this };
		File.mkdir(this.folder);
		file = File(tmp, "w");
		if(file.isOpen.not) {
			^"SuperDirtGUI: could not write the settings to %".format(tmp).warn
		};
		file.write("// SuperDirtGUI settings, written by its settings window\n");
		file.write(all.asCompileString ++ "\n");
		file.close;
		this.prPlace(tmp, path, all.size);
	}
}
