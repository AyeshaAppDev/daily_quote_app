import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/quote.dart';
import 'database_service.dart';

class ApiService {
  static const String _baseUrl = 'https://api.quotable.io';
  
  // Fallback quotes for offline mode
  static final List<Map<String, dynamic>> _fallbackQuotes = [
    {
      '_id': 'fallback_1',
      'content': 'Believe in yourself and all that you are. Know that there is something inside you that is greater than any obstacle.',
      'author': 'Christian D. Larson',
      'tags': ['motivational', 'inspiration']
    },
    {
      '_id': 'fallback_2',
      'content': 'Success is not final, failure is not fatal: it is the courage to continue that counts.',
      'author': 'Winston Churchill',
      'tags': ['success', 'courage']
    },
    {
      '_id': 'fallback_3',
      'content': 'The only way to do great work is to love what you do.',
      'author': 'Steve Jobs',
      'tags': ['work', 'passion']
    },
    {
      '_id': 'fallback_4',
      'content': 'In the middle of difficulty lies opportunity.',
      'author': 'Albert Einstein',
      'tags': ['wisdom', 'opportunity']
    },
    {
      '_id': 'fallback_5',
      'content': 'Be yourself; everyone else is already taken.',
      'author': 'Oscar Wilde',
      'tags': ['wisdom', 'authenticity']
    },
  ];

  static Future<Quote> fetchRandomQuote() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/random'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final quote = Quote.fromJson(data);
        await DatabaseService.saveQuote(quote);
        return quote;
      } else {
        throw Exception('Failed to load quote: ${response.statusCode}');
      }
    } catch (e) {
      // Return cached quote or fallback
      return _getOfflineQuote();
    }
  }

  static Future<List<Quote>> fetchQuotesByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/quotes?tags=$category&limit=20'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Quote> quotes = (data['results'] as List)
            .map((json) => Quote.fromJson(json))
            .toList();
        
        // Cache quotes
        for (final quote in quotes) {
          await DatabaseService.saveQuote(quote);
        }
        
        return quotes;
      } else {
        throw Exception('Failed to load quotes');
      }
    } catch (e) {
      // Return cached quotes for this category
      return DatabaseService.getQuotesByCategory(category);
    }
  }

  static Future<List<Quote>> searchQuotes(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search/quotes?query=$query&limit=20'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<Quote> quotes = (data['results'] as List)
            .map((json) => Quote.fromJson(json))
            .toList();
        
        return quotes;
      } else {
        throw Exception('Failed to search quotes');
      }
    } catch (e) {
      // Return local search results
      return DatabaseService.searchQuotes(query);
    }
  }

  static Quote _getOfflineQuote() {
    final cachedQuotes = DatabaseService.getAllQuotes();
    if (cachedQuotes.isNotEmpty) {
      return cachedQuotes[Random().nextInt(cachedQuotes.length)];
    } else {
      // Use fallback quotes
      final fallbackData = _fallbackQuotes[Random().nextInt(_fallbackQuotes.length)];
      return Quote.fromJson(fallbackData);
    }
  }

  static Future<Quote> getTodaysQuote() async {
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    
    // Check if we already have today's quote
    final savedTodayQuote = DatabaseService.getSetting<String>('today_quote_$todayKey');
    if (savedTodayQuote != null) {
      final quote = DatabaseService.getQuoteById(savedTodayQuote);
      if (quote != null) return quote;
    }
    
    // Fetch new quote for today
    final quote = await fetchRandomQuote();
    await DatabaseService.saveSetting('today_quote_$todayKey', quote.id);
    return quote;
  }
}
