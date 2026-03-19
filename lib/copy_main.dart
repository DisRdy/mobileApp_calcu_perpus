import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Artikel Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3F51B5), // Indigo
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// ─── Main Screen (Navigation) ───────────────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // List of pages for the bottom navigation
  final List<Widget> _pages = const [
    HomeTab(),
    ArticleTab(),
    VideoTutorialsTab(),
    AboutTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        title: const Text(
          'Flutter Artikel App',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      backgroundColor: cs.surfaceContainerLowest,
      // Use IndexedStack to preserve the state of YoutubePlayers across tabs
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Artikel',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library_rounded),
            label: 'Video',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}

// ─── Tab 1: Article Page ────────────────────────────────────────────────────

class ArticleTab extends StatefulWidget {
  const ArticleTab({super.key});

  @override
  State<ArticleTab> createState() => _ArticleTabState();
}

class _ArticleTabState extends State<ArticleTab> {
  late YoutubePlayerController _youtubeController;

  @override
  void initState() {
    super.initState();
    _youtubeController = YoutubePlayerController(
      initialVideoId: 'fq4N0hgOWzU', // Flutter official intro video
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _youtubeController.dispose();
    super.dispose();
  }

  Future<void> _launchFlutterWebsite() async {
    final Uri url = Uri.parse('https://flutter.dev');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 720;
    final contentWidth = isWide ? 680.0 : double.infinity;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: Container(
            width: contentWidth,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 0 : 16,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFeaturedImage(cs),
                const SizedBox(height: 24),
                _buildArticleHeader(cs),
                const SizedBox(height: 20),
                _buildArticleBody(cs),
                const SizedBox(height: 28),
                _buildDivider(cs),
                const SizedBox(height: 28),
                _buildVideoSection(cs),
                const SizedBox(height: 28),
                _buildDivider(cs),
                const SizedBox(height: 28),
                _buildCallToAction(cs),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Featured Image
  Widget _buildFeaturedImage(ColorScheme cs) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Image.asset(
            'assets/flutter-seeklogo.png',
            width: double.infinity,
            height: 220,
            fit: BoxFit.contain, // Because it's a logo
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: 220,
                color: cs.surfaceContainerHighest,
                child: Center(
                  child: Icon(Icons.image_not_supported_outlined,
                      size: 48, color: cs.outline),
                ),
              );
            },
          ),
          // Gradient overlay at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
          ),
          // Badge label
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Mobile Programming',
                style: TextStyle(
                  color: cs.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Article Header
  Widget _buildArticleHeader(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mengenal Flutter: Framework UI Modern dari Google',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
            height: 1.3,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),
        // Author / meta row
        Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: cs.primaryContainer,
              child: Text(
                'RD',
                style: TextStyle(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Disna Radita (2401010147)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: cs.onSurface,
                  ),
                ),
                Text(
                  '7 Maret 2026  •  5 min read',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.outline,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // ── Article Body
  Widget _buildArticleBody(ColorScheme cs) {
    final bodyStyle = TextStyle(
      fontSize: 15,
      height: 1.75,
      color: cs.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flutter adalah framework open-source yang dikembangkan oleh Google '
          'untuk membangun aplikasi multi-platform dari satu codebase. '
          'Dengan Flutter, developer dapat membuat aplikasi untuk mobile '
          '(Android & iOS), web, dan desktop menggunakan bahasa pemrograman Dart.',
          style: bodyStyle,
          textAlign: TextAlign.justify,
        ),
        const SizedBox(height: 20),

        // Feature highlights card
        Card(
          color: cs.primaryContainer.withValues(alpha: 0.35),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: cs.primary.withValues(alpha: 0.15)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: cs.primary, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Keunggulan Utama Flutter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _featureItem(cs, Icons.bolt_rounded, 'Hot Reload',
                    'Melihat perubahan kode secara instan tanpa kehilangan state.'),
                _featureItem(cs, Icons.widgets_rounded, 'Widget-based',
                    'Semua komponen UI dibangun menggunakan widget yang dapat dikustomisasi.'),
                _featureItem(cs, Icons.devices_rounded, 'Cross-platform',
                    'Satu codebase untuk Android, iOS, Web, dan Desktop.'),
                _featureItem(cs, Icons.speed_rounded, 'Performa Tinggi',
                    'Menggunakan engine rendering Skia untuk performa native.'),
                _featureItem(cs, Icons.groups_rounded, 'Komunitas Besar',
                    'Didukung oleh Google dan komunitas developer global.'),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
        Text(
          'Flutter menggunakan bahasa Dart yang mudah dipelajari, terutama bagi '
          'developer yang sudah familiar dengan bahasa pemrograman berorientasi '
          'objek seperti Java atau C#. Dengan arsitektur widget yang fleksibel, '
          'Flutter memungkinkan pembuatan UI yang indah dan responsif dengan '
          'kode yang minimal.',
          style: bodyStyle,
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }

  Widget _featureItem(
      ColorScheme cs, IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: cs.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Video Section
  Widget _buildVideoSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.play_circle_filled_rounded, color: cs.primary, size: 26),
            const SizedBox(width: 8),
            Text(
              'Video Pengenalan Flutter',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Tonton video resmi dari Google untuk mengenal Flutter lebih dekat.',
          style: TextStyle(fontSize: 14, color: cs.outline, height: 1.5),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: YoutubePlayer(
              controller: _youtubeController,
              showVideoProgressIndicator: true,
              progressIndicatorColor: cs.primary,
              progressColors: ProgressBarColors(
                playedColor: cs.primary,
                handleColor: cs.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Call-to-Action
  Widget _buildCallToAction(ColorScheme cs) {
    return Card(
      elevation: 0,
      color: cs.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            Icon(Icons.rocket_launch_rounded, size: 40, color: cs.primary),
            const SizedBox(height: 14),
            Text(
              'Mulai Belajar Flutter Sekarang!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kunjungi website resmi Flutter untuk dokumentasi, tutorial, dan panduan lengkap.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: cs.onPrimaryContainer.withValues(alpha: 0.75),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _launchFlutterWebsite,
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Kunjungi flutter.dev'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Divider Helper
  Widget _buildDivider(ColorScheme cs) {
    return Row(
      children: [
        Expanded(
            child: Divider(color: cs.outlineVariant.withValues(alpha: 0.5))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Icon(Icons.circle, size: 6, color: cs.outlineVariant),
        ),
        Expanded(
            child: Divider(color: cs.outlineVariant.withValues(alpha: 0.5))),
      ],
    );
  }
}

// ─── Tab 2: Video Tutorials Page ────────────────────────────────────────────

class VideoTutorialsTab extends StatefulWidget {
  const VideoTutorialsTab({super.key});

  @override
  State<VideoTutorialsTab> createState() => _VideoTutorialsTabState();
}

class _VideoTutorialsTabState extends State<VideoTutorialsTab> {
  // Setup multiple youtube controllers
  final List<String> _videoIds = [
    'I9ceqw5Ny-4', // Flutter Crash Course
    'pTJJsmejUOQ', // Widget of the Week playlist/example
    'Z6KZ3cWEQOM', // Flutter Layouts
  ];

  final List<String> _videoTitles = [
    'Flutter Crash Course for Beginners 2023',
    'Flutter Widgets Crash Course',
    'Flutter Layouts Tutorial',
  ];

  late List<YoutubePlayerController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = _videoIds.map((id) {
      return YoutubePlayerController(
        initialVideoId: id,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
        ),
      );
    }).toList();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 720;
    final contentWidth = isWide ? 680.0 : double.infinity;

    return SafeArea(
      child: Center(
        child: SizedBox(
          width: contentWidth,
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 0 : 16,
              vertical: 24,
            ),
            itemCount: _controllers.length,
            separatorBuilder: (context, index) => const SizedBox(height: 24),
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _videoTitles[index],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: YoutubePlayer(
                        controller: _controllers[index],
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: cs.primary,
                        progressColors: ProgressBarColors(
                          playedColor: cs.primary,
                          handleColor: cs.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─── Tab 3: About Page ──────────────────────────────────────────────────────

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: cs.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Disna Radita',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'NIM: 2401010147',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: cs.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Aplikasi ini dibuat untuk memenuhi tugas Mobile Programming.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'Dibuat menggunakan Flutter 💙',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Tab 0: Home Page (Dashboard) ───────────────────────────────────────────

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 720;
    final contentWidth = isWide ? 680.0 : double.infinity;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: Container(
            width: contentWidth,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 0 : 20,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(cs),
                const SizedBox(height: 32),
                _buildHighlightCard(cs, context),
                const SizedBox(height: 24),
                Text(
                  'Jelajahi Aplikasi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                _buildGridMenu(cs),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildHeader(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.flutter_dash_rounded, color: cs.onPrimary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'Flutter Mobile App',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Platform pembelajaran interaktif untuk memahami dasar-dasar Flutter, menonton tutorial pilihan, dan mengeksplorasi pembuatan UI mobile modern.',
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightCard(ColorScheme cs, BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            cs.primary,
            cs.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Versi 1.0',
              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Mulai Perjalanan\nCoding Anda',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pelajari cara membangun aplikasi multi-platform yang cepat dan indah hanya dari satu basis kode.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridMenu(ColorScheme cs) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.95,
      children: [
        _buildMenuCard(
          cs,
          title: 'Artikel',
          subtitle: 'Baca Dasar Flutter',
          icon: Icons.article_rounded,
          color: Colors.blue.shade600,
        ),
        _buildMenuCard(
          cs,
          title: 'Video',
          subtitle: 'Tonton Tutorial',
          icon: Icons.play_circle_fill_rounded,
          color: Colors.red.shade500,
        ),
        _buildMenuCard(
          cs,
          title: 'Dokumentasi',
          subtitle: 'flutter.dev',
          icon: Icons.menu_book_rounded,
          color: Colors.teal.shade500,
        ),
        _buildMenuCard(
          cs,
          title: 'Profil',
          subtitle: 'Tentang Pembuat',
          icon: Icons.person_rounded,
          color: Colors.orange.shade500,
        ),
      ],
    );
  }

  Widget _buildMenuCard(ColorScheme cs, {required String title, required String subtitle, required IconData icon, required Color color}) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}