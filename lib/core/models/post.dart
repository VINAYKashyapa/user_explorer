class Post {
  final int? id;
  final String title;
  final String body;
  final int userId;

  const Post({
    this.id,
    required this.title,
    required this.body,
    this.userId = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'userId': userId,
    };
  }
}