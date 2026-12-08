import 'package:flutter/material.dart';
import 'package:nasagh_store/utils/app_text.dart';
import 'package:nasagh_store/widgets/language_action_button.dart';
import 'package:nasagh_store/data/plant_catalog.dart';

class CareGuideTab extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;

  const CareGuideTab({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final ar = isArabic;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.tr(ar, 'Plant Care Reminders', 'تنبيهات العناية بالنباتات'),
        ),
        actions: [buildLanguageActionButton(ar, onToggleLanguage)],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: kCatalogPlants.length,
        itemBuilder: (context, index) {
          final p = kCatalogPlants[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE3EFE5),
                child: Icon(Icons.water_drop, color: Color(0xFF2E6F40)),
              ),
              title: Text(
                p.name(ar),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${AppText.tr(ar, 'Light', 'الإضاءة')}: ${p.sunlight(ar)}\n'
                '${AppText.tr(ar, 'Water', 'الري')}: ${p.watering(ar)}',
              ),
              isThreeLine: true,
              trailing: Chip(label: Text(p.careLevel(ar))),
            ),
          );
        },
      ),
    );
  }
}
