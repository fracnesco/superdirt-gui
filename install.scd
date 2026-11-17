// Install every optional quark SuperDirtGUI can use, in one go.
// Evaluate the first block, wait for the post window to say what it did, then
// recompile the class library (Language -> Recompile Class Library,
// ctrl/cmd + shift + L). The second block checks what you have. A quark
// whose classes are already there (installed, or linked into Extensions
// from a clone) is left alone, so running it twice is safe.
//
// Nothing here is required: without a quark its menu entry is greyed out or
// its insert kind is not listed, and the rest works the same
// (docs/requirements.md has the table). Each line is one quark; delete the
// ones you do not want. Each install clones a repository with git, so git
// has to be on the machine, and a few of them take a moment.
//
// What they are:
//   SampleEditor  the sample editor, and the analysis behind the explorer's
//                 bpm, key and tags (SuperDirtGUI depends on it, so a fresh
//                 install has it; an older install updated with
//                 Quarks.update does not - this line puts it in)
//   BusManager    names the orbit busses, an output menu on each strip
//   BusRecorder   the recorder button: a file per orbit and return
//   DigitDrag     number boxes drag by the digit under the pointer
//   ServerPanel   the server window, frequency scope, level meters and node tree
//   ParaEQ, Compressor, Insight   the eq, compressor and meter inserts
//   FxKit and Growl, Tunnel, Smear, Cloud, Stammer, Sympathy, Spiral
//                 the creative inserts (each pulls FxKit and ParaEQ in)
//   Reverbs       four reverb inserts: Hall, Plate, Coil, Shimmer (on FxKit too)
//   Imager        a stereo imager insert in up to four bands (on FxKit too)
//   Modality-toolkit   MIDI controllers on the mixer (~sdg.midi)
//   sc-mapper          the mapper behind ~sdg.midi (../sc mapper, or its quark):
//                      without it there is no controller mapping
//
// Not quarks, so not here: VSTPlugin, sc3-plugins and mi-UGens are server
// plugins you download and copy into the Extensions folder by hand -
// docs/requirements.md, "Plugins".

(
// [where it comes from, a class it defines]: a quark whose class is already
// compiled - installed before, or linked into Extensions by its install.scd -
// is skipped, since a second copy would stop the class library compiling
var quarks = [
	["https://github.com/fracnesco/superdirt-gui.git", \SuperDirtGUI],
	["https://github.com/fracnesco/sc-sample-editor.git", \SampleEditor],
	["https://github.com/fracnesco/sc-bus-manager.git", \BusManager],
	["https://github.com/fracnesco/sc-recorder.git", \BusRecorder],
	["https://github.com/fracnesco/sc-digit-drag.git", \DigitDrag],
	["https://github.com/fracnesco/sc-server-panel.git", \ServerPanel],
	["https://github.com/fracnesco/sc-fx-kit.git", \FxUnit],		// what every effect stands on
	["https://github.com/fracnesco/sc-eq.git", \ParaEQ],
	["https://github.com/fracnesco/sc-compressor.git", \Compressor],
	["https://github.com/fracnesco/supercollider-insight-meter.git", \Insight],
	["https://github.com/fracnesco/sc-growl.git", \Growl],
	["https://github.com/fracnesco/sc-tunnel.git", \Tunnel],
	["https://github.com/fracnesco/sc-smear.git", \Smear],
	["https://github.com/fracnesco/sc-cloud.git", \Cloud],
	["https://github.com/fracnesco/sc-stammer.git", \Stammer],
	["https://github.com/fracnesco/sc-sympathy.git", \Sympathy],
	["https://github.com/fracnesco/sc-spiral.git", \Spiral],
	["https://github.com/fracnesco/sc-reverbs.git", \Hall],		// Hall, Plate, Coil, Shimmer
	["https://github.com/fracnesco/sc-imager.git", \Imager],
	["Modality-toolkit", \MKtl]									// MIDI controllers
];
var failed = [], skipped = [], added = [];

quarks.do { |entry|
	var q = entry[0], name = q.basename.replace(".git", "");
	if (entry[1].asClass.notNil) {
		skipped = skipped.add(name);
	} {
		("installing " ++ q).postln;
		try { Quarks.install(q) } { |err| ("  " ++ err.errorString).warn };
		// Quarks.install posts a failure and carries on, so ask what is there now
		if (Quarks.isInstalled(name)) { added = added.add(name) } { failed = failed.add(q) };
	};
};

"".postln;
if (skipped.notEmpty) {
	("already there, left alone: " ++ skipped.join(", ")).postln;
};
if (added.notEmpty) {
	("installed: " ++ added.join(", ")).postln;
};
if (failed.notEmpty) {
	("% could not be installed:\n  %".format(failed.size, failed.join("\n  "))).warn;
	"  Check that git is installed and the machine is online, then evaluate again.".postln;
};
if (added.notEmpty) {
	"Now recompile the class library: ctrl/cmd + shift + L, then run the block below.".postln;
} {
	if (failed.isEmpty) { "Nothing to install: every quark is there.".postln };
};
)


// ------------------------------------------------------------------ check
// After the recompile: one line per piece, yes or -.
(
var have = { |names| names.every { |n| n.asSymbol.asClass.notNil } };
[
	["SuperDirt (required)", [\SuperDirt]],
	["SuperDirtGUI (required)", [\SuperDirtGUI]],
	["SampleEditor", [\SampleEditor, \SampleFeatures]],
	["BusManager", [\BusManager]],
	["BusRecorder", [\BusRecorder]],
	["DigitDrag", [\DigitDrag]],
	["ServerPanel", [\ServerPanel]],
	["FxKit", [\FxUnit, \FxParamUnit]],
	["ParaEQ", [\ParaEQ]],
	["Compressor", [\Compressor]],
	["Insight", [\Insight]],
	["FxKit inserts", [\Growl, \Tunnel, \Smear, \Cloud, \Stammer, \Sympathy, \Spiral]],
	["Reverb inserts", [\Hall, \Plate, \Coil, \Shimmer]],
	["Imager insert", [\Imager]],
	["Modality", [\MKtl]],
	["VSTPlugin (plugin)", [\VSTPlugin]],
	["sc3-plugins (plugin)", [\Greyhole, \JPverb]],
	["mi-UGens (plugin)", [\MiVerb, \MiClouds, \MiRings, \MiWarps]]
].do { |row| "%  %".format(row[0].padRight(26), if (have.(row[1])) { "yes" } { "-" }).postln };
if (\SuperDirt.asClass.notNil and: { SuperDirt.findMethod(\loadSoundFilesToBank).isNil }) {
	"SuperDirt is older than October 2025: refresh it (docs/requirements.md)".warn
};
)


// -------------------------------------------------------------- updating
// SuperCollider 3.13's Quarks.update always pulls a branch called master, so
// it fails on the repositories whose branch is main (sc-bus-manager, sc-eq,
// sc-compressor, supercollider-insight-meter). For those, uninstall and
// install again:
//
//   Quarks.uninstall("sc-eq"); Quarks.install("https://github.com/fracnesco/sc-eq.git");
//
// For the others, Quarks.update("sc-recorder") etc., then recompile.
//
// sc-eq and sc-fx-kit go together: until November 2026 FxUnit and the effect
// widgets lived in sc-eq, and now live in sc-fx-kit. Update both at once, or
// the class library finds those classes twice (or not at all).
