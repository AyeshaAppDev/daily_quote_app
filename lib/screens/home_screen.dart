import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../models/quote.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../providers/theme_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Quote? _currentQuote;
  bool _isLoading = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _loadTodaysQuote();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadTodaysQuote() async {
    setState(() => _isLoading = true);
    try {
      final quote = await ApiService.getTodaysQuote();
      setState(() {
        _currentQuote = quote;
        _isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load quote');
    }
  }

  Future<void> _refreshQuote() async {
    _fadeController.reset();
    setState(() => _isLoading = true);
    try {
      final quote = await ApiService.fetchRandomQuote();
      setState(() {
        _currentQuote = quote;
        _isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to refresh quote');
    }
  }

  Future<void> _toggleFavorite() async {
    if (_currentQuote == null) return;
    
    try {
      if (DatabaseService.isFavorite(_currentQuote!.id)) {
        await DatabaseService.removeFromFavorites(_currentQuote!.id);
        _showSuccessSnackBar('Removed from favorites');
      } else {
        await DatabaseService.addToFavorites(_currentQuote!);
        _showSuccessSnackBar('Added to favorites');
      }
      setState(() {}); // Refresh UI
    } catch (e) {
      _showErrorSnackBar('Failed to update favorites');
    }
  }

  void _shareQuote() {
    if (_currentQuote == null) return;
    
    final shareText = '"${_currentQuote!.content}"\n\n- ${_currentQuote!.author}\n\nShared from Daily Quote App';
    Share.share(shareText);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Quote'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, '/search'),
          ),
        ],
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
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading your daily inspiration...'),
                  ],
                ),
              )
            : _currentQuote == null
                ? const Center(
                    child: Text('No quote available'),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshQuote,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
                          
                          // Quote Card
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: themeProvider.isDarkMode
                                        ? [Colors.grey[800]!, Colors.grey[700]!]
                                        : [Colors.white, Colors.blue[50]!],
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // Quote Icon
                                    Icon(
                                      Icons.format_quote,
                                      size: 40,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    const SizedBox(height: 20),
                                    
                                    // Quote Text
                                    AnimatedTextKit(
                                      key: ValueKey(_currentQuote!.id),
                                      animatedTexts: [
                                        TypewriterAnimatedText(
                                          _currentQuote!.content,
                                          textStyle: TextStyle(
                                            fontSize: themeProvider.fontSize,
                                            fontWeight: FontWeight.w500,
                                            height: 1.5,
                                          ),
                                          speed: const Duration(milliseconds: 50),
                                        ),
                                      ],
                                      totalRepeatCount: 1,
                                      displayFullTextOnTap: true,
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    // Author
                                    Text(
                                      '- ${_currentQuote!.author}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontStyle: FontStyle.italic,
                                        color: Theme.of(context).primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Category Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _currentQuote!.category,
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // Action Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Favorite Button
                              _ActionButton(
                                icon: DatabaseService.isFavorite(_currentQuote!.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                label: 'Save',
                                color: Colors.red,
                                onPressed: _toggleFavorite,
                              ),
                              
                              // Refresh Button
                              _ActionButton(
                                icon: Icons.refresh,
                                label: 'New Quote',
                                color: Colors.blue,
                                onPressed: _refreshQuote,
                              ),
                              
                              // Share Button
                              _ActionButton(
                                icon: Icons.share,
                                label: 'Share',
                                color: Colors.green,
                                onPressed: _shareQuote,
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FloatingActionButton(
          heroTag: label,
          onPressed: onPressed,
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}