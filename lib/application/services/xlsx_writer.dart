import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Minimal XLSX writer used by the business exports.
///
/// The project already depends on `archive` through the PDF stack but `excel`
/// cannot be added because it requires an older `xml` version than `pdf`. This
/// writer produces a valid Office Open XML workbook with inline strings, styled
/// headers, currency/date/percentage formats, frozen headers and auto-filters.
enum XlsxStyle {
  normal,
  header,
  title,
  money,
  date,
  percent,
  bold,
  section,
  moneyBold,
}

class XlsxCell {
  const XlsxCell.text(String value, {this.style = XlsxStyle.normal})
    : _text = value,
      _number = null,
      _date = null,
      _bool = null;

  const XlsxCell.number(num value, {this.style = XlsxStyle.normal})
    : _text = null,
      _number = value,
      _date = null,
      _bool = null;

  const XlsxCell.money(num value, {this.style = XlsxStyle.money})
    : _text = null,
      _number = value,
      _date = null,
      _bool = null;

  const XlsxCell.percent(num value)
    : _text = null,
      _number = value,
      _date = null,
      _bool = null,
      style = XlsxStyle.percent;

  const XlsxCell.date(DateTime value)
    : _text = null,
      _number = null,
      _date = value,
      _bool = null,
      style = XlsxStyle.date;

  const XlsxCell.boolean(bool value)
    : _text = null,
      _number = null,
      _date = null,
      _bool = value,
      style = XlsxStyle.normal;

  final String? _text;
  final num? _number;
  final DateTime? _date;
  final bool? _bool;
  final XlsxStyle style;

  bool get isText => _text != null;
}

class XlsxSheet {
  XlsxSheet(this.name);

  final String name;
  final List<List<XlsxCell>> rows = [];
  final List<double> columnWidths = [];
  bool freezeHeader = true;
  bool autoFilter = false;
  int? autoFilterLastRow;

  void addRow(List<XlsxCell> cells) => rows.add(cells);

  void addTextRow(List<String> values, {XlsxStyle style = XlsxStyle.normal}) {
    rows.add([for (final value in values) XlsxCell.text(value, style: style)]);
  }
}

class XlsxWorkbook {
  final List<XlsxSheet> sheets = [];

  XlsxSheet addSheet(String name) {
    final sheet = XlsxSheet(name);
    sheets.add(sheet);
    return sheet;
  }

  Uint8List build() {
    if (sheets.isEmpty) {
      throw StateError('A workbook needs at least one sheet');
    }
    final archive = Archive();
    archive.add(ArchiveFile.string('[Content_Types].xml', _contentTypes()));
    archive.add(ArchiveFile.string('_rels/.rels', _rootRels()));
    archive.add(ArchiveFile.string('xl/workbook.xml', _workbookXml()));
    archive.add(
      ArchiveFile.string('xl/_rels/workbook.xml.rels', _workbookRels()),
    );
    archive.add(ArchiveFile.string('xl/styles.xml', _stylesXml()));
    for (var index = 0; index < sheets.length; index++) {
      archive.add(
        ArchiveFile.string(
          'xl/worksheets/sheet${index + 1}.xml',
          _sheetXml(sheets[index]),
        ),
      );
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  String _contentTypes() {
    final overrides = StringBuffer()
      ..writeln(
        '<Override PartName="/xl/workbook.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.'
        'spreadsheetml.sheet.main+xml"/>',
      )
      ..writeln(
        '<Override PartName="/xl/styles.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.'
        'spreadsheetml.styles+xml"/>',
      );
    for (var index = 0; index < sheets.length; index++) {
      overrides.writeln(
        '<Override PartName="/xl/worksheets/sheet${index + 1}.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.'
        'spreadsheetml.worksheet+xml"/>',
      );
    }
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/'
        'content-types">'
        '<Default Extension="rels" ContentType="application/vnd.'
        'openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '$overrides'
        '</Types>';
  }

  String _rootRels() =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/'
      'relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/'
      'officeDocument/2006/relationships/officeDocument" '
      'Target="xl/workbook.xml"/>'
      '</Relationships>';

  String _workbookXml() {
    final buffer = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/'
      'main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/'
      'relationships"><sheets>',
    );
    for (var index = 0; index < sheets.length; index++) {
      buffer.write(
        '<sheet name="${_escape(sheets[index].name)}" '
        'sheetId="${index + 1}" r:id="rId${index + 1}"/>',
      );
    }
    buffer.write('</sheets></workbook>');
    return buffer.toString();
  }

  String _workbookRels() {
    final buffer = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/'
      'relationships">',
    );
    for (var index = 0; index < sheets.length; index++) {
      buffer.write(
        '<Relationship Id="rId${index + 1}" Type="http://schemas.'
        'openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet${index + 1}.xml"/>',
      );
    }
    buffer.write(
      '<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/'
      'officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>',
    );
    return buffer.toString();
  }

  String _stylesXml() =>
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/'
      '2006/main">'
      '<numFmts count="2">'
      '<numFmt numFmtId="164" formatCode="#,##0.00"/>'
      '<numFmt numFmtId="165" formatCode="yyyy-mm-dd"/>'
      '</numFmts>'
      '<fonts count="4">'
      '<font><sz val="11"/><name val="Calibri"/><family val="2"/></font>'
      '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/>'
      '</font>'
      '<font><b/><sz val="14"/><color rgb="FF1F3A5F"/><name val="Calibri"/>'
      '</font>'
      '<font><b/><sz val="11"/><name val="Calibri"/></font>'
      '</fonts>'
      '<fills count="4">'
      '<fill><patternFill patternType="none"/></fill>'
      '<fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FF1F3A5F"/>'
      '<bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFF2F4F7"/>'
      '<bgColor indexed="64"/></patternFill></fill>'
      '</fills>'
      '<borders count="2">'
      '<border><left/><right/><top/><bottom/><diagonal/></border>'
      '<border><left style="thin"><color rgb="FFD1D5DB"/></left>'
      '<right style="thin"><color rgb="FFD1D5DB"/></right>'
      '<top style="thin"><color rgb="FFD1D5DB"/></top>'
      '<bottom style="thin"><color rgb="FFD1D5DB"/></bottom>'
      '<diagonal/></border>'
      '</borders>'
      '<cellStyleXfs count="1">'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>'
      '</cellStyleXfs>'
      '<cellXfs count="9">'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" '
      'applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="left" vertical="center"/></xf>'
      '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" '
      'applyFont="1"/>'
      '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" '
      'applyNumberFormat="1"/>'
      '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" '
      'applyNumberFormat="1"/>'
      '<xf numFmtId="10" fontId="0" fillId="0" borderId="0" xfId="0" '
      'applyNumberFormat="1"/>'
      '<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" '
      'applyFont="1"/>'
      '<xf numFmtId="0" fontId="3" fillId="3" borderId="1" xfId="0" '
      'applyFont="1" applyFill="1" applyBorder="1"/>'
      '<xf numFmtId="164" fontId="3" fillId="0" borderId="0" xfId="0" '
      'applyNumberFormat="1" applyFont="1"/>'
      '</cellXfs>'
      '<cellStyles count="1"><cellStyle name="Normal" xfId="0" '
      'builtinId="0"/></cellStyles>'
      '</styleSheet>';

  String _sheetXml(XlsxSheet sheet) {
    final rowCount = sheet.rows.length;
    final maxColumns = sheet.rows.fold<int>(
      0,
      (max, row) => row.length > max ? row.length : max,
    );
    final lastColumn = maxColumns == 0 ? 'A' : _columnName(maxColumns - 1);
    final lastRow = rowCount == 0 ? 1 : rowCount;
    final dimension = maxColumns == 0 ? 'A1' : 'A1:$lastColumn$lastRow';
    final buffer = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/'
      'main">',
    );
    buffer.write('<dimension ref="$dimension"/>');
    if (sheet.freezeHeader) {
      buffer.write(
        '<sheetViews><sheetView workbookViewId="0">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" '
        'state="frozen"/><selection pane="bottomLeft" activeCell="A2" '
        'sqref="A2"/></sheetView></sheetViews>',
      );
    }
    if (maxColumns > 0) {
      buffer.write('<cols>');
      for (var column = 0; column < maxColumns; column++) {
        final width = column < sheet.columnWidths.length
            ? sheet.columnWidths[column]
            : 14.0;
        buffer.write(
          '<col min="${column + 1}" max="${column + 1}" '
          'width="${_number(width)}" customWidth="1"/>',
        );
      }
      buffer.write('</cols>');
    }
    buffer.write('<sheetData>');
    for (var rowIndex = 0; rowIndex < sheet.rows.length; rowIndex++) {
      final row = sheet.rows[rowIndex];
      if (row.isEmpty) {
        buffer.write('<row r="${rowIndex + 1}"/>');
        continue;
      }
      buffer.write('<row r="${rowIndex + 1}">');
      for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
        buffer.write(_cellXml(row[columnIndex], rowIndex, columnIndex));
      }
      buffer.write('</row>');
    }
    buffer.write('</sheetData>');
    final filterLastRow = sheet.autoFilterLastRow ?? rowCount;
    if (sheet.autoFilter &&
        rowCount > 1 &&
        maxColumns > 0 &&
        filterLastRow > 1) {
      buffer.write('<autoFilter ref="A1:$lastColumn$filterLastRow"/>');
    }
    buffer.write('</worksheet>');
    return buffer.toString();
  }

  String _cellXml(XlsxCell cell, int rowIndex, int columnIndex) {
    final reference = '${_columnName(columnIndex)}${rowIndex + 1}';
    final style = cell.style.index;
    if (cell.isText) {
      return '<c r="$reference" s="$style" t="inlineStr"><is>'
          '<t xml:space="preserve">${_escape(cell._text!)}</t></is></c>';
    }
    if (cell._date != null) {
      return '<c r="$reference" s="$style">'
          '<v>${_excelDate(cell._date)}</v></c>';
    }
    if (cell._bool != null) {
      return '<c r="$reference" s="$style" t="b">'
          '<v>${cell._bool ? 1 : 0}</v></c>';
    }
    return '<c r="$reference" s="$style"><v>${_number(cell._number)}</v></c>';
  }

  double _excelDate(DateTime value) {
    final epoch = DateTime.utc(1899, 12, 30);
    final date = DateTime.utc(value.year, value.month, value.day);
    return date.difference(epoch).inDays.toDouble();
  }

  String _columnName(int index) {
    var value = index + 1;
    var result = '';
    while (value > 0) {
      final remainder = (value - 1) % 26;
      result = String.fromCharCode(65 + remainder) + result;
      value = (value - 1) ~/ 26;
    }
    return result;
  }

  String _number(num? value) {
    if (value == null) return '0';
    if (value is int) return value.toString();
    final fixed = value.toDouble();
    if (fixed.isNaN || fixed.isInfinite) return '0';
    return fixed.toString();
  }

  String _escape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
