import 'package:flutter/material.dart';

Widget buildLanguageActionButton(bool isArabic, VoidCallback onToggle) {
  return TextButton.icon(
    onPressed: onToggle,
    icon: const Icon(Icons.language, color: Colors.white, size: 18),
    label: Text(
      isArabic ? 'EN' : 'عربي',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}
