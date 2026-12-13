class Book {
  Book({required this.title, required this.author, this.isRead = false});

  final String title;
  final String author;
  bool isRead;
}
