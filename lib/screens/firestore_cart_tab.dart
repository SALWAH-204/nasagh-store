import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/widgets/language_action_button.dart';
import 'package:nasagh_store/models/plant_product.dart';
import 'package:nasagh_store/utils/number_parsers.dart';
import 'package:nasagh_store/services/firestore_cart_service.dart';
import 'package:nasagh_store/services/text_file_service.dart';
import 'package:nasagh_store/services/receipt_service.dart';
import 'package:nasagh_store/widgets/receipt_editor_dialog.dart';

class FirestoreCartTab extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final ValueNotifier<PlantProduct?> pendingPlant;

  const FirestoreCartTab({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.pendingPlant,
  });

  @override
  State<FirestoreCartTab> createState() => _FirestoreCartTabState();
}

class _FirestoreCartTabState extends State<FirestoreCartTab> {
  bool _isCheckingOut = false;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _cartStream;

  CollectionReference<Map<String, dynamic>>? get _cartCollection =>
      FirestoreCartService.collection;

  @override
  void initState() {
    super.initState();
    // الـ Stream يُنشأ مرة واحدة فقط حتى لا يُعاد الاشتراك عند كل rebuild.
    _cartStream = FirestoreCartService.watch();
    widget.pendingPlant.addListener(_onPendingPlant);
  }

  @override
  void dispose() {
    widget.pendingPlant.removeListener(_onPendingPlant);
    super.dispose();
  }

  void _onPendingPlant() {
    final plant = widget.pendingPlant.value;
    if (plant == null) return;
    widget.pendingPlant.value = null;
    if (!mounted) return;
    _showAddItemDialog(plant: plant);
  }

  void _showMessage(String text, {bool isError = false}) {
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
        ),
      );
  }

  // ---------- Receipt TXT file ----------
  Future<File> _getReceiptFile() async {
    return TextFileService.file(TextFileService.receiptName);
  }

  // WRITE to txt
  // READ from txt + WRITE edits back to txt
  Future<void> _openReceiptEditorDialog() async {
    final ar = widget.isArabic;
    try {
      final file = await _getReceiptFile();
      if (TextFileService.read(file).trim().isEmpty) {
        _showMessage(AppText.tr(ar, 'No saved order receipt found yet.', 'لا توجد فاتورة محفوظة بعد.'));
        return;
      }
      if (!mounted) return;
      final saved = await showDialog<bool>(context: context,
        builder: (_) => ReceiptEditorDialog(file: file, isArabic: ar));
      if (saved == true) {
        _showMessage(AppText.tr(ar, 'Receipt updated successfully.', 'تم تحديث ملف الفاتورة بنجاح.'));
      }
    } catch (_) {
      _showMessage(AppText.tr(ar, 'Could not open the receipt.', 'تعذر فتح الفاتورة.'), isError: true);
    }
  }

  // ---------- Firestore: ADD ----------
  // plant != null  -> نبتة من المتجر (الاسم والسعر ثابتان، تُدخل الكمية فقط)
  // plant == null  -> طلب مخصص (اسم + سعر + كمية + ملاحظة)
  void _showAddItemDialog({PlantProduct? plant}) {
    final ar = widget.isArabic;
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(
            plant != null
                ? AppText.tr(ar, 'Add to Bag', 'أضف للسلة')
                : AppText.tr(
                    ar,
                    'Add Custom Plant Order',
                    'إضافة نبتة أو طلب مخصص',
                  ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (plant != null) ...[
                  Text(
                    plant.name(ar),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${plant.price.toStringAsFixed(0)} ${AppText.tr(ar, 'SAR', 'ر.س')}',
                    style: const TextStyle(
                      color: Color(0xFF2E6F40),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: AppText.tr(ar, 'Plant Name', 'اسم النبتة'),
                    ),
                  ),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: AppText.tr(ar, 'Price (SAR)', 'السعر (ر.س)'),
                    ),
                  ),
                ],
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppText.tr(ar, 'Quantity', 'الكمية'),
                  ),
                ),
                if (plant == null)
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      labelText: AppText.tr(
                        ar,
                        'Gift Card / Pot Note',
                        'ملاحظة إهداء أو أصيص',
                      ),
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
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                final safeQty = qty < 1 ? 1 : qty;
                final cart = _cartCollection;
                if (cart == null) {
                  setDialogState(() {
                    errorText = AppText.tr(
                      ar,
                      'Firebase is not configured yet.',
                      'لم يتم إعداد Firebase بعد.',
                    );
                  });
                  return;
                }

                try {
                  if (plant != null) {
                    await FirestoreCartService.addPlant(plant, safeQty);
                  } else {
                    final name = nameCtrl.text.trim();
                    final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                    if (name.isEmpty || price <= 0) {
                      setDialogState(() {
                        errorText = AppText.tr(
                          ar,
                          'Please enter a valid name and price.',
                          'يرجى إدخال اسم صحيح وسعر أكبر من صفر.',
                        );
                      });
                      return;
                    }
                    await FirestoreCartService.addCustom(name, price, safeQty, noteCtrl.text.trim());
                  }

                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  _showMessage(
                    AppText.tr(
                      ar,
                      'Item added to your bag',
                      'تمت إضافة العنصر إلى السلة',
                    ),
                  );
                } catch (e) {
                  if (!ctx.mounted) return;
                  setDialogState(() => errorText = '$e');
                }
              },
              child: Text(AppText.tr(ar, 'Add to Bag', 'أضف للسلة')),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        nameCtrl.dispose();
        priceCtrl.dispose();
        qtyCtrl.dispose();
        noteCtrl.dispose();
      });
    });
  }

  // ---------- Firestore: UPDATE ----------
  void _showEditItemDialog(DocumentSnapshot<Map<String, dynamic>> doc) {
    final ar = widget.isArabic;
    final data = doc.data();
    if (data == null) return;

    final currentName =
        ((ar ? data['nameAr'] : data['name']) ?? data['name'] ?? '').toString();
    final currentNote =
        ((ar ? data['careNoteAr'] : data['careNote']) ?? data['careNote'] ?? '')
            .toString();

    final nameCtrl = TextEditingController(text: currentName);
    final priceCtrl = TextEditingController(
      text: parseDouble(data['price'], fallback: 0.0).toString(),
    );
    final qtyCtrl = TextEditingController(
      text: parseInt(data['quantity'], fallback: 1).toString(),
    );
    final noteCtrl = TextEditingController(text: currentNote);
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(AppText.tr(ar, 'Customize Bag Item', 'تعديل عنصر السلة')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: AppText.tr(ar, 'Plant Name', 'اسم النبتة'),
                  ),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: AppText.tr(ar, 'Price (SAR)', 'السعر (ر.س)'),
                  ),
                ),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppText.tr(ar, 'Quantity', 'الكمية'),
                  ),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: AppText.tr(
                      ar,
                      'Gift Card / Pot Note',
                      'ملاحظة إهداء أو أصيص',
                    ),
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
                final updatedName = nameCtrl.text.trim();
                final updatedPrice =
                    double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                final updatedQty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                if (updatedName.isEmpty || updatedPrice <= 0) {
                  setDialogState(() {
                    errorText = AppText.tr(
                      ar,
                      'Please enter a valid name and price.',
                      'يرجى إدخال اسم صحيح وسعر أكبر من صفر.',
                    );
                  });
                  return;
                }

                try {
                  await FirestoreCartService.update(doc, {
                    ar ? 'nameAr' : 'name': updatedName,
                    'price': updatedPrice,
                    'quantity': updatedQty < 1 ? 1 : updatedQty,
                    ar ? 'careNoteAr' : 'careNote': noteCtrl.text.trim(),
                  });
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                } catch (e) {
                  if (!ctx.mounted) return;
                  setDialogState(() => errorText = '$e');
                }
              },
              child: Text(AppText.tr(ar, 'Save Changes', 'حفظ التعديلات')),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        nameCtrl.dispose();
        priceCtrl.dispose();
        qtyCtrl.dispose();
        noteCtrl.dispose();
      });
    });
  }

  // ---------- Firestore: UPDATE (quantity) / DELETE ----------
  Future<void> _changeQuantity(
    DocumentSnapshot<Map<String, dynamic>> doc,
    int newQty,
  ) async {
    final ar = widget.isArabic;
    try {
      await FirestoreCartService.changeQuantity(doc, newQty);
    } catch (_) {
      _showMessage(
        AppText.tr(
          ar,
          'Could not update the item. Please try again.',
          'تعذر تحديث العنصر. يرجى المحاولة مرة أخرى.',
        ),
        isError: true,
      );
    }
  }

  Future<void> _deleteItem(DocumentSnapshot<Map<String, dynamic>> doc) async {
    final ar = widget.isArabic;
    try {
      await FirestoreCartService.delete(doc);
    } catch (_) {
      _showMessage(
        AppText.tr(
          ar,
          'Could not remove the item. Please try again.',
          'تعذر حذف العنصر. يرجى المحاولة مرة أخرى.',
        ),
        isError: true,
      );
    }
  }

  // ---------- Checkout: write receipt txt + clear cart ----------
  Future<void> _checkoutOrder(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    double total,
  ) async {
    final ar = widget.isArabic;
    if (_isCheckingOut || docs.isEmpty) return;
    setState(() => _isCheckingOut = true);
    try {
      if (Firebase.apps.isEmpty) {
        throw Exception(
          AppText.tr(
            ar,
            'Firebase is not configured yet.',
            'لم يتم إعداد Firebase بعد.',
          ),
        );
      }
      await ReceiptService.writeOrderReceipt(docs, total, ar);

      await FirestoreCartService.clearPurchased(docs);

      await _openReceiptEditorDialog();
    } catch (_) {
      _showMessage(
        AppText.tr(
          ar,
          'Could not complete your order. Please try again.',
          'تعذر إتمام طلبك. يرجى المحاولة مرة أخرى.',
        ),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(ar, 'My Shopping Bag', 'سلة التسوق')),
        actions: [
          IconButton(
            tooltip: AppText.tr(
              ar,
              'View / Edit Receipt',
              'عرض / تعديل الفاتورة',
            ),
            icon: const Icon(Icons.receipt_long),
            onPressed: _openReceiptEditorDialog,
          ),
          IconButton(
            tooltip: AppText.tr(ar, 'Add Custom Plant', 'إضافة طلب مخصص'),
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddItemDialog(),
          ),
          buildLanguageActionButton(ar, widget.onToggleLanguage),
        ],
      ),
      body: _cartStream == null
          ? Center(
              child: Text(
                AppText.tr(
                  ar,
                  'Firebase is not configured yet.',
                  'لم يتم إعداد Firebase بعد.',
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>( // VIEW
              stream: _cartStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 72,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppText.tr(
                              ar,
                              'Your shopping bag is empty',
                              'سلة التسوق فارغة حالياً',
                            ),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppText.tr(
                              ar,
                              'Browse our botanical collection or add a custom plant request.',
                              'تصفح نباتات المتجر أو أضف طلباً مخصصاً للسلة.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: () => _showAddItemDialog(),
                            icon: const Icon(Icons.add),
                            label: Text(
                              AppText.tr(
                                ar,
                                'Add Custom Plant',
                                'إضافة طلب مخصص',
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _openReceiptEditorDialog,
                            icon: const Icon(Icons.edit_note),
                            label: Text(
                              AppText.tr(
                                ar,
                                'View / Edit Receipt',
                                'عرض / تعديل الفاتورة',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                double subtotal = 0;
                for (final doc in docs) {
                  final data = doc.data();
                  final price = parseDouble(data['price'], fallback: 0.0);
                  final qty = parseInt(data['quantity'], fallback: 1);
                  subtotal += price * qty;
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();
                          final rawName =
                              (ar ? data['nameAr'] : data['name']) ??
                              data['name'];
                          final name =
                              (rawName == null ||
                                  rawName.toString().trim().isEmpty)
                              ? AppText.tr(ar, 'Plant', 'نبتة')
                              : rawName.toString().trim();
                          final price = parseDouble(
                            data['price'],
                            fallback: 0.0,
                          );
                          final qty = parseInt(data['quantity'], fallback: 1);
                          final rawNote =
                              (ar ? data['careNoteAr'] : data['careNote']) ??
                              data['careNote'];
                          final note = rawNote?.toString().trim() ?? '';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: AppText.tr(
                                          ar,
                                          'Edit Item',
                                          'تعديل',
                                        ),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _showEditItemDialog(doc),
                                      ),
                                      IconButton(
                                        tooltip: AppText.tr(
                                          ar,
                                          'Remove Item',
                                          'حذف',
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () => _deleteItem(doc),
                                      ),
                                    ],
                                  ),
                                  if (note.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        note,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${(price * qty).toStringAsFixed(0)} ${AppText.tr(ar, 'SAR', 'ر.س')}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2E6F40),
                                          fontSize: 15,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed: () =>
                                                _changeQuantity(doc, qty - 1),
                                          ),
                                          Text(
                                            '$qty',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                            onPressed: () =>
                                                _changeQuantity(doc, qty + 1),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppText.tr(ar, 'Total', 'الإجمالي'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${subtotal.toStringAsFixed(2)} ${AppText.tr(ar, 'SAR', 'ر.س')}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E6F40),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isCheckingOut
                                  ? null
                                  : () => _checkoutOrder(docs, subtotal),
                              icon: const Icon(Icons.check_circle_outline),
                              label: Text(
                                AppText.tr(
                                  ar,
                                  _isCheckingOut
                                      ? 'Processing order...'
                                      : 'Checkout',
                                  _isCheckingOut
                                      ? 'جارٍ إتمام الطلب...'
                                      : 'إتمام الطلب',
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
