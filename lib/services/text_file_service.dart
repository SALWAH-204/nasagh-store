import 'dart:io';
import 'package:path_provider/path_provider.dart';

class TextFileService {
  static const notesName = 'nasagh_plant_notes.txt';
  static const receiptName = 'nasagh_order_receipt.txt';

  static Future<File> file(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$name');
  }

  static String read(File file) {
    if (!file.existsSync()) return '';
    final value = file.readAsStringSync();
    return value.startsWith('\uFEFF') ? value.substring(1) : value;
  }

  // Atomic replacement: the bridge never reads a half-written file.
  static void write(File file, String text) {
    final temp = File('${file.path}.app-write');
    temp.writeAsStringSync(text, mode: FileMode.write, flush: true);
    temp.renameSync(file.path);
  }

  static List<String> notes(String content) => content
      .split('\n').map((line) => line.trim())
      .where((line) => line.isNotEmpty).toList();

  static void appendNote(File file, String note) {
    final current = read(file);
    final separator = current.isEmpty || current.endsWith('\n') ? '' : '\n';
    final temp = File('${file.path}.app-write');
    temp.writeAsStringSync('$current$separator', mode: FileMode.write);
    temp.writeAsStringSync('$note\n', mode: FileMode.append, flush: true);
    temp.renameSync(file.path);
  }
}
