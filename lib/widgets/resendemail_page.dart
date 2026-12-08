// ignore_for_file: avoid_print, use_build_context_synchronously

import 'dart:async';

import 'package:letsplay/components/toast.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/user/screen/register_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ResendEmailPage extends StatefulWidget {
  const ResendEmailPage({super.key});

  @override
  State<ResendEmailPage> createState() => _ResendEmailPageState();
}

class _ResendEmailPageState extends State<ResendEmailPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  final AuthService _auth = AuthService();

  bool canResend = false;

  int countdown = 2;

  Timer? verifyTimer;

  Timer? countdownTimer;

  // Cancel the newly created account and return to registration.
  Future<void> deleteUserVerified() async {
    countdownTimer?.cancel();
    verifyTimer?.cancel();
    try {
      if (FirebaseAuth.instance.currentUser != null) {
        await _auth.deleteUserAccount();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not cancel registration: $error')),
      );
      verifyTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => checkEmailVerified(),
      );
      return;
    }
    if (!mounted) return;
    _goTo(const RegisterPage());
  }

  // confirm go back
  Future<void> _confirmGoBack() async {
    await showCupertinoDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog.adaptive(
          title: const Text("Go Back?"),
          content: const Text(
            "Are you sure want to leave this page?\nNeed to register again!",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
                deleteUserVerified();
              },
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  // resend email
  Future<void> resendEmail() async {
    if (!canResend) return;

    final cancel = Toast.showLoadingToast(context);

    setState(() {
      Toast.showLoadingToast(context);
    });

    try {
      if (user != null) {
        await user!.sendEmailVerification();

        setState(() {
          canResend = false;
        });

        startCountDown();

        Toast.showSuccess(
          "Verification email sent!",
          context,
          Icon(Icons.done),
        );
      } else {
        await Future.delayed(const Duration(seconds: 5));
        Toast.showError(
          "Email sent fail please register again!",
          context,
          Icon(Icons.error),
        );
      }
    } catch (e) {
      print("can not resend $e");
    } finally {
      if (mounted) {
        setState(() {
          cancel();
        });
      }
    }
  }

  //auto check email verified
  Future<void> checkEmailVerified() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        return;
      }

      await currentUser.reload();

      // get refresed user again
      final refreshed = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      if (refreshed!.emailVerified == true) {
        verifyTimer!.cancel();
        countdownTimer!.cancel();

        _goTo(const UserPage());
      }
    } catch (e) {
      print("Check email verification error: $e");
    }
  }

  // count donw
  void startCountDown() {
    countdown = 60;
    canResend = false;

    countdownTimer?.cancel();

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        if (countdown > 0) {
          countdown--;
        } else {
          canResend = true;
          timer.cancel();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();

    startCountDown();

    verifyTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => checkEmailVerified(),
    );
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    verifyTimer?.cancel();
    super.dispose();
  }

  void _goTo(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => page),
      (((route) => false)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF15141D) : Colors.white;
    final foreground = isDark
        ? const Color(0xFFF4F2FF)
        : const Color(0xFF07396A);
    final muted = isDark ? const Color(0xFFB8B6CC) : const Color(0xFF07396A);
    final accent = isDark ? const Color(0xFF8B5CF6) : const Color(0xFF9B78F5);
    final infoBackground = isDark
        ? const Color(0xFFD8ECFF)
        : const Color(0xFFD3EBFF);

    final userEmail = user?.email ?? '';

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.viewPaddingOf(context).top + 10,
              ),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 174,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Image.asset(
                        'assets/logo_horizontal.png',
                        width: 154,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: Container(
                      width: 174,
                      height: 176,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Image.asset(
                        'assets/email_image1.png',
                        width: 174,
                        height: 176,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    "Verify Your Email",
                    style: TextStyle(
                      color: accent,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),

                  Text(
                    "We've sent a verification link to",
                    style: TextStyle(
                      color: muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    userEmail,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),
                  Text(
                    "Please check your inbox click the link\nto verify your email address",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: infoBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF3389E8),
                            ),

                            const SizedBox(width: 18),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Didn't receive the email?",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF173A73),
                                    ),
                                  ),
                                  const SizedBox(height: 2),

                                  Text(
                                    'Check your spam or junk folder. It may\n'
                                    'take a few minutes to arrive.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: const Color(0xFF7662E8),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  //count down
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              canResend ? "00:00" : "$countdown",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 35,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // resend button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: InkWell(
                      onTap: canResend ? resendEmail : null,
                      borderRadius: BorderRadius.circular(25),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: accent),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 15,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              canResend
                                  ? Icon(Icons.refresh_outlined, color: accent)
                                  : SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: accent,
                                      ),
                                    ),
                              const SizedBox(width: 10),
                              Text(
                                canResend ? "Resend Email" : "Please wait...",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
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
          ),
          Positioned(
            top: 40,
            left: 8,
            child: IconButton(
              onPressed: _confirmGoBack,
              icon: Icon(Icons.arrow_back_ios_new, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
