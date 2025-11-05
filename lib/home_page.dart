import 'package:flutter/material.dart';
import 'feedback_form_page.dart';
import 'feedback_list_page.dart';
import 'about_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isDarkMode = false;

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  void _navigateWithAnimation(BuildContext context, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDarkMode ? ThemeData.dark() : ThemeData.light();

    return Theme(
      data: theme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Campus Feedback',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            Row(
              children: [
                const Icon(Icons.light_mode_outlined),
                Switch(
                  value: _isDarkMode,
                  onChanged: _toggleDarkMode,
                  activeColor: Colors.amber,
                ),
                const Icon(Icons.dark_mode_outlined),
                const SizedBox(width: 12),
              ],
            ),
          ],
        ),
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isDarkMode
                  ? [Colors.grey.shade900, Colors.black]
                  : [Colors.blue.shade100, Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Hero(
                      tag: 'logo',
                      child: Image.asset(
                        'assets/flutter_logo.png',
                        width: 120,
                        color: _isDarkMode ? Colors.blue[200] : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Selamat Datang di Aplikasi\nFeedback Mahasiswa UIN STS Jambi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color:
                        _isDarkMode ? Colors.white70 : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Tombol Isi Feedback
                    _buildMenuButton(
                      context,
                      icon: Icons.feedback_outlined,
                      text: 'Isi Feedback',
                      color: Colors.blueAccent,
                      onTap: () =>
                          _navigateWithAnimation(context, const FeedbackFormPage()),
                    ),
                    const SizedBox(height: 16),

                    // Tombol Daftar Feedback
                    _buildMenuButton(
                      context,
                      icon: Icons.list_alt_outlined,
                      text: 'Daftar Feedback',
                      color: Colors.teal,
                      onTap: () =>
                          _navigateWithAnimation(context, const FeedbackListPage()),
                    ),
                    const SizedBox(height: 16),

                    // Tombol Tentang Aplikasi
                    _buildMenuButton(
                      context,
                      icon: Icons.info_outline,
                      text: 'Tentang Aplikasi',
                      color: Colors.orangeAccent,
                      onTap: () =>
                          _navigateWithAnimation(context, const AboutPage()),
                    ),
                    const SizedBox(height: 40),

                    Text(
                      '© 2025 UIN STS Jambi',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isDarkMode
                            ? Colors.white54
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Widget tombol dengan desain modern
  Widget _buildMenuButton(BuildContext context,
      {required IconData icon,
        required String text,
        required Color color,
        required VoidCallback onTap}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.9), color.withOpacity(0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
