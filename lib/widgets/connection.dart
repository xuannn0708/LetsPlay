// ignore_for_file: unnecessary_underscores, use_build_context_synchronously

import 'package:letsplay/admin/screen/admin_page.dart';
import 'package:letsplay/playmate/screen/playmate_page.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/services/notification_service.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/introduction_page.dart';
import 'package:letsplay/widgets/noconnection.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:letsplay/components/toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConnectionCheckScreen extends StatefulWidget {
  const ConnectionCheckScreen({super.key});

  @override
  State<ConnectionCheckScreen> createState() => _ConnectionCheckScreenState();
}

class _ConnectionCheckScreenState extends State<ConnectionCheckScreen> {
  final AuthService _auth = AuthService();

  final _firestore = FirebaseFirestore.instance;

  final NotificationService _notificationService = NotificationService();

  bool checking = true;
  String? startupError;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  // return true if internet is connected.
  Future<bool> _hasInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((result) => result != ConnectivityResult.none);
  }

  Future<void> _checkConnection() async {
    try {
      if (mounted) {
        setState(() {
          checking = true;
          startupError = null;
        });
      }
      // Small delay so the splash/checking screen doesn't disappear too fast
      //  await Future.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      final hasConnection = await _hasInternet();

      setState(() {
        checking = false;
      });

      if (hasConnection) {
        final prefs = await SharedPreferences.getInstance();

        // the user has not seen the intro yet so is false.
        final hasSeenIntro = prefs.getBool('hasSeenIntro') ?? false;

        // !false = true, New user
        if (!hasSeenIntro) {
          if (!mounted) return;

          _goTo(IntroductionPage());

          return;
        }

        // check firebase login
        final currentUser = FirebaseAuth.instance.currentUser;

        if (currentUser == null) {
          _goTo(const LoginPage());
          return;
        } else {
          await currentUser.reload();

          await _getUserRole(currentUser.uid);
        }
      } else {
        // No connection, pass a function(reference) that only check connectivity
        _goTo(Noconnection(ontry: _hasInternet));
        Toast.showError(
          "Please turn on your wifi or mobile data",
          context,
          Icon(Icons.error_outline),
        );
        return;
      }
    } catch (e) {
      debugPrint("Connection error: $e");

      if (!mounted) return;
      setState(() {
        checking = false;
        startupError =
            'Could not finish startup. Check your connection and try again.';
      });
    }
  }

  //check user role is admin or user
  Future<void> _getUserRole(String uid) async {
    try {
      final snapshot = await _firestore.collection("users").doc(uid).get();

      if (!snapshot.exists) {
        await _auth.logout();
        _goTo(const LoginPage());
        return;
      }
      final data = snapshot.data() as Map<String, dynamic>;

      if (data['isBanned'] == true) {
        await _auth.logout();
        if (!mounted) return;
        _goTo(const LoginPage());
        return;
      }

      final role = data['roles'];

      if (role is List) {
        final List<String> roles = role.map((item) => item.toString()).toList();

        if (roles.length == 1 && roles.first == "admin") {
          await _goToHomeAndOpenNotification(const AdminPage());
          return;
        }

        if (roles.contains("customer") && roles.contains("playmate")) {
          await _checkActiveRole(data);
          return;
        } else {
          if (roles.contains("customer") && roles.first == "customer") {
            await _goToHomeAndOpenNotification(const UserPage());
            return;
          }
        }
      }
      await _auth.logout();
      _goTo(const LoginPage());
    } catch (e) {
      Toast.showError("Role checking error: $e", context, Icon(Icons.error));
      if (!mounted) return;
      setState(() {
        checking = false;
        startupError =
            'Could not load your account. Check your connection and try again.';
      });
    }
  }

  Future<void> _checkActiveRole(Map<String, dynamic> data) async {
    final activeRole = data['activeRole'];

    if (activeRole == 'customer') {
      await _goToHomeAndOpenNotification(const UserPage());
      return;
    }

    if (activeRole == 'playmate') {
      await _goToHomeAndOpenNotification(const PlaymatePage());
      return;
    }

    await _auth.logout();
    _goTo(const LoginPage());
  }

  void _goTo(Widget page) {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => page),
    );
  }

  Future<void> _goToHomeAndOpenNotification(Widget homePage) async {
    if (!mounted) return;

    await _requestNotificationPermissionIfNeeded();
    if (!mounted) return;

    // A cold app start should land on Home. Do not restore a chat route from
    // an old notification launch intent after the device or app is restarted.
    _notificationService.discardPendingNotification();

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => homePage),
    );
  }

  Future<void> _requestNotificationPermissionIfNeeded() async {
    try {
      if (!await _notificationService.shouldRequestAndroidPermission()) {
        return;
      }
      await _notificationService.requestAndroidPermission();
    } catch (error, stackTrace) {
      debugPrint('Could not show notification permission prompt: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: checking
            ? CircularProgressIndicator(
                color: Theme.of(context).colorScheme.inversePrimary,
              )
            : startupError != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 48),
                    const SizedBox(height: 16),
                    Text(startupError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _checkConnection,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
