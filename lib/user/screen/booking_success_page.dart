import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/user_page.dart';

const _successInk = Color(0xFF15192B);
const _successMuted = Color(0xFF858BA0);
const _successPurple = Color(0xFF7040FF);
const _successBlue = Color(0xFF168FF4);

class BookingSuccessPage extends StatelessWidget {
  final String playmate;

  const BookingSuccessPage({super.key, required this.playmate});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF15141D) : Colors.white;
    final ink = isDark ? const Color(0xFFF4F2FF) : _successInk;
    final muted = isDark ? const Color(0xFFB8B6CC) : _successMuted;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 4, 15, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const SizedBox(width: 48),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Booking Success',
                          style: TextStyle(
                            color: ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final iconSize = math.min(148.0, constraints.maxWidth * .38);
                  return Stack(
                    children: [
                      Positioned(
                        left: -35,
                        bottom: -10,
                        child: Icon(
                          Icons.sports_esports_rounded,
                          size: 220,
                          color:
                              (isDark
                                      ? const Color(0xFFB49BFF)
                                      : _successPurple)
                                  .withValues(alpha: isDark ? .09 : .055),
                        ),
                      ),
                      Positioned(
                        right: -26,
                        bottom: -55,
                        child: Icon(
                          Icons.sports_esports_rounded,
                          size: 280,
                          color:
                              (isDark
                                      ? const Color(0xFF718BFF)
                                      : const Color(0xFF937BFF))
                                  .withValues(alpha: isDark ? .10 : .075),
                        ),
                      ),
                      Positioned(
                        right: 35,
                        top: 40,
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 95,
                          color:
                              (isDark
                                      ? const Color(0xFFB49BFF)
                                      : _successPurple)
                                  .withValues(alpha: isDark ? .11 : .07),
                        ),
                      ),
                      Positioned(
                        left: 48,
                        top: 125,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 30,
                          color:
                              (isDark
                                      ? const Color(0xFFB49BFF)
                                      : _successPurple)
                                  .withValues(alpha: isDark ? .3 : .2),
                        ),
                      ),
                      Positioned(
                        right: 78,
                        top: 230,
                        child: Icon(
                          Icons.add_rounded,
                          size: 28,
                          color:
                              (isDark ? const Color(0xFF71AFFF) : _successBlue)
                                  .withValues(alpha: isDark ? .36 : .3),
                        ),
                      ),
                      Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 28),
                                Container(
                                  width: iconSize + 34,
                                  height: iconSize + 34,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isDark
                                        ? const Color(0xFF27243A)
                                        : const Color(0xFFF5F2FF),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _successPurple.withValues(
                                          alpha: .12,
                                        ),
                                        blurRadius: 26,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [_successPurple, _successBlue],
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: iconSize * .55,
                                      weight: 3,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                Text(
                                  'Booking Requested!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 29,
                                    height: 1.1,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Your request was sent to $playmate. You’ll be notified once it is accepted.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 16,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 34),
                                SizedBox(
                                  width: double.infinity,
                                  height: 58,
                                  child: FilledButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushAndRemoveUntil(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const UserPage(initialIndex: 1),
                                          ),
                                          (route) => route.isFirst,
                                        ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _successPurple,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.calendar_month_rounded,
                                    ),
                                    label: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'View Booking',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(Icons.arrow_forward_rounded),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: OutlinedButton.icon(
                                    onPressed: () => Navigator.of(
                                      context,
                                    ).popUntil((route) => route.isFirst),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: isDark
                                          ? const Color(0xFFB99AFF)
                                          : _successPurple,
                                      side: BorderSide(
                                        color: isDark
                                            ? const Color(0xFF7562A9)
                                            : _successPurple,
                                        width: 1.4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    icon: const Icon(Icons.home_rounded),
                                    label: const Text(
                                      'Back to Home',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 35),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            _bottomNavigation(context),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavigation(BuildContext context) => NavigationBarPage(
    currentIndex: 1,
    onDestinationSelected: (index) {
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => UserPage(initialIndex: index)),
        (route) => false,
      );
    },
  );
}
