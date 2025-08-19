import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/database_service.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  String _selectedFont = 'Roboto';
  double _fontSize = 18.0;

  bool get isDarkMode => _isDarkMode;
  String get selectedFont => _selectedFont;
  double get fontSize => _fontSize;

  ThemeProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    _isDarkMode = DatabaseService.getSetting<bool>('dark_mode', defaultValue: false) ?? false;
    _selectedFont = DatabaseService.getSetting<String>('font_family', defaultValue: 'Roboto') ?? 'Roboto';
    _fontSize = DatabaseService.getSetting<double>('font_size', defaultValue: 18.0) ?? 18.0;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    DatabaseService.saveSetting('dark_mode', _isDarkMode);
    notifyListeners();
  }

  void setFont(String font) {
    _selectedFont = font;
    DatabaseService.saveSetting('font_family', _selectedFont);
    notifyListeners();
  }

  void setFontSize(double size) {
    _fontSize = size;
    DatabaseService.saveSetting('font_size', _fontSize);
    notifyListeners();
  }

  ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.blue,
      primaryColor: Colors.blue[600],
      scaffoldBackgroundColor: Colors.grey[50],
      textTheme: GoogleFonts.getTextTheme(_selectedFont, ThemeData.light().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.getFont(_selectedFont, 
          fontSize: 20, 
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.blue,
      primaryColor: Colors.blue[400],
      scaffoldBackgroundColor: Colors.grey[900],
      textTheme: GoogleFonts.getTextTheme(_selectedFont, ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[850],
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.getFont(_selectedFont, 
          fontSize: 20, 
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        color: Colors.grey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[400],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
    );
  }
}