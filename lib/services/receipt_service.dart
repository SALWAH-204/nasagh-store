import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/utils/number_parsers.dart';
import 'package:nasagh_store/services/text_file_service.dart';

class ReceiptService {
  static Future<void> writeOrderReceipt(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    double total,
    bool ar,
  ) async {
    final file = await TextFileService.file(TextFileService.receiptName);
    final currency = AppText.tr(ar, 'SAR', 'ر.س');
    final buffer = StringBuffer()
      ..writeln('====================================')
      ..writeln(
        AppText.tr(
          ar,
          '      NASAGH BOTANICAL STORE        ',
          '      متجر نَسَغ للنباتات        ',
        ),
      )
      ..writeln('====================================')
      ..writeln(
        '${AppText.tr(ar, 'Date', 'التاريخ')}: ${DateTime.now().toString().substring(0, 16)}',
      )
      ..writeln('------------------------------------');

    for (final doc in docs) {
      final data = doc.data();
      final rawName = (ar ? data['nameAr'] : data['name']) ?? data['name'];
      final name = (rawName == null || rawName.toString().trim().isEmpty)
          ? AppText.tr(ar, 'Plant', 'نبتة')
          : rawName.toString().trim();
      final qty = parseInt(data['quantity'], fallback: 1);
      final price = parseDouble(data['price'], fallback: 0.0);
      final rawNote =
          (ar ? data['careNoteAr'] : data['careNote']) ?? data['careNote'];
      final note = rawNote?.toString().trim() ?? '';

      buffer.writeln(
        '• $name x$qty  —  ${(price * qty).toStringAsFixed(2)} $currency',
      );
      if (note.isNotEmpty) {
        buffer.writeln('  ${AppText.tr(ar, 'Note', 'ملاحظة')}: $note');
      }
    }

    buffer
      ..writeln('------------------------------------')
      ..writeln(
        '${AppText.tr(ar, 'TOTAL PAID', 'الإجمالي المدفوع')}: ${total.toStringAsFixed(2)} $currency',
      )
      ..writeln('====================================')
      ..writeln(
        AppText.tr(
          ar,
          'Thank you for shopping with Nasagh!',
          'شكراً لتسوقكم من نَسَغ!',
        ),
      );

    TextFileService.write(file, buffer.toString());
  }

}
