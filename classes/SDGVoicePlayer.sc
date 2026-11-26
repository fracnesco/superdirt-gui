// =====================================================================
// SDGVoicePlayer - what a synth's window (sc-synth-kit's SynthVoiceWindow)
// plays through inside SuperDirtGUI: \dirt events into an orbit, the synth's
// presets as SuperDirt holds them (SuperDirtGUI:savePreset and the rest), the
// orbit's meter, and the sound as a line of Tidal.
//
//   SDGVoicePlayer(~sdg, \sdgkick);       // what SDGWindow:openSynthWindow opens a window with
//
// A synth that is a voice class (sc-drum-machine's DMKick for sdgkick) shows its
// class's panel; any other its panels/<synth>.scd here, or one from its header.
// sc-synth-kit is looked up by name: without it there is no window.
// =====================================================================

SDGVoicePlayer {
	var <sdg, <name, <output = 0, meterFunc;

	*new { |sdg, name| ^super.newCopyArgs(sdg, name.asSymbol).init }

	init { sdg.addDependant(this) }

	title { ^name.asString }
	desc { ^SynthDescLib.global[name] }
	notes { ^sdg.notes(\synths, name) }
	// a drum lasts as long as it rings (useSynthDefSustain, which SuperDirt turns into a function);
	// a voice class says so itself. A number there is a ringing preset of a pitched voice (presetLength)
	isDrum {
		var voice = \SynthVoice.asClass !? { |c| c.named(name) };
		^voice !? { voice.isDrum } ?? { (sdg.presetsOf(name).first ? ())[\unitDuration].isKindOf(AbstractFunction) }
	}

	// the voice class's panel, else panels/<name>.scd here, else nil (the window makes one)
	panel {
		var voice = \SynthVoice.asClass !? { |c| c.named(name) };
		var file = if(voice.notNil) { voice.panelFile } { sdg.path +/+ "panels" +/+ name.asString ++ ".scd" };
		var p;
		if(File.exists(file).not) { ^nil };
		p = try { file.load } { |err| "SDGVoicePlayer: % - %".format(file.basename, err.errorString).warn; nil };
		^if(p.isKindOf(Dictionary)) { p.as(Event) }
	}

	// ----- presets, as SuperDirt holds them

	presetNames { ^sdg.presetNames(name) }
	presetValues { |i| ^sdg.presetValues(name, i) }
	hasOwnPresets { ^sdg.hasOwnPresets(name) }

	// how long preset i's note lasts when nothing says otherwise: a ringing preset's unitDuration, or nil
	presetLength { |i| ^(sdg.presetsOf(name)[i ? 0] ? ())[\unitDuration] !? { |u| if(u.isNumber) { u } } }
	savePreset { |str, values| ^sdg.savePreset(name, str, values) }
	removePreset { |i| ^sdg.removePreset(name, i) }
	restorePresets { sdg.restoreFilePresets(name) }

	// SuperDirtGUI's notifications, as a player's
	update { |object, what ... args|
		if(what == \presets and: { args[0].asSymbol == name }) { this.changed(\presets, name) };
		if(what == \cmdPeriod) { this.changed(\cmdPeriod) };
	}

	// ----- playing

	outputs { ^sdg.dirt.orbits.collect { |o, i| "orbit " ++ i } }
	output_ { |i| output = (i ? 0).clip(0, sdg.dirt.orbits.size - 1) }

	play { |values, n, note, sustain|
		var e = (type: \dirt, dirt: sdg.dirt, s: name, orbit: output, note: note ? 0, sustain: sustain ? 1);
		if(this.presetNames.notEmpty) { e[\n] = n ? 0 };
		values.keysValuesDo { |k, v| if(v.isNumber) { e[k] = v } };
		^e.play
	}

	codeLabel { ^"copy tidal" }

	// the sound as a line of Tidal: the preset, the note, the sustain if changed, the controls moved
	codeFor { |n, note, sustain, changed|
		var code = "d1 $ s \"%\"".format(if(this.presetNames.notEmpty and: { n > 0 }) { "%:%".format(name, n) } { name });
		if(note != 0) { code = code ++ " # note " ++ SDGWindow.tidalNumber(note) };
		sustain !? { code = code ++ " # sustain " ++ SDGWindow.tidalNumber(sustain) };
		changed.keys.asArray.sort.do { |k| code = code ++ " # pF \"%\" %".format(k, SDGWindow.tidalNumber(changed[k])) };
		^code
	}

	edit { sdg.sourceFile(\synths, name) !? { |f| SDGWindow.openCode(f, sdg) } }

	// ----- the meter: the orbit's /rms (dirt_rms), [peakL, rmsL, peakR, rmsR]

	startMeter { |func|
		this.stopMeter;
		meterFunc = OSCFunc({ |msg|
			if(msg[2].asInteger == output) { func.value([msg[3] ? 0, msg[4] ? 0, msg[5] ? msg[3] ? 0, msg[6] ? msg[4] ? 0]) }
		}, '/rms', sdg.dirt.server.addr).fix;
	}

	stopMeter { meterFunc !? (_.free); meterFunc = nil }

	free { this.stopMeter; sdg.removeDependant(this) }
}
