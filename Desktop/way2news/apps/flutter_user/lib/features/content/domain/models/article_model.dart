/// Domain model for articles in the Way2News application.
class Article {
  const Article({
    required this.id,
    required this.headline,
    required this.excerpt,
    required this.content,
    required this.category,
    required this.location,
    required this.publishedAt,
    required this.author,
    this.imageUrl = '',
    this.isBookmarked = false,
    this.isRead = false,
  });

  final String id;
  final String headline;
  final String excerpt;
  final String content;
  final String category;
  final String location;
  final DateTime publishedAt;
  final String author;
  final String imageUrl;
  final bool isBookmarked;
  final bool isRead;

  Article copyWith({
    String? id,
    String? headline,
    String? excerpt,
    String? content,
    String? category,
    String? location,
    DateTime? publishedAt,
    String? author,
    String? imageUrl,
    bool? isBookmarked,
    bool? isRead,
  }) {
    return Article(
      id: id ?? this.id,
      headline: headline ?? this.headline,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      category: category ?? this.category,
      location: location ?? this.location,
      publishedAt: publishedAt ?? this.publishedAt,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'headline': headline,
      'excerpt': excerpt,
      'content': content,
      'category': category,
      'location': location,
      'publishedAt': publishedAt.millisecondsSinceEpoch,
      'author': author,
      'imageUrl': imageUrl,
      'isBookmarked': isBookmarked ? 1 : 0,
      'isRead': isRead ? 1 : 0,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'lastAccessed': 0,
      'syncStatus': 'synced',
    };
  }

  static Article fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      headline: json['headline'],
      excerpt: json['excerpt'],
      content: json['content'],
      category: json['category'],
      location: json['location'],
      publishedAt: DateTime.fromMillisecondsSinceEpoch(json['publishedAt']),
      author: json['author'],
      imageUrl: json['imageUrl'] ?? '',
      isBookmarked: json['isBookmarked'] == 1,
      isRead: json['isRead'] == 1,
    );
  }
}
