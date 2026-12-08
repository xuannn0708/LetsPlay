// ignore_for_file: use_build_context_synchronously

import 'package:letsplay/admin/screen/admin_page.dart';
import 'package:letsplay/components/toast.dart';
import 'package:letsplay/playmate/screen/playmate_page.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/services/notification_service.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/introduction_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Noconnection extends StatefulWidget {
  final Future<bool> Function() ontry; // â† function, not Future

  const Noconnection({super.key, required this.ontry});

  @override
  State<Noconnection> createState() => _NoconnectionState();
}

class _NoconnectionState extends State<Noconnection> {
  final NotificationService _notificationService = NotificationService();

  final AuthService _auth = AuthService();

  bool isPressed = false;
  bool isLoading = false;

  Future<void> _onTry() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      // function is stored and only runs when widget.ontry();
      final hasConnection = await widget.ontry();

      if (hasConnection) {
        final prefs = await SharedPreferences.getInstance();

        final hasSeenIntro = prefs.getBool('hasSeenIntro') ?? false;

        if (!hasSeenIntro) {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            CupertinoPageRoute(builder: (_) => const IntroductionPage()),
          );

          return;
        }

        // check firebase login
        final currentUser = FirebaseAuth.instance.currentUser;

        if (currentUser == null) {
          _goTo(const LoginPage());
        } else {
          await currentUser.reload();

          await _getUserRole(currentUser.uid);
        }
      } else {
        Toast.showError(
          "Please turn on your wifi or mobile data",
          context,
          const Icon(Icons.error_outline),
        );
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Retry error: $e");
      if (mounted) {
        Toast.showError(
          "Please turn on your wifi or mobile data",
          context,
          const Icon(Icons.error_outline),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _getUserRole(String uid) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (!snapshot.exists) {
        await _auth.logout();
        return;
      }
      final data = snapshot.data() as Map<String, dynamic>;
      final role = data['roles'];

      if (role is List) {
        final List<String> roles = role.map((item) => item.toString()).toList();

        if (roles.length == 1 && roles.first == "admin") {
          _goToHomeAndOpenNotification(const AdminPage());
          return;
        }

        if (roles.contains("customer") && roles.contains("playmate")) {
          await _checkActiveRole(data);
          return;
        }

        if (roles.contains("customer") && roles.first == "customer") {
          _goToHomeAndOpenNotification(const UserPage());
          return;
        }
      }
      await _auth.logout();
      _goTo(const LoginPage());
    } catch (e) {
      Toast.showError("Role checking error: $e", context, Icon(Icons.error));
    }
  }

  Future<void> _checkActiveRole(Map<String, dynamic> data) async {
    final activeRole = data['activeRole'];

    try {
      if (activeRole == "customer") {
        _goToHomeAndOpenNotification(const UserPage());
        return;
      }

      if (activeRole == 'playmate') {
        _goToHomeAndOpenNotification(const PlaymatePage());
        return;
      }

      await _auth.logout();
      _goTo(const LoginPage());
    } catch (e) {
      Toast.showError(
        "Active role checking error: $e",
        context,
        Icon(Icons.error),
      );
    }
  }

  void _goTo(Widget page) {
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => page),
    );
  }

  void _goToHomeAndOpenNotification(Widget homePage) {
    if (!mounted) return;

    _notificationService.discardPendingNotification();

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => homePage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? Theme.of(context).colorScheme.surface
        : const Color(0xFFF8F5FF);
    final surface = isDark
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : Colors.white;
    final purple = isDark
        ? const Color(0xFFB8A4FF)
        : const Color(0xFF7040FF);
    final titleColor = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF241B3A);
    final mutedColor = isDark
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : const Color(0xFF777188);

    return Scaffold(
      backgroundColor: background,
      body: RefreshIndicator(
        color: purple,
        backgroundColor: surface,
        onRefresh: _onTry,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height - 48,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 26),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: purple.withValues(alpha: isDark ? 0.2 : 0.1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withValues(alpha: isDark ? 0.08 : 0.07),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            color: purple.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.wifi_off_rounded,
                            size: 48,
                            color: purple,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No Internet Connection',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Check your Wi-Fi or mobile data, then try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 26),
                        GestureDetector(
                          onTapDown: (_) => setState(() => isPressed = true),
                          onTapUp: (_) => setState(() => isPressed = false),
                          onTapCancel: () => setState(() => isPressed = false),
                          child: AnimatedScale(
                            scale: isPressed ? 0.97 : 1,
                            duration: const Duration(milliseconds: 160),
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: purple.withValues(
                                    alpha: 0.65,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: isLoading ? null : _onTry,
                                icon: isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.refresh_rounded),
                                label: Text(
                                  isLoading ? 'Checking...' : 'Try again',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
