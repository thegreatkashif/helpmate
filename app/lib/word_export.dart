import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

Uint8List wordLetter(String draft) {
  final archive = Archive();
  void add(String name, String content) {
    archive.addFile(ArchiveFile.string(name, content));
  }

  add('[Content_Types].xml', '''
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''');
  add('_rels/.rels', '''
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''');
  final body = StringBuffer();
  for (final line in const LineSplitter().convert(draft)) {
    final safe = const HtmlEscape().convert(
      line.replaceAll(RegExp(r'[\x00-\x08\x0B-\x1F\uFFFE\uFFFF]'), ''),
    );
    body.write('<w:p><w:r><w:t xml:space="preserve">$safe</w:t></w:r></w:p>');
  }
  add('word/document.xml', '''
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:body>$body</w:body></w:document>''');
  return Uint8List.fromList(ZipEncoder().encode(archive));
}
