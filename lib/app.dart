import 'package:flutter/material.dart';
import 'package:nasagh_store/screens/main_navigation_screen.dart';

class NasaghMarketApp extends StatefulWidget {
  const NasaghMarketApp({super.key});

  @override
  State<NasaghMarketApp> createState() => _NasaghMarketAppState();
}

class _NasaghMarketAppState extends State<NasaghMarketApp> {
  Locale _locale = const Locale('en');

  void _toggleLanguage() {
    setState(() {
      _locale = _locale.languageCode == 'en'
          ? const Locale('ar')
          : const Locale('en');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _locale.languageCode == 'ar';

    return MaterialApp(
      title: 'Nasagh Store',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E6F40),
          primary: const Color(0xFF2E6F40),
          secondary: const Color(0xFF8FBC8F),
          surface: const Color(0xFFF7F9F7),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2E6F40),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: MainNavigationScreen(
        isArabic: isArabic,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}
