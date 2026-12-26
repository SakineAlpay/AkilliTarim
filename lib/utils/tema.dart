
import 'package:material_ui/material_ui.dart';
import 'renkler.dart';

class UygulamaTemasi {
  static ThemeData acikTema = ThemeData(
    useMaterial3: true,
    

    // Uygulamanın genel renkleri
    primaryColor: UygulamaRenkleri.anaRenk,
    scaffoldBackgroundColor: UygulamaRenkleri.arkaPlan,

    colorScheme: ColorScheme.fromSeed(
      seedColor: UygulamaRenkleri.anaRenk,
      primary: UygulamaRenkleri.anaRenk,
      secondary: UygulamaRenkleri.yardimciRenk,
      surface: UygulamaRenkleri.beyaz,
      error: UygulamaRenkleri.hata,
    ),

    // Üst başlık tasarımı
    appBarTheme: const AppBarTheme(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      foregroundColor: UygulamaRenkleri.anaRenk,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: UygulamaRenkleri.anaRenk,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),

    // Buton tasarımı
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: UygulamaRenkleri.anaRenk,
        foregroundColor: UygulamaRenkleri.beyaz,
        minimumSize: const Size(0, 52),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Veri giriş alanlarının tasarımı
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: UygulamaRenkleri.beyaz,

      contentPadding: const EdgeInsets.all(16),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: UygulamaRenkleri.yardimciRenk,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: UygulamaRenkleri.anaRenk,
          width: 2,
        ),
      ),
    ),

    // Genel yazı tasarımı
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: UygulamaRenkleri.yaziRengi,
      ),

      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: UygulamaRenkleri.yaziRengi,
      ),

      bodyMedium: TextStyle(
        fontSize: 15,
        color: UygulamaRenkleri.yaziRengi,
      ),
    ),
  );
}
