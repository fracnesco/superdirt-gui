// =====================================================================
// SDGParamInfo - one parameter of a content file as a row of the sound page
// (the modules tab of SDGWindow): its name, its range as a scale with the
// value on it, and what the header says it does, wrapped. Drawn, so the three
// columns line up across the rows whatever the words are.
//
//   SDGParamInfo(parent, (name: \sdgcut, range: "30 to 18000 Hz", text: "the low pass"),
//       spec: ControlSpec(30, 18000, \exp), nameWidth: 70)
//   info.value = 1400;        // the dot on the scale; moved = true draws it lit
//
// With no spec the range is written as the header has it ("default 0.5",
// "a menu..."). The names are in the accent, the range and text dimmed, the
// dot in the text colour and, when the value is away from where it started
// (moved), in the accent: what copy writes.
// =====================================================================

SDGParamInfo {
	classvar <>rowHeight = 34, <>scaleWidth = 84;

	var <view, <notes, <spec, <nameWidth, <value, <moved = false;
	var font, boldFont, smallFont, lines;

	*new { |parent, notes, spec, nameWidth = 72|
		^super.new.init(parent, notes, spec, nameWidth)
	}

	init { |parent, argNotes, argSpec, argNameWidth|
		notes = argNotes;
		spec = argSpec;
		nameWidth = argNameWidth;
		font = Font(Font.defaultSansFace, 11);
		boldFont = Font(Font.defaultSansFace, 11, true);
		smallFont = Font(Font.defaultSansFace, 9);
		view = UserView(parent).minHeight_(rowHeight).maxHeight_(rowHeight).background_(Color.clear);
		view.drawFunc = { |v| this.prDraw(v) };
		view.onResize = { lines = nil };
		^this
	}

	asView { ^view }

	value_ { |v| value = v; this.refresh }
	moved_ { |bool| moved = bool; this.refresh }

	// the value and whether it moved, in one redraw
	set { |v, isMoved = false| value = v; moved = isMoved; this.refresh }

	refresh { if(view.isClosed.not) { view.refresh } }

	// a readable number for the ends of the scale: 18000 -> 18k, 0.001 -> 0.001
	*short { |x|
		var a = x.abs;
		^case
		{ a >= 10000 } { (x / 1000).round(1).asInteger.asString ++ "k" }
		{ a >= 1000 } { (x / 1000).round(0.1).asString ++ "k" }
		{ x == x.round } { x.asInteger.asString }
		{ a >= 10 } { x.round(0.1).asString }
		{ x.round(0.001).asString }
	}

	// the unit after the numbers in "30 to 18000 Hz": what follows the second number
	unit {
		var m = notes[\range] !? { |r| r.asString.findRegexp("^\\s*-?[0-9.]+\\s+to\\s+-?[0-9.]+\\s*(.*)$") };
		^if(m.notNil and: { m.size >= 2 }) { m[1][1].stripWhiteSpace } { "" }
	}

	// the text wrapped to a width, at most n lines, the last one cut with an ellipsis
	prWrap { |string, width, n = 2|
		var out = [""];
		string.split($ ).do { |word|
			var line = out.last;
			var next = if(line.isEmpty) { word } { line ++ " " ++ word };
			if(line.notEmpty and: { next.bounds(smallFont).width > width }) {
				out = out.add(word)
			} {
				out[out.size - 1] = next
			}
		};
		if(out.size > n) {
			var last;
			out = out.keep(n);
			// the text is cut, never the ellipsis (three bytes in a String): the loop ends
			last = out[n - 1];
			while { (last ++ "…").bounds(smallFont).width > width and: { last.size > 1 } } { last = last.drop(-1) };
			out[n - 1] = last ++ "…";
		};
		^out
	}

	prDraw { |v|
		var w = v.bounds.width, h = v.bounds.height, colAccent = SDGWindow.colAccent;
		var colDim = SDGWindow.colDim, colText = SDGWindow.colText;
		var x = 0, scaleX, textX, textW, y0 = 2, rangeStr;
		var name = notes[\name].asString;
		// the name
		Pen.stringLeftJustIn(name, Rect(0, y0, nameWidth, 16), boldFont, colAccent);
		scaleX = nameWidth + 8;
		if(spec.notNil) {
			var lo = this.class.short(spec.minval), hi = this.class.short(spec.maxval), unit = this.unit;
			var loW = lo.bounds(smallFont).width, hiW = hi.bounds(smallFont).width;
			var trackX = scaleX + loW + 4, trackW = scaleWidth - loW - hiW - 8, cy = y0 + 9;
			Pen.stringLeftJustIn(lo, Rect(scaleX, y0, loW + 2, 16), smallFont, colDim);
			Pen.stringRightJustIn(hi, Rect(scaleX + scaleWidth - hiW - 2, y0, hiW + 2, 16), smallFont, colDim);
			Pen.strokeColor = Color.grey(0.38);
			Pen.width = 2;
			Pen.line(Point(trackX, cy), Point(trackX + trackW, cy));
			Pen.stroke;
			Pen.width = 1;
			value !? {
				var u = spec.unmap(spec.constrain(value)).clip(0, 1);
				Pen.fillColor = if(moved) { colAccent } { colText };
				Pen.addOval(Rect(trackX + (u * trackW) - 3.5, cy - 3.5, 7, 7));
				Pen.fill;
			};
			if(unit.notEmpty) {
				Pen.stringCenteredIn(unit, Rect(scaleX, y0 + 15, scaleWidth, 13), smallFont, colDim)
			};
			textX = scaleX + scaleWidth + 10;
		} {
			// no numbers to draw: the range as the header wrote it
			rangeStr = (notes[\range] ? "").asString;
			textX = scaleX + max(scaleWidth, rangeStr.bounds(smallFont).width + 4) + 10;
			Pen.stringLeftJustIn(rangeStr, Rect(scaleX, y0, textX - scaleX, 16), smallFont, colDim);
		};
		textW = (w - textX).max(40);
		lines = lines ?? { this.prWrap((notes[\text] ? "").asString, textW) };
		lines.do { |line, i|
			Pen.stringLeftJustIn(line, Rect(textX, y0 + (i * 13), textW, 14), smallFont, colDim)
		};
	}
}
