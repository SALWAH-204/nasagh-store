import 'package:flutter_test/flutter_test.dart';
import 'package:nasagh_store/data/plant_catalog.dart';
import 'package:nasagh_store/services/text_file_service.dart';
import 'package:nasagh_store/utils/number_parsers.dart';

void main() {
  test('Original catalog has four plants', () => expect(kCatalogPlants.length, 4));
  test('Numeric conversion', () => expect(parseDouble('12.5'), 12.5));
  test('Notes support Windows line endings and Arabic', () {
    expect(TextFileService.notes('one\r\nملاحظة\n\n'), ['one', 'ملاحظة']);
  });
}
