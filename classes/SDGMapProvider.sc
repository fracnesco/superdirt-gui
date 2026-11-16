// =====================================================================
// SDGMapProvider - SuperDirtGUI as the Mapper sees it (the sc-mapper
// extension): everything of the mixer a controller can move, under the
// provider key \sdg
//
//   Mapper.default.map(\m1, \sl_1, [\sdg, \fader, 0]);
//   Mapper.default.map(\m1, \kn_1_1, [\sdg, \insert, 'orbit 0', \growl, 0, \drive1]);
//
// The paths are SDGMidiTarget's addresses, as they always were - [\fader, 0],
// [\param, 0, effect, param], [\send, 0, \A] ... - and one more, an insert's
// own parameter:
//
//   [\insert, where, kind, n, key]
//
// where is where the insert sits ('orbit 0', 'orbit 0 dirt_reverb pre',
// 'return A', 'master'), kind what it is (\eq, \compressor, \growl ...), n
// which one of that kind there, counting from 0 in the order the signal
// takes, and key one of the effect's own *mapParams (sc-eq). Two inserts of
// one kind in one place that swap places swap their mappings.
//
// SuperDirtGUI's sessions save its mappings (midi.scd), so the mapper's own
// file leaves them out.
// =====================================================================

SDGMapProvider {
	var <sdg;

	*new { |sdg| ^super.newCopyArgs(sdg).init }

	init { sdg.addDependant(this) }

	free { sdg.removeDependant(this) }

	mapLabel { ^"superdirt gui" }
	mapsSavedElsewhere { ^true }

	// the mixer changed: what there is to map may have, and the LEDs of
	// buttons on mutes and solos want the new state
	update { |who, what|
		if (who !== sdg) { ^this };
		if (#[\inserts, \returns, \tracks, \session, \tree].includes(what)) { this.changed(\mapTargets) };
		if (#[\mixer, \returns].includes(what)) { this.changed(\values) };
	}

	// ------------------------------------------------------------ one target

	mapTargetAt { |path|
		var kind, t;
		path = path.asArray;
		if (path[0] == \insert) { ^this.prInsertTarget(path) };
		kind = SDGMidiTarget.kinds[path[0]];
		// \tidal is the mapper's own, not the mixer's
		if (kind.isNil or: { path[0] == \tidal } or: { path.size != (kind[\args].size + 1) }) { ^nil };
		t = SDGMidiTarget(sdg, path);
		if (t.exists.not) { ^nil };
		^this.prDescribe(t)
	}

	prDescribe { |t|
		^(
			path: t.address,
			label: t.label,
			kind: case { t.isToggle } { \toggle } { t.isTrigger } { \trigger } { \knob },
			spec: t.spec,
			range: t.range,
			group: this.prGroup(t),
			get: { t.value },
			set: { |v| t.value = v },
			trigger: { t.trigger }
		)
	}

	prGroup { |t|
		^switch (t.kind,
			\play, { "explorer" },
			\masterLevel, { "master" },
			\returnLevel, { "return %".format(t.address[1]) },
			\returnMute, { "return %".format(t.address[1]) },
			\returnSolo, { "return %".format(t.address[1]) },
			\returnParam, { "return %".format(t.address[1]) },
			\param, { "orbit %/%".format(t.address[1], SDGMidiTarget.effectLabel(t.address[2])) },
			\trackLevel, { "orbit %/%".format(t.address[1], SDGMidiTarget.effectLabel(t.address[2])) },
			{ "orbit %".format(t.address[1]) }
		)
	}

	// --------------------------------------------------------------- inserts

	// where an insert sits, as one name: a track's insert says the track and
	// the side of its effect as well
	*placeOf { |insert|
		var w = insert.where.asString;
		if (insert.track.notNil and: { insert.track.isKindOf(SDGBusTrack).not }) {
			w = w + (insert.track.tryPerform(\name) ? "") + (insert.place ? "");
		};
		^w.asSymbol
	}

	// inserts that have an effect of their own to map (an insight and a VST do not)
	prInserts { ^(try { sdg.allInserts } ? []).select { |x| x.unit.notNil } }

	// [where, kind, n] of an insert
	insertId { |insert|
		var place = this.class.placeOf(insert);
		var same = this.prInserts.select { |x| (x.kind == insert.kind) and: { this.class.placeOf(x) == place } };
		^[place, insert.kind, same.indexOf(insert) ? 0]
	}

	insertAt { |place, kind, n|
		place = place.asSymbol; kind = kind.asSymbol;
		^this.prInserts.select { |x| (x.kind == kind) and: { this.class.placeOf(x) == place } }[n.asInteger]
	}

	prInsertTarget { |path|
		var insert, name, units = \MapperUnits.asClass;
		if (path.size != 5 or: { units.isNil }) { ^nil };
		insert = this.insertAt(path[1], path[2], path[3]);
		if (insert.isNil) { ^nil };
		name = this.prInsertName(insert, path[3]);
		^units.describe(insert.unit, path[4], name, name, path)
	}

	prInsertName { |insert, n|
		^"% %%".format(this.class.placeOf(insert), insert.shortLabel, if (n > 0) { " " ++ (n + 1) } { "" })
	}

	// a knob in an insert's own window: what its parameter is called here
	mapAddressOf { |unit, key|
		var insert = this.prInserts.detect { |x| x.unit === unit };
		^insert !? { [\insert] ++ this.insertId(insert) ++ [key.asSymbol] }
	}

	// ------------------------------------------------------------ everything

	mapTargets {
		var out = List.new, add, units = \MapperUnits.asClass;
		add = { |address| this.mapTargetAt(address) !? { |d| out.add(d) } };
		(sdg.dirt.orbits ? []).do { |orbit|
			var i = orbit.orbitIndex;
			[\fader, \mute, \solo].do { |k| add.([k, i]) };
			(sdg.returns ? []).do { |r| add.([\send, i, r.letter]) };
			(try { sdg.tracksOf(i) } ? []).do { |t| add.([\trackLevel, i, t.name]) };
			orbit.globalEffects.do { |fx|
				if (SDGWindow.isHiddenEffect(fx.name).not) {
					fx.paramNames.asArray.do { |param| add.([\param, i, fx.name, param]) };
				};
			};
		};
		(sdg.returns ? []).do { |r|
			[\returnLevel, \returnMute, \returnSolo].do { |k| add.([k, r.letter]) };
		};
		add.([\masterLevel]);
		add.([\play]);
		if (units.notNil) {
			this.prInserts.do { |insert|
				var id = this.insertId(insert), name = this.prInsertName(insert, id[2]);
				units.describeAll(insert.unit, name, name, { |key| [\insert] ++ id ++ [key] }).do { |d| out.add(d) };
			};
		};
		^out.asArray
	}
}
