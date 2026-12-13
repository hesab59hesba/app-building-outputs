import 'package:flutter/foundation.dart';

import '../models/book.dart';

class ReadingList extends ChangeNotifier {
  ReadingList() {
    _books.addAll([
      Book(title: 'The Hobbit', author: 'J.R.R. Tolkien'),
      Book(title: 'Dune', author: 'Frank Herbert'),
      Book(title: 'The Left Hand of Darkness', author: 'Ursula K. Le Guin'),
      Book(title: 'Fahrenheit 451', author: 'Ray Bradbury'),
    ]);
  }

  final List<Book> _books = [];

  List<Book> get books => List.unmodifiable(_books);

  int get unreadCount => _books.where((b) => !b.isRead).length;

  void add(String title, String author) {
    _books.add(Book(title: title.trim(), author: author.trim()));
    notifyListeners();
  }

  void toggleRead(int index) {
    _books[index].isRead = !_books[index].isRead;
    notifyListeners();
  }

  void removeAt(int index) {
    _books.removeAt(index);
    notifyListeners();
  }
}
