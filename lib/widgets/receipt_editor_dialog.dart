import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/text_file_service.dart';
import '../utils/app_text.dart';

class ReceiptEditorDialog extends StatefulWidget {
  final File file;
  final bool isArabic;
  const ReceiptEditorDialog({super.key, required this.file, required this.isArabic});
  @override
  State<ReceiptEditorDialog> createState() => _ReceiptEditorDialogState();
}
class _ReceiptEditorDialogState extends State<ReceiptEditorDialog> {
  late String _baseline;
  late final TextEditingController _controller;
  Timer? _timer;
  String? _error;
  String tr(String en, String ar) => AppText.tr(widget.isArabic, en, ar);
  @override
  void initState() {
    super.initState();
    _baseline = TextFileService.read(widget.file);
    _controller = TextEditingController(text: _baseline);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }
  void _refresh() {
    try {
      final latest = TextFileService.read(widget.file);
      if (latest == _baseline) return;
      if (_controller.text != _baseline) {
        setState(() => _error = tr('File changed on PC. Reload before saving.', 'تغير الملف على الكمبيوتر. أعيدي تحميله قبل الحفظ.'));
        return;
      }
      _baseline = latest;
      _controller.text = latest;
      setState(() => _error = null);
    } catch (_) {
      setState(() => _error = tr('Could not read file.', 'تعذرت قراءة الملف.'));
    }
  }
  void _reload() {
    try {
      _baseline = TextFileService.read(widget.file);
      _controller.text = _baseline;
      setState(() => _error = null);
    } catch (_) {
      setState(() => _error = tr('Could not read file.', 'تعذرت قراءة الملف.'));
    }
  }
  void _save() {
    try {
      if (TextFileService.read(widget.file) != _baseline) {
        setState(() => _error = tr('File changed. Reload before saving.', 'تغير الملف. أعيدي تحميله قبل الحفظ.'));
        return;
      }
      if (_controller.text.trim().isEmpty) {
        setState(() => _error = tr('Receipt cannot be empty.', 'لا يمكن حفظ فاتورة فارغة.'));
        return;
      }
      TextFileService.write(widget.file, _controller.text);
      Navigator.pop(context, true);
    } catch (_) {
      setState(() => _error = tr('Could not save file.', 'تعذر حفظ الملف.'));
    }
  }
  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(tr('View & Edit Receipt (.txt)', 'عرض وتعديل الفاتورة (.txt)')),
    content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: _controller, maxLines: 14,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: const InputDecoration(border: OutlineInputBorder())),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
      ],
    ))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Close', 'إغلاق'))),
      TextButton(onPressed: _reload, child: Text(tr('Reload (discard draft)', 'إعادة تحميل (تجاهل المسودة)'))),
      FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: Text(tr('Save Changes', 'حفظ التعديل'))),
    ],
  );
}
