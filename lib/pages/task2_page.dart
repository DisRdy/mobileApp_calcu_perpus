// ─────────────────────────────────────────────────────────────────────────────
// Task 2 — Library Management System UI
// Interactive page for browsing books, borrowing, returning, and viewing
// member information. Uses OOP models from library_models.dart.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/library_models.dart';

class Task2Page extends StatefulWidget {
  const Task2Page({super.key});

  @override
  State<Task2Page> createState() => _Task2PageState();
}

class _Task2PageState extends State<Task2Page> {
  // ── Library instance with pre-loaded sample data
  final Library _library = createSampleLibrary();

  // ── Currently selected member (for borrowing)
  late Member _selectedMember;

  // ── Search query for searchBook()
  String _searchQuery = '';

  // ── Filter toggle for getAvailableBooks()
  bool _showAvailableOnly = false;

  // ── Controllers for the Add Book dialog
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _isbnController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  // ── Controllers for the Add Member dialog
  final TextEditingController _memberNameController = TextEditingController();
  final TextEditingController _memberIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Default to the first member
    _selectedMember = _library.members.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _yearController.dispose();
    _memberNameController.dispose();
    _memberIdController.dispose();
    super.dispose();
  }

  // ── Show a themed SnackBar (success or error) ─────────────────────────────
  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : Colors.green[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Borrow a book for the selected member ─────────────────────────────────
  void _borrowBook(Book book) {
    setState(() {
      final error = _selectedMember.borrowBook(book);
      if (error != null) {
        _showMessage(error, isError: true);
      } else {
        _showMessage(
          '${_selectedMember.name} borrowed "${book.title}"',
        );
      }
    });
  }

  // ── Return a book from a specific member ──────────────────────────────────
  void _returnBook(Member member, Book book) {
    setState(() {
      final error = member.returnBook(book);
      if (error != null) {
        _showMessage(error, isError: true);
      } else {
        _showMessage(
          '${member.name} returned "${book.title}"',
        );
      }
    });
  }

  // ── Show Add Book dialog — uses library.addBook() ─────────────────────────
  void _showAddBookDialog() {
    final ColorScheme cs = Theme.of(context).colorScheme;
    // Clear controllers
    _titleController.clear();
    _authorController.clear();
    _isbnController.clear();
    _yearController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.add_circle_rounded, color: cs.primary),
            const SizedBox(width: 10),
            const Text('Add New Book',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Flutter Complete Reference',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  hintText: 'e.g. Alberto Miola',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _isbnController,
                decoration: const InputDecoration(
                  labelText: 'ISBN',
                  hintText: 'e.g. 978-1234567890',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Publish Year',
                  hintText: 'e.g. 2023',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = _titleController.text.trim();
              final author = _authorController.text.trim();
              final isbn = _isbnController.text.trim();
              final yearText = _yearController.text.trim();

              // Validate all fields
              if (title.isEmpty || author.isEmpty || isbn.isEmpty || yearText.isEmpty) {
                _showMessage('Please fill in all fields.', isError: true);
                return;
              }
              final int? year = int.tryParse(yearText);
              if (year == null) {
                _showMessage('Invalid year.', isError: true);
                return;
              }

              // ── Use library.addBook() to add the new book
              final newBook = Book(
                title: title,
                author: author,
                isbn: isbn,
                publishYear: year,
              );
              setState(() {
                _library.addBook(newBook);
              });

              Navigator.of(context).pop();
              _showMessage('"$title" added to the library!');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ── Get the filtered book list using searchBook() and getAvailableBooks()
  List<Book> _getFilteredBooks() {
    List<Book> books;

    // Use Library.searchBook() when there is a search query
    if (_searchQuery.isNotEmpty) {
      books = _library.searchBook(_searchQuery);
    } else {
      books = _library.books;
    }

    // Use Library.getAvailableBooks() when filter is on
    if (_showAvailableOnly) {
      final availableBooks = _library.getAvailableBooks();
      books = books.where((b) => availableBooks.contains(b)).toList();
    }

    return books;
  }

  // ── Show Add Member dialog — uses library.addMember() ─────────────────────
  void _showAddMemberDialog() {
    final ColorScheme cs = Theme.of(context).colorScheme;
    // Auto-generate next member ID
    final nextId = 'M${(_library.members.length + 1).toString().padLeft(3, '0')}';
    _memberNameController.clear();
    _memberIdController.text = nextId;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.person_add_rounded, color: cs.primary),
            const SizedBox(width: 10),
            const Text('Add New Member',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _memberNameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. John Doe',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _memberIdController,
              decoration: const InputDecoration(
                labelText: 'Member ID',
                hintText: 'e.g. M004',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = _memberNameController.text.trim();
              final id = _memberIdController.text.trim();

              if (name.isEmpty || id.isEmpty) {
                _showMessage('Please fill in all fields.', isError: true);
                return;
              }

              // ── Use library.addMember()
              final newMember = Member(name: name, memberId: id);
              setState(() {
                _library.addMember(newMember);
              });

              Navigator.of(context).pop();
              _showMessage('"$name" added as a member!');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ── Build UI ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool isWide = MediaQuery.of(context).size.width > 600;
    final filteredBooks = _getFilteredBooks();

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: Container(
            width: isWide ? 560 : double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 0 : 16,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────────────────────────────
                _buildHeader(cs),
                const SizedBox(height: 24),

                // ── Statistics Cards — uses library.getStatistics() ─────
                _buildStatistics(cs),
                const SizedBox(height: 28),

                // ── Books Section ───────────────────────────────────────
                _buildSectionTitle(cs, Icons.menu_book_rounded, 'Books'),
                const SizedBox(height: 10),

                // ── Search bar — uses library.searchBook()
                _buildSearchBar(cs),
                const SizedBox(height: 10),

                // ── Filter toggle + Add Book button
                Row(
                  children: [
                    // Available-only filter chip — uses library.getAvailableBooks()
                    FilterChip(
                      label: const Text('Available Only'),
                      selected: _showAvailableOnly,
                      onSelected: (value) {
                        setState(() {
                          _showAvailableOnly = value;
                        });
                      },
                      avatar: Icon(
                        _showAvailableOnly
                            ? Icons.check_circle_rounded
                            : Icons.filter_list_rounded,
                        size: 18,
                      ),
                    ),
                    const Spacer(),
                    // Add Book button — uses library.addBook()
                    FilledButton.tonalIcon(
                      onPressed: _showAddBookDialog,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Book', style: TextStyle(fontSize: 13)),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Member selector for borrowing
                _buildMemberSelector(cs),
                const SizedBox(height: 12),

                // ── Book list (filtered by search and availability)
                ...filteredBooks.map((book) => _buildBookCard(cs, book)),

                const SizedBox(height: 28),

                // ── Members Section ─────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildSectionTitle(cs, Icons.people_rounded, 'Members'),
                    ),
                    // Add Member button — uses library.addMember()
                    FilledButton.tonalIcon(
                      onPressed: _showAddMemberDialog,
                      icon: const Icon(Icons.person_add_rounded, size: 18),
                      label: const Text('Add Member', style: TextStyle(fontSize: 13)),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Member list
                ..._library.members
                    .map((member) => _buildMemberCard(cs, member)),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // UI BUILDER METHODS
  // ═══════════════════════════════════════════════════════════════════════════

  // ── Header with icon and title
  Widget _buildHeader(ColorScheme cs) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [cs.primary, cs.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child:
              Icon(Icons.local_library_rounded, size: 44, color: cs.onPrimary),
        ),
        const SizedBox(height: 14),
        Text(
          _library.name,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Browse, borrow, and return books',
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  // ── Statistics row (Total / Borrowed / Available)
  Widget _buildStatistics(ColorScheme cs) {
    final stats = _library.getStatistics();
    return Row(
      children: [
        _statCard(cs, 'Total', stats['total']!, Icons.library_books_rounded,
            cs.primaryContainer, cs.onPrimaryContainer),
        const SizedBox(width: 10),
        _statCard(cs, 'Borrowed', stats['borrowed']!,
            Icons.bookmark_remove_rounded, cs.errorContainer, cs.onErrorContainer),
        const SizedBox(width: 10),
        _statCard(cs, 'Available', stats['available']!,
            Icons.bookmark_added_rounded, Colors.green.withValues(alpha: 0.2), Colors.green[300]!),
      ],
    );
  }

  // ── Single statistic card
  Widget _statCard(ColorScheme cs, String label, int value, IconData icon,
      Color bg, Color fg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: fg, size: 24),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: fg),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section title (e.g. "Books", "Members")
  Widget _buildSectionTitle(ColorScheme cs, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: cs.primary, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }

  // ── Search bar — triggers library.searchBook() via _getFilteredBooks()
  Widget _buildSearchBar(ColorScheme cs) {
    return TextField(
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search by title or author...',
        prefixIcon: Icon(Icons.search_rounded, color: cs.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.3),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  // ── Dropdown to choose which member will borrow
  Widget _buildMemberSelector(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
        color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Member>(
          value: _selectedMember,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down_rounded, color: cs.primary),
          hint: const Text('Select Member'),
          items: _library.members.map((Member m) {
            return DropdownMenuItem<Member>(
              value: m,
              child: Text(
                '${m.name} (${m.memberId})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            );
          }).toList(),
          onChanged: (Member? value) {
            if (value != null) {
              setState(() {
                _selectedMember = value;
              });
            }
          },
        ),
      ),
    );
  }

  // ── Book card with availability status and borrow button
  Widget _buildBookCard(ColorScheme cs, Book book) {
    final bool available = book.isAvailable;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title row with availability indicator
            Row(
              children: [
                // Green/red dot
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: available ? Colors.green : Colors.redAccent,
                  ),
                ),
                const SizedBox(width: 10),
                // Book title
                Expanded(
                  child: Text(
                    book.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                // Status chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: available
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.redAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    available ? 'Available' : 'Borrowed',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: available ? Colors.green[300] : Colors.redAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Info button — shows book.getInfo() in a dialog
                IconButton(
                  onPressed: () => _showInfoDialog(
                    'Book Info',
                    book.getInfo(),
                  ),
                  icon: Icon(Icons.info_outline_rounded,
                      size: 20, color: cs.primary),
                  tooltip: 'Show Info',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Author, year, ISBN
            Text(
              '${book.author}  •  ${book.publishYear}',
              style: TextStyle(
                  fontSize: 13, color: cs.onSurfaceVariant, height: 1.4),
            ),
            Text(
              'ISBN: ${book.isbn}',
              style: TextStyle(fontSize: 12, color: cs.outline),
            ),
            const SizedBox(height: 12),

            // ── Borrow button (only when available)
            SizedBox(
              width: double.infinity,
              child: available
                  ? FilledButton.tonalIcon(
                      onPressed: () => _borrowBook(book),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(
                        'Borrow for ${_selectedMember.name}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
                  // Show who borrowed it and a disabled look
                  : OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.block_rounded, size: 18),
                      label: const Text('Currently Borrowed',
                          style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Show a dialog with getInfo() output ──────────────────────────────────
  void _showInfoDialog(String title, String info) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.info_rounded, color: cs.primary),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          info,
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ── Member card with borrowed books and return buttons
  Widget _buildMemberCard(ColorScheme cs, Member member) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Member header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    member.name[0],
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: cs.onPrimaryContainer,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'ID: ${member.memberId}',
                        style:
                            TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                // borrowed count badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${member.borrowedBooks.length} book(s)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Info button — shows member.getInfo() in a dialog
                IconButton(
                  onPressed: () => _showInfoDialog(
                    'Member Info',
                    member.getInfo(),
                  ),
                  icon: Icon(Icons.info_outline_rounded,
                      size: 20, color: cs.primary),
                  tooltip: 'Show Info',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            // ── Borrowed books list (with return buttons)
            if (member.borrowedBooks.isNotEmpty) ...[
              const SizedBox(height: 14),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.4)),
              const SizedBox(height: 8),
              Text(
                'Borrowed Books:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),

              // Each borrowed book with a return button
              ...member.borrowedBooks.map(
                (book) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.book_rounded, size: 18, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          book.title,
                          style: TextStyle(
                              fontSize: 13, color: cs.onSurface, height: 1.3),
                        ),
                      ),
                      SizedBox(
                        height: 32,
                        child: FilledButton.tonalIcon(
                          onPressed: () => _returnBook(member, book),
                          icon: const Icon(Icons.upload_rounded, size: 14),
                          label: const Text('Return',
                              style: TextStyle(fontSize: 12)),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'No books borrowed.',
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: cs.outline,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
