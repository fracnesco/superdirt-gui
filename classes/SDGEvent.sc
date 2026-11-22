// SDGEvent - the \sdg event type: a Pbind's events into SuperDirt.
//
// Put \type, \sdg in a Pbind and every key is a Tidal word: \s, \n, \note,
// \gain, \pan, \orbit, \legato, \speed, \sdgcomb ... the same names, the same
// meanings (examples/pdef). It is there as soon as the class library is
// compiled: nothing to load, whatever file SuperDirt was started from. That
// matters because SuperCollider plays an event whose type it does not know as
// a plain note, with the default synth and no error.
//
// It is SuperDirt's own \dirt event type with four things put right for
// sequencing from SuperCollider:
//
// - time. A Pbind counts in beats, SuperDirt in seconds. \dirt hands the
//   beats on as they are, so at 120 bpm every note lasted twice as long as
//   written. Here a step's length is beats / tempo, and \legato means what
//   it means in Tidal: a part of the step.
// - cycles. \cps is the clock's tempo over \beatsPerCycle (4 by default: a
//   cycle is a bar), so whatever counts in cycles - unit "c", sdgrolltime,
//   sdghold, a synced delay - follows the clock.
// - level. \dirt sends Event's default amp, 0.1, where Tidal's events carry
//   SuperDirt's 0.4: everything came out 12 dB quieter than from Tidal. Here
//   amp is 0.4 unless a pattern sets it; use \gain, as in Tidal.
// - pitch and timing. \degree, \scale, \root, \mtranspose work as in any
//   Pbind (they become \note), and \timingOffset (beats) and \lag (seconds)
//   move an event late, which is how swing is written.
//
// The SuperDirt instance is \dirt in the event, else the one the last
// SuperDirtGUI was made with, else SuperDirt.default, else ~dirt. Rests are
// Rest() or the symbols \r and \rest, as in any Pbind.

SDGEvent {

	classvar dropped, pitchKeys;

	*initClass {
		Class.initClassTree(Event);
		Class.initClassTree(DirtEventTypes);
		// keys that are the Pbind's own business: SuperDirt would read them as its own
		dropped = #[
			\type, \server, \dur, \stretch, \tempo, \beatsPerCycle, \timingOffset, \lag,
			\degree, \scale, \root, \mtranspose, \gtranspose, \ctranspose, \stepsPerOctave,
			\octaveRatio
		];
		pitchKeys = #[\degree, \root, \mtranspose, \gtranspose, \ctranspose];
		Event.addEventType(\sdg, { |server| this.prPlay(currentEnvironment, server) },
			(amp: 0.4, beatsPerCycle: 4));
	}

	// the SuperDirt an event plays: never one that has not been started
	*dirtFor { |event|
		var dirt = event[\dirt] ?? { SuperDirtGUI.current !? (_.dirt) }
			?? { SuperDirt.default } ?? { topEnvironment[\dirt] };
		if(dirt.isNil) {
			Error("\\sdg event: no SuperDirt found - start it and make SuperDirtGUI(~dirt) first").throw
		};
		if(dirt.orbits.isNil) {
			Error("\\sdg event: SuperDirt has no orbits yet - it is still starting (~dirt.start)").throw
		};
		^dirt
	}

	*prPlay { |env, server|
		var tempo = thisThread.clock.tryPerform(\tempo) ? 1;   // beats per second
		var own = env.keys;
		var dirt = this.dirtFor(env);
		var e = Event.new(own.size + 8);

		own.do { |key| if(dropped.includes(key).not) { e.put(key, env.at(key)) } };

		// a scale degree becomes a note, worked out the way any Pbind does it
		if(pitchKeys.any { |key| own.includes(key) }) {
			e[\note] = env.use { ~note.value + ~gtranspose + ~root + ~ctranspose }
		};
		e[\dirt] = dirt;
		e[\type] = \dirt;
		e[\delta] = env.delta / tempo;
		e[\cps] = env[\cps] ?? { tempo / (env[\beatsPerCycle] ? 4) };
		e[\amp] = (env[\amp] ? 0.4).value;
		e[\latency] = (env[\latency] ?? { dirt.server.latency }) + (env[\lag] ? 0)
			+ ((env[\timingOffset] ? 0) / tempo);
		// looked up now: SuperDirt's type may have been replaced since the library compiled
		e.use { Event.partialEvents.playerEvent.eventTypes[\dirt].value(server) }
	}
}
