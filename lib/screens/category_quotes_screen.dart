import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/category.dart';
import '../models/quote.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../providers/theme_provider.dart';

class CategoryQuotesScreen extends StatefulWidget {
  final QuoteCategory category;

  const CategoryQuotesScreen({Key? key, required this.category}) : super(key: key);

  @override
  _CategoryQuotesScreenState createState() => _CategoryQuotesScreenState();
}

class _CategoryQuotesScreenState extends State<CategoryQuotesScreen> {
  List<Quote> _quotes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    setState(() => _isLoading = true);
    try {
      final quotes = await ApiService.fetchQuotesByCategory(widget.category.name);
      setState(() {
        _quotes = quotes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load quotes'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleFavorite(Quote quote) async {
    try {
      if (DatabaseService.isFavorite(quote.id)) {
        await DatabaseService.removeFromFavorites(quote.id);
      } else {
        await DatabaseService.addToFavorites(quote);
      }
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update favorites'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _shareQuote(Quote quote) {
    final shareText = '"${quote.content}"\n\n- ${quote.author}\n\nShared from Daily Quote App';
    Share.share(shareText);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category.name} Quotes'),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: themeProvider.isDarkMode
                ? [Colors.grey[900]!, Colors.grey[800]!]
                : [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _quotes.isEmpty
                ? const Center(
                    child: Text(
                      'No quotes found for this category',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _quotes.length,
                    itemBuilder: (context, index) {
                      final quote = _quotes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quote.content,
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '- ${quote.author}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      DatabaseService.isFavorite(quote.id)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: DatabaseService.isFavorite(quote.id)
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                    onPressed: () => _toggleFavorite(quote),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.share),
                                    onPressed: () => _shareQuote(quote),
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
    );
  }
}