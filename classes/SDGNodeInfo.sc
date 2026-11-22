// =====================================================================
// SDGNodeInfo - what SuperDirtGUI's nodes are, for ServerPanel's node tree
//
// ServerPanel's node tree (SPTree, the sc-server-panel quark) has an
// inspector that says what a node is. It knows an Ndef, SuperDirt's orbits
// and their effects; this tells it the rest from SuperDirtGUI's own model:
// which synth is an orbit's fader, which insert (its kind, track, place,
// Tidal name), a track's send and return, a send into a return, a return's
// or the master's out, an orbit's sleep watcher - and for the synths of an
// event, which content file made them (a synth, a sample player, a
// module). Busses get names too: a track's, a return's, an orbit's tap.
//
// SuperDirtGUI makes one while it runs, when ServerPanel is installed, and
// removes it in free. ServerPanel is looked up by name: without it this
// does nothing.
//
//   ~sdg.showNode(~sdg.insertsOf(0)[0].node.nodeID);   // the tree, on an insert
//   ~sdg.nodeInfo.describe((id: 1234, kind: \synth, def: \sdgacid, path: []));
// =====================================================================

SDGNodeInfo {
	var <sdg, describer, namer, labeller, map, mapTime = -inf;

	*new { |sdg| ^super.newCopyArgs(sdg).init }

	// nil for a ServerPanel from before its tree had describers: the same as none
	*treeClass {
		var cls = \SPTree.asClass;
		^if (cls.notNil and: { cls.respondsTo(\describers) and: { cls.respondsTo(\busNamers) } }) { cls }
	}

	init {
		var cls = this.class.treeClass;
		if (cls.isNil) { ^this };
		describer = { |server, node| if (server == sdg.dirt.server) { this.describe(node) } };
		namer = { |server, rate, index| if (server == sdg.dirt.server) { this.busName(rate, index) } };
		labeller = { |server, labels| if (server == sdg.dirt.server) { this.label(labels) } };
		cls.describers.addFirst(describer);
		cls.busNamers.addFirst(namer);
		cls.labellers.add(labeller);
		// SuperDirt.start sets no SuperDirt.default: tell the tree which one this is
		if (cls.respondsTo(\dirts)) { cls.dirts.add(sdg.dirt) };
	}

	free {
		this.class.treeClass !? { |cls|
			cls.describers.remove(describer);
			cls.busNamers.remove(namer);
			cls.labellers.remove(labeller);
			if (cls.respondsTo(\dirts)) { cls.dirts.remove(sdg.dirt) };
		};
		describer = namer = labeller = nil;
	}

	// ----- groups

	label { |labels|
		sdg.returnGroup !? { |g| labels[g.nodeID] = "SuperDirtGUI returns" };
		sdg.returnHeads !? { |g| labels[g.nodeID] = "return heads" };
		sdg.masterGroup !? { |g| labels[g.nodeID] = "SuperDirtGUI master" };
	}

	// ----- nodes

	// what a node is: an Event for SPTree's describers, or nil
	describe { |node|
		var id = node[\id], def = (node[\def] ? "").asString, entry, orbit;
		entry = this.prMap[id];
		if (entry.notNil) { ^entry };
		case
		{ def.beginsWith("sdg_sleepwatch") } {
			^(name: "orbit %'s sleep watcher".format(this.prControl(node, \orbitIndex) ? "?"),
				text: "listens to the orbit's busses and reports the last sound, so the orbit can sleep later than SuperDirt's 4 s, or not at all (settings)")
		}
		{ def.beginsWith(SDGBusTrack.headName.asString) } {
			^(name: "a return's head", text: "what the orbits sent into a return, with last block's feedback from the others")
		};
		// a synth of one event: the content file it came from
		orbit = (sdg.dirt.orbits ? []).detect { |o| node[\path].includes(o.group) };
		if (orbit.notNil and: { node[\kind] == \synth }) { ^this.prEventSynth(def, orbit) };
		^nil
	}

	prEventSynth { |def, orbit|
		var file, player, module;
		file = sdg.sourceFile(\synths, def.asSymbol);
		if (file.notNil) {
			^(name: "synth % (an event)".format(def), file: file,
				text: "a synth of SuperDirtGUI's, played by one event on orbit %: s \"%\"".format(orbit.orbitIndex, def))
		};
		player = sdg.samplePlayers.detect { |p| def.beginsWith(p.defPrefix.asString ++ "_") };
		if (player.notNil) {
			^(name: "sample player % (an event)".format(player.name), file: sdg.sourceFile(\players, player.name),
				text: "reads one sample for one event on orbit % - # player \"%\"".format(orbit.orbitIndex, player.name))
		};
		module = sdg.moduleNames.detect { |m| def.beginsWith(m.asString) };
		if (module.notNil) {
			^(name: "module % (an event)".format(module), file: sdg.sourceFile(\modules, module),
				text: "an effect on one event on orbit %, switched on by # %".format(orbit.orbitIndex, module))
		};
		^nil
	}

	prControl { |node, name|
		^(node[\controls] ? []).detect { |p| p[0] == name } !? { |p| p[1] !? { |v| if (v.isNumber) { v.asInteger } { v } } }
	}

	// nodeID -> Event for every synth of the mixer, made again at most four
	// times a second (the tree asks for every row it draws)
	prMap {
		if ((Main.elapsedTime - mapTime) < 0.25 and: { map.notNil }) { ^map };
		mapTime = Main.elapsedTime;
		map = IdentityDictionary.new;
		try {
			(sdg.dirt.orbits ? []).do { |orbit| this.prMapOrbit(orbit) };
			sdg.allInserts.do { |ins| ins.node !? { |n| map[n.nodeID] = map[n.nodeID] ?? { this.insertEntry(ins) } } };
			sdg.busTracks.do { |t| this.prMapBusTrack(t) };
			sdg.sleep.watchers.do { |syn, i|
				syn !? { map[syn.nodeID] = (name: "orbit %'s sleep watcher".format(i),
					text: "listens to the orbit's busses and reports the last sound, so the orbit can sleep later than SuperDirt's 4 s, or not at all (settings)") }
			};
		};
		^map
	}

	prMapOrbit { |orbit|
		var i = orbit.orbitIndex, tracks = sdg.tracksOf(i), inserts = sdg.allInserts;
		orbit.globalEffects.do { |fx|
			var id = fx.synth !? (_.nodeID), name = fx.name.asString, track, ins, ret, entry;
			if (id.notNil) {
				case
				{ fx.name == SuperDirtGUI.faderEffectName } {
					entry = (name: "orbit %'s fader".format(i), where: "orbit %, the end of its chain".format(i),
						text: "SuperDirtGUI's fader: level, mute and solo; it also feeds the orbit's tap bus (the recorder). The meters read after it")
				}
				{ (ins = inserts.detect { |x| x.fx === fx }).notNil } { entry = this.insertEntry(ins) }
				{ (track = tracks.detect { |t| t.sendFx === fx }).notNil } {
					entry = (name: "track %'s send".format(track.shortName), where: "orbit %".format(i),
						text: "copies the orbit's dry signal onto the track's bus, before its pre inserts and its effect")
				}
				{ (track = tracks.detect { |t| t.returnFx === fx }).notNil } {
					entry = (name: "track %'s return".format(track.shortName), where: "orbit %".format(i),
						text: "brings the track back into the orbit, with the track's fader and meter")
				}
				{ (ret = sdg.returns.detect { |r| r.sendFxs[i] === fx }).notNil } {
					entry = (name: "orbit %'s send to %".format(i, ret.shortName), where: "orbit %, before its fader".format(i),
						text: "what this orbit sends into %, at the level of its send knob".format(ret.shortName))
				}
				{ (track = tracks.detect { |t| t.fx === fx }).notNil } {
					entry = (name: "effect %".format(track.shortName), where: "orbit %, on its track".format(i),
						file: sdg.sourceFile(\effects, fx.name),
						text: "a global effect on its own track: Tidal's parameters set it on every event of orbit %".format(i))
				};
				entry !? { map[id] = entry };
			}
		}
	}

	prMapBusTrack { |t|
		var nodes = t.nodes, insertNodes = t.inserts.collect(_.node).reject(_.isNil);
		nodes.do { |n, k|
			if (insertNodes.includes(n).not and: { map[n.nodeID].isNil }) {
				map[n.nodeID] = if (k == (nodes.size - 1)) {
					(name: "%'s out".format(t.shortName), where: t.shortName,
						text: "% : fader, meter, limiter and where it goes (the master or a bus)".format(t.shortName))
				} {
					(name: "% into a return".format(t.shortName), where: t.shortName,
						text: "a send from % into another return".format(t.shortName))
				}
			}
		}
	}

	// what an insert's node is
	insertEntry { |ins|
		var where = case
		{ ins.track.isKindOf(SDGTrack) } {
			"orbit %, % track %".format(ins.orbitIndex, if (ins.place == \post) { "after the effect of" } { "before the effect of" }, ins.track.shortName)
		}
		{ ins.track.notNil } { ins.track.shortName }
		{ true } { "orbit %, after its tracks".format(ins.orbitIndex) };
		var unitFile = ins.unit !? { |u| u.class.filenameSymbol.asString };
		var notes = [
			if (ins.label != ins.where) { ins.label },
			if (ins.enabled.not) { "bypassed" },
			if (ins.listening) { "listening to Tidal as s \"%\"".format(ins.tidalName) }
		].reject(_.isNil);
		^(name: "% insert".format(ins.shortLabel), where: where,
			text: if (notes.notEmpty) { notes.join(", ") },
			file: unitFile,
			actions: [["open window", { { ins.gui }.defer }]])
	}

	// ----- busses

	busName { |rate, index|
		var pairs;
		if (rate != \audio) { ^nil };
		pairs = List.new;
		(sdg.dirt.orbits ? []).do { |o|
			var i = o.orbitIndex;
			sdg.tapBusOf(i) !? { |b| pairs.add([b, "orbit % tap".format(i)]) };
			sdg.tracksOf(i).do { |t|
				pairs.add([t.inBus, "track % in (orbit %)".format(t.shortName, i)]);
				pairs.add([t.outBus, "track % out (orbit %)".format(t.shortName, i)]);
			};
		};
		sdg.busTracks.do { |t|
			pairs.add([t.inBus, "% in".format(t.shortName)]);
			t.tapBus !? { |b| pairs.add([b, "% tap".format(t.shortName)]) };
			if (t.respondsTo(\fbBus)) { t.fbBus !? { |b| pairs.add([b, "% feedback".format(t.shortName)]) } };
		};
		pairs.do { |p|
			var b = p[0];
			if (b.isKindOf(Bus) and: { index >= b.index } and: { index < (b.index + b.numChannels) }) {
				^p[1] ++ if (index > b.index) { " + %".format(index - b.index) } { "" }
			}
		};
		^nil
	}
}
