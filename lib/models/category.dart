class QuoteCategory {
  final String name;
  final String icon;
  final String description;
  final List<String> keywords;

  const QuoteCategory({
    required this.name,
    required this.icon,
    required this.description,
    required this.keywords,
  });

  static const List<QuoteCategory> categories = [
    QuoteCategory(
      name: 'Motivation',
      icon: '🔥',
      description: 'Inspirational and motivational quotes',
      keywords: ['motivational', 'motivation', 'inspirational', 'inspire'],
    ),
    QuoteCategory(
      name: 'Success',
      icon: '🏆',
      description: 'Quotes about achievement and success',
      keywords: ['success', 'achievement', 'business', 'entrepreneur'],
    ),
    QuoteCategory(
      name: 'Love',
      icon: '❤️',
      description: 'Quotes about love and relationships',
      keywords: ['love', 'relationship', 'friendship', 'heart'],
    ),
    QuoteCategory(
      name: 'Wisdom',
      icon: '🧠',
      description: 'Philosophical and wise quotes',
      keywords: ['wisdom', 'philosophy', 'life', 'truth'],
    ),
    QuoteCategory(
      name: 'Islamic',
      icon: '🕌',
      description: 'Islamic quotes and teachings',
      keywords: ['islamic', 'islam', 'quran', 'prophet'],
    ),
    QuoteCategory(
      name: 'General',
      icon: '💭',
      description: 'General life quotes',
      keywords: ['general', 'life', 'thoughts'],
    ),
  ];
}