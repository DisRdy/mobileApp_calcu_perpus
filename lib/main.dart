// ─────────────────────────────────────────────────────────────────────────────
// Main Entry Point — Calculator App
// Sets up the Material 3 theme and bottom navigation between pages.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'pages/calculator_page.dart';
import 'pages/task2_page.dart';

void main() {
  runApp(const MyApp());
}

// ── Root Application Widget ──────────────────────────────────────────────────

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Calculator',
      debugShowCheckedModeBanner: false,

      // ── Dark theme with a deep indigo accent (Material 3) ──
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6C63FF), // vibrant indigo-purple
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
      ),

      home: const MainScreen(),
    );
  }
}

// ── Main Screen with Bottom Navigation ───────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Index of the currently selected page (0 = Calculator, 1 = Task 2)
  int _currentIndex = 0;

  // The two pages accessible via the bottom navigation bar
  final List<Widget> _pages = [
    const CalculatorPage(),
    const Task2Page(),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      // ── App Bar ────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: cs.surface,
        title: Text(
          _currentIndex == 0 ? 'Calculator' : 'Perpustakaan Digital',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),

      // ── Page Body ─────────────────────────────────────────────────────
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // ── Bottom Navigation Bar ─────────────────────────────────────────
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Perpustakaan Digital',
          ),
        ],
      ),
    );
  }
}
