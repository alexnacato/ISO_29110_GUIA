import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

// A workbook with inline string cells keeps user input as text, even when
// a value starts with a spreadsheet formula character.
Uint8List xlsxReport(List<List<Object?>> rows) {
  final files = Archive();
  void add(String path, String xml) {
    final bytes = utf8.encode(xml);
    files.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  const sheetNs = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  const documentRel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const packageRel =
      'http://schemas.openxmlformats.org/package/2006/relationships';
  add('[Content_Types].xml', '''
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="xml" ContentType="application/xml"/>
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>''');
  add('_rels/.rels', '''
<Relationships xmlns="$packageRel">
<Relationship Id="rId1" Type="$documentRel/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''');
  add('xl/workbook.xml', '''
<workbook xmlns="$sheetNs" xmlns:r="$documentRel">
<sheets><sheet name="Evaluación" sheetId="1" r:id="rId1"/></sheets>
</workbook>''');
  add('xl/_rels/workbook.xml.rels', '''
<Relationships xmlns="$packageRel">
<Relationship Id="rId1" Type="$documentRel/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>''');
  final xml = StringBuffer('<worksheet xmlns="$sheetNs"><sheetData>');
  final disallowed = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]');
  for (final (index, row) in rows.indexed) {
    xml.write('<row r="${index + 1}">');
    for (final value in row) {
      if (value is num) {
        xml.write('<c><v>$value</v></c>');
      } else {
        final clean = (value?.toString() ?? '').replaceAll(disallowed, '');
        final escaped = const HtmlEscape(HtmlEscapeMode.element).convert(clean);
        xml.write(
          '<c t="inlineStr"><is><t xml:space="preserve">$escaped</t></is></c>',
        );
      }
    }
    xml.write('</row>');
  }
  xml.write('</sheetData></worksheet>');
  add('xl/worksheets/sheet1.xml', xml.toString());
  return Uint8List.fromList(ZipEncoder().encode(files));
}
