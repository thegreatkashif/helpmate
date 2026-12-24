import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Keep Latin text selectable. For Indic scripts, let Flutter shape complete
/// lines with installed fonts and render one page at a time.
Future<Uint8List> makePdf(String source) async {
  final text = source.trim().replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (text.isEmpty || text.length > 16000) throw const FormatException();
  final doc = pw.Document();
  if (!RegExp(r'[^\x20-\x7E\n]').hasMatch(text) &&
      !RegExp(r'\S{40}').hasMatch(text) &&
      '\n'.allMatches(text).length < 500) {
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        maxPages: 40,
        build: (_) => [
          pw.Text(
            text,
            overflow: pw.TextOverflow.span,
            style: pw.TextStyle(fontSize: 12, lineSpacing: 4),
          ),
        ],
      ),
    );
  } else {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xff101820),
          fontSize: 26,
          height: 1.48,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 1000);
    try {
      final lines = painter.computeLineMetrics();
      if (lines.length > 1000) throw const FormatException();
      double top = 0;
      for (var i = 0; i < lines.length;) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(const Color(0xffffffff), ui.BlendMode.src);
        var bottom = top;
        while (i < lines.length &&
            lines[i].baseline + lines[i].descent - top <= 1450) {
          bottom = lines[i].baseline + lines[i].descent;
          i++;
        }
        if (bottom <= top) throw const FormatException();
        canvas.clipRect(Rect.fromLTWH(0, 0, 1000, bottom - top));
        painter.paint(canvas, Offset(0, -top));
        final picture = recorder.endRecording();
        final page = await picture.toImage(1000, 1450);
        picture.dispose();
        final data = await page.toByteData(format: ui.ImageByteFormat.png);
        page.dispose();
        final image = pw.MemoryImage(data!.buffer.asUint8List());
        doc.addPage(
          pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Image(image)),
        );
        top = bottom;
      }
    } finally {
      painter.dispose();
    }
  }
  return doc.save();
}

Future<bool> savePdf(String text) async {
  final bytes = await makePdf(text);
  if (Platform.isAndroid) {
    return await const MethodChannel('helpmate/letter')
            .invokeMethod<bool>('savePdf', bytes) ??
        false;
  }
  final file = await getSaveLocation(
    suggestedName: 'helpmate.pdf',
    acceptedTypeGroups: const [
      XTypeGroup(label: 'PDF', extensions: ['pdf']),
    ],
  );
  if (file == null) return false;
  await XFile.fromData(bytes, mimeType: 'application/pdf').saveTo(file.path);
  return true;
}
