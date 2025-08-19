import 'package:hive/hive.dart';

part 'quote.g.dart';

@HiveType(typeId: 0)
class Quote extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String content;
  
  @HiveField(2)
  final String author;
  
  @HiveField(3)
  final List<String> tags;
  
  @HiveField(4)
  final String category;
  
  @HiveField(5)
  final DateTime dateAdded;
  
  @HiveField(6)
  bool isFavorite;

  Quote({
    required this.id,
    required this.content,
    required this.author,
    required this.tags,
    required this.category,
    required this.dateAdded,
    this.isFavorite = false,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      content: json['content'] ?? '',
      author: json['author'] ?? 'Unknown',
      tags: List<String>.from(json['tags'] ?? []),
      category: _categorizeQuote(List<String>.from(json['tags'] ?? [])),
      dateAdded: DateTime.now(),
    );
  }

  static String _categorizeQuote(List<String> tags) {
    if (tags.any((tag) => ['motivational', 'motivation', 'inspirational'].contains(tag.toLowerCase()))) {
      return 'Motivation';
    } else if (tags.any((tag) => ['success', 'achievement', 'business'].contains(tag.toLowerCase()))) {
      return 'Success';
    } else if (tags.any((tag) => ['love', 'relationship', 'friendship'].contains(tag.toLowerCase()))) {
      return 'Love';
    } else if (tags.any((tag) => ['wisdom', 'philosophy', 'life'].contains(tag.toLowerCase()))) {
      return 'Wisdom';
    } else {
      return 'General';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': author,
      'tags': tags,
      'category': category,
      'dateAdded': dateAdded.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }
}