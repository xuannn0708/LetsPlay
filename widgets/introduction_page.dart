// ignore_for_file: avoid_unnecessary_containers, use_build_context_synchronously

import 'package:letsplay/user/screen/login_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IntroductionPage extends StatefulWidget {
  const IntroductionPage({super.key});

  @override
  State<IntroductionPage> createState() => _IntroductionPageState();
}

class _IntroductionPageState extends State<IntroductionPage> {
  bool ispressed = false;

  int currentPage = 0;

  final PageController _pageController = PageController();

  final List<Map<String, String>> pages = [
    {
      'logo': 'assets/intro_one.png',
      'image': 'assets/intro_one.png',
      'title': 'Welcome to LetsPlay',
      'description':
          'Join gaming sessions with trusted and experienced playmates.',
    },
    {
      'image': 'assets/intro_two.png',
      'title': 'Find Your Favourite Games',
      'description': 'Explore games and find suitable playmates.',
    },
    {
      'image': 'assets/intro_three.png',
      'title': 'Play Anytime, Anywhere',
      'description': 'Book a session and connect easily.',
    },
  ];

  Future<void> skip() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('hasSeenIntro', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      getStarted();
    }
  }

  void getStarted() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('hasSeenIntro', true);

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: theme.surface,
      body: SafeArea(
        child: Column(
          children: [
            //=================
            // Top Bar
            //=================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: skip,
                    child: Text(
                      "Skip",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: const Color(0xFF7040FF),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            //=================
            //Page View
            //=================
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) {
                  setState(() {
                    currentPage = value;
                  });
                },
                itemCount: pages.length,
                itemBuilder: ((context, index) {
                  final page = pages[index];

                  return _buildIntroScreen(page);
                }),
              ),
            ),

            const SizedBox(height: 22),

            //=================
            // page indicator
            //=================
            _buildIndicator(),

            const SizedBox(height: 50),

            //==================
            // button
            //==================
            GestureDetector(
              onTapDown: (_) => setState(() => ispressed = true),
              onTapUp: (_) => setState(() => ispressed = false),
              onTapCancel: () => setState(() => ispressed = false),

              child: AnimatedScale(
                scale: ispressed ? 0.8 : 1,
                duration: const Duration(milliseconds: 100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: TextButton(
                          onPressed: nextPage,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            currentPage == 2 ? 'Get Started' : 'Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroScreen(Map<String, String> page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Text
          Text(
            page['title']!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 30,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              page['description']!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF526987),
                fontSize: 16,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 15),

          // Image
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Image.asset(
                page['image']!,
                width: 350,
                // width: double.infinity,
                // fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pages.length, (index) {
        final bool selected = index == currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: selected ? 25 : 8,
          height: 8,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                  )
                : null,
            color: selected ? null : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }
}
