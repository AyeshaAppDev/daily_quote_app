import 'package:daily_quote_app/main.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/quote.dart';

class DatabaseService {
  static const String _quotesBoxName = 'quotes';
  static const String _favoritesBoxName = 'favorites';
  static const String _settingsBoxName = 'settings';
  
  static Box<Quote>? _quotesBox;
  static Box<Quote>? _favoritesBox;
  static Box? _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapter only if not already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(QuoteAdapter());
    }
    
    _quotesBox = await Hive.openBox<Quote>(_quotesBoxName);
    _favoritesBox = await Hive.openBox<Quote>(_favoritesBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  // Quote operations
  static Future<void> saveQuote(Quote quote) async {
    await _quotesBox?.put(quote.id, quote);
  }

  static List<Quote> getAllQuotes() {
    return _quotesBox?.values.toList() ?? [];
  }

  static Quote? getQuoteById(String id) {
    return _quotesBox?.get(id);
  }

  // Favorites operations
  static Future<void> addToFavorites(Quote quote) async {
    quote.isFavorite = true;
    await _favoritesBox?.put(quote.id, quote);
    await saveQuote(quote);
  }

  static Future<void> removeFromFavorites(String quoteId) async {
    await _favoritesBox?.delete(quoteId);
    final quote = getQuoteById(quoteId);
    if (quote != null) {
      quote.isFavorite = false;
      await saveQuote(quote);
    }
  }

  static List<Quote> getFavorites() {
    return _favoritesBox?.values.toList() ?? [];
  }

  static bool isFavorite(String quoteId) {
    return _favoritesBox?.containsKey(quoteId) ?? false;
  }

  // Settings operations
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox?.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox?.get(key, defaultValue: defaultValue) as T?;
  }

  // Search functionality
  static List<Quote> searchQuotes(String query) {
    final allQuotes = getAllQuotes();
    return allQuotes.where((quote) {
      return quote.content.toLowerCase().contains(query.toLowerCase()) ||
             quote.author.toLowerCase().contains(query.toLowerCase()) ||
             quote.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
    }).toList();
  }

  // Category filtering
  static List<Quote> getQuotesByCategory(String category) {
    final allQuotes = getAllQuotes();
    return allQuotes.where((quote) => quote.category == category).toList();
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _quotesBox?.clear();
    await _favoritesBox?.clear();
    await _settingsBox?.clear();
  }
}