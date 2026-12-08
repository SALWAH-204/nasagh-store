import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/widgets/language_action_button.dart';
import 'package:nasagh_store/services/text_file_service.dart';

class NurseryTipsTab extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;

  const NurseryTipsTab({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
  });

  @override
  State<NurseryTipsTab> createState() => _NurseryTipsTabState();
}

class _NurseryTipsTabState extends State<NurseryTipsTab> {
  List<String> _notes = [];
  bool _loading = true;
  String _notesPath = '';
  Timer? _notesTimer;
  bool _reading = false;
  String _lastContent = ''; 

  @override
  void initState() {
    super.initState();
    _readNotes();
    _notesTimer = Timer.periodic(const Duration(seconds: 1), (_) => _readNotes());
  }

  @override
  void dispose() {
    _notesTimer?.cancel();
    super.dispose();
  }

  Future<File> _notesFile() async {
    return TextFileService.file(TextFileService.notesName);
  }

  String _cleanLine(String text) =>
      text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();

  void _showSnack(String text, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: isError
              ? Colors.red.shade700
              : const Color(0xFF2E6F40),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // READ
  Future<void> _readNotes() async {
    if (_reading) return;
    _reading = true;
    try {
      final file = await _notesFile();
      final content = TextFileService.read(file);
      if (!mounted) return;
      if (_loading || _lastContent != content || _notesPath != file.path) {
        setState(() {
          _lastContent = content;
          _notes = TextFileService.notes(content);
          _notesPath = file.path;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && _loading) setState(() => _loading = false);
    } finally {
      _reading = false;
    }
  }

  // ADD: preserve all existing lines and append one note.
  Future<void> _appendNote(String text) async {
    final file = await _notesFile();
    TextFileService.appendNote(file, _cleanLine(text));
    await _readNotes();
  }

  // WRITE: refuse to overwrite if PC changed the original snapshot.
  Future<void> _writeAllNotes(List<String> notes, String expected) async {
    final file = await _notesFile();
    if (TextFileService.read(file) != expected) {
      throw StateError('Notes changed externally; retry the edit.');
    }
    TextFileService.write(file, notes.isEmpty ? '' : '${notes.join('\n')}\n');
    await _readNotes();
  }

  Future<void> _deleteNote(int index) async {
    final ar = widget.isArabic;
    try {
      final updated = List<String>.from(_notes)..removeAt(index);
      await _writeAllNotes(updated, _lastContent);
      _showSnack(AppText.tr(ar, 'Note deleted', 'تم حذف الملاحظة'));
    } catch (_) {
      _showSnack(
        AppText.tr(
          ar,
          'Could not delete the note.',
          'تعذر حذف الملاحظة.',
        ),
        isError: true,
      );
    }
  }

  void _showNoteDialog({int? index}) {
    final ar = widget.isArabic;
    final originalNotes = List<String>.from(_notes);
    final originalContent = _lastContent;
    final ctrl = TextEditingController(
      text: index != null ? originalNotes[index] : '',
    );
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(
            index == null
                ? AppText.tr(ar, 'Add Note', 'إضافة ملاحظة')
                : AppText.tr(ar, 'Edit Note', 'تعديل الملاحظة'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ctrl,
                  maxLines: 3,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: AppText.tr(ar, 'Your note', 'ملاحظتك'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorText!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(AppText.tr(ar, 'Cancel', 'إلغاء')),
            ),
            FilledButton(
              onPressed: () async {
                final text = _cleanLine(ctrl.text);
                if (text.isEmpty) {
                  setDialogState(() {
                    errorText = AppText.tr(
                      ar,
                      'Note cannot be empty.',
                      'لا يمكن حفظ ملاحظة فارغة.',
                    );
                  });
                  return;
                }
                try {
                  if (index == null) {
                    await _appendNote(text);
                  } else {
                    final updated = List<String>.from(originalNotes);
                    updated[index] = text;
                    await _writeAllNotes(updated, originalContent);
                  }
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  _showSnack(
                    AppText.tr(ar, 'Saved to file', 'تم الحفظ في الملف'),
                  );
                } catch (_) {
                  if (!ctx.mounted) return;
                  setDialogState(() {
                    errorText = AppText.tr(
                      ar,
                      'Could not save. Close and reopen the note if the file changed.',
                      'تعذر الحفظ. أغلقي الملاحظة وأعيدي فتحها إذا تغير الملف.',
                    );
                  });
                }
              },
              child: Text(AppText.tr(ar, 'Save', 'حفظ')),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ctrl.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final tips = [
      (
        AppText.tr(ar, 'Seasonal Repotting', 'إعادة التأصيص الموسمية'),
        AppText.tr(
          ar,
          'Repot indoor plants in early spring when roots circle the pot.',
          'أعد تأصيص النباتات الداخلية في بداية الربيع عندما تلتف الجذور حول الأصيص.',
        ),
      ),
      (
        AppText.tr(ar, 'Humidity Boost', 'تعزيز الرطوبة'),
        AppText.tr(
          ar,
          'Group tropical plants together or mist leaves during dry days.',
          'اجمع النباتات الاستوائية معاً أو رش الأوراق برذاذ خفيف في الأيام الجافة.',
        ),
      ),
      (
        AppText.tr(ar, 'Drainage First', 'التصريف أولاً'),
        AppText.tr(
          ar,
          'Always use pots with drainage holes to prevent root rot.',
          'استخدم دائماً أصصاً ذات فتحات تصريف لتجنب تعفن الجذور.',
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(ar, 'Botanical Guide', 'دليل العناية')),
        actions: [buildLanguageActionButton(ar, widget.onToggleLanguage)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            AppText.tr(ar, 'Care Tips', 'نصائح العناية'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...tips.map(
            (tip) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.spa, color: Color(0xFF2E6F40)),
                title: Text(
                  tip.$1,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(tip.$2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.sticky_note_2_outlined, color: Color(0xFF2E6F40)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppText.tr(
                    ar,
                    'My Plant Notes (${_notes.length})',
                    'ملاحظاتي عن النباتات (${_notes.length})',
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showNoteDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: Text(AppText.tr(ar, 'Add', 'إضافة')),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppText.tr(
              ar,
              'Saved in a local .txt file on your device.',
              'تُحفظ في ملف .txt محلي على جهازك.',
            ),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          if (_notesPath.isNotEmpty) ...[
            const SizedBox(height: 4),
            SelectableText(
              _notesPath,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: Colors.grey.shade600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_notes.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppText.tr(
                    ar,
                    'No notes yet. Tap "Add" to write your first note.',
                    'لا توجد ملاحظات بعد. اضغط "إضافة" لكتابة أول ملاحظة.',
                  ),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ...List.generate(_notes.length, (i) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(
                    Icons.edit_note,
                    color: Color(0xFF2E6F40),
                  ),
                  title: Text(_notes[i]),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: AppText.tr(ar, 'Edit', 'تعديل'),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _showNoteDialog(index: i),
                      ),
                      IconButton(
                        tooltip: AppText.tr(ar, 'Delete', 'حذف'),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _deleteNote(i),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
