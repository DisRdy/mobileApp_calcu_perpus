// ─────────────────────────────────────────────────────────────────────────────
// Library Management System — OOP Model Classes
// Contains Book, Member, and Library classes with proper encapsulation.
// ─────────────────────────────────────────────────────────────────────────────

// ── Book (Buku) Class ────────────────────────────────────────────────────────
/// Represents a single book in the library.
class Book {
  final String title;
  final String author;
  final String isbn;
  final int publishYear;
  bool isAvailable; // true = can be borrowed, false = already borrowed

  Book({
    required this.title,
    required this.author,
    required this.isbn,
    required this.publishYear,
    this.isAvailable = true,
  });

  /// Mark this book as borrowed (not available).
  void borrow() {
    isAvailable = false;
  }

  /// Mark this book as returned (available again).
  void returnBook() {
    isAvailable = true;
  }

  /// Returns a formatted string with the book's information.
  String getInfo() {
    final status = isAvailable ? 'Available' : 'Borrowed';
    return '$title by $author ($publishYear) — ISBN: $isbn [$status]';
  }
}

// ── Member (Anggota) Class ───────────────────────────────────────────────────
/// Represents a library member who can borrow and return books.
class Member {
  final String name;
  final String memberId;
  final List<Book> borrowedBooks; // books currently held by this member

  Member({
    required this.name,
    required this.memberId,
    List<Book>? borrowedBooks,
  }) : borrowedBooks = borrowedBooks ?? [];

  /// Borrow a [book] and add it to this member's borrowed list.
  /// Returns an error message if the book is already borrowed, or null on success.
  String? borrowBook(Book book) {
    if (!book.isAvailable) {
      return '"${book.title}" is already borrowed by someone else.';
    }
    book.borrow();
    borrowedBooks.add(book);
    return null; // success
  }

  /// Return a [book] back to the library.
  /// Returns an error message if this member hasn't borrowed the book, or null on success.
  String? returnBook(Book book) {
    if (!borrowedBooks.contains(book)) {
      return 'You have not borrowed "${book.title}".';
    }
    book.returnBook();
    borrowedBooks.remove(book);
    return null; // success
  }

  /// Returns a formatted string with the member's information.
  String getInfo() {
    final bookList = borrowedBooks.isEmpty
        ? 'None'
        : borrowedBooks.map((b) => b.title).join(', ');
    return '$name (ID: $memberId) — Borrowed: $bookList';
  }
}

// ── Library (Perpustakaan) Class ─────────────────────────────────────────────
/// Manages a collection of books and members.
class Library {
  final String name;
  final List<Book> books;
  final List<Member> members;

  Library({
    required this.name,
    List<Book>? books,
    List<Member>? members,
  })  : books = books ?? [],
        members = members ?? [];

  /// Add a new book to the library's collection.
  void addBook(Book book) {
    books.add(book);
  }

  /// Add a new member to the library.
  void addMember(Member member) {
    members.add(member);
  }

  /// Search books by keyword (matches title or author, case-insensitive).
  List<Book> searchBook(String keyword) {
    final lower = keyword.toLowerCase();
    return books
        .where((b) =>
            b.title.toLowerCase().contains(lower) ||
            b.author.toLowerCase().contains(lower))
        .toList();
  }

  /// Returns only the books that are currently available.
  List<Book> getAvailableBooks() {
    return books.where((b) => b.isAvailable).toList();
  }

  /// Returns a map with library statistics.
  Map<String, int> getStatistics() {
    final total = books.length;
    final available = books.where((b) => b.isAvailable).length;
    final borrowed = total - available;
    return {
      'total': total,
      'available': available,
      'borrowed': borrowed,
    };
  }
}

// ── Factory: creates a pre-populated library with sample data ────────────────
/// Creates a Library instance with 5 books and 3 members for demonstration.
Library createSampleLibrary() {
  // ── 5 initial books
  final books = [
    Book(
      title: 'Flutter in Action',
      author: 'Eric Windmill',
      isbn: '978-1617296147',
      publishYear: 2020,
    ),
    Book(
      title: 'Dart Apprentice',
      author: 'Jonathan Sande',
      isbn: '978-1950325009',
      publishYear: 2021,
    ),
    Book(
      title: 'Clean Code',
      author: 'Robert C. Martin',
      isbn: '978-0132350884',
      publishYear: 2008,
    ),
    Book(
      title: 'Design Patterns',
      author: 'Erich Gamma',
      isbn: '978-0201633610',
      publishYear: 1994,
    ),
    Book(
      title: 'The Pragmatic Programmer',
      author: 'David Thomas',
      isbn: '978-0135957059',
      publishYear: 2019,
    ),
  ];

  // ── 3 initial members
  final members = [
    Member(name: 'Raditya Disna', memberId: 'M001'),
    Member(name: 'Andi Prasetyo', memberId: 'M002'),
    Member(name: 'Siti Nurhaliza', memberId: 'M003'),
  ];

  return Library(name: 'Perpustakaan Digital', books: books, members: members);
}
