// ignore_for_file: use_build_context_synchronously

import 'package:letsplay/components/toast.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/services/input_validation.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/user/screen/loginbackground.dart';
import 'package:letsplay/widgets/resendemail_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  bool ispressed = false;
  bool ispressed2 = false;

  TextEditingController fullnameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmError;

  bool isShowPassword = true;

  final AuthService _authService = AuthService();

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // register account
  Future<void> register() async {
    final name = fullnameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmController.text.trim();

    if (name.isEmpty) {
      Toast.showNotification("Please enter your name", context);
      return;
    }

    final emailValidation = InputValidation.emailError(email);
    final passwordValidation = InputValidation.passwordError(password);
    final confirmationValidation = InputValidation.confirmationError(
      password,
      confirmPassword,
    );
    if (emailValidation != null ||
        passwordValidation != null ||
        confirmationValidation != null) {
      setState(() {
        emailError = emailValidation;
        passwordError = passwordValidation;
        confirmError = confirmationValidation;
      });
      return;
    }

    final cancel = Toast.showLoadingToast(context);

    try {
      final result = await _authService.register(
        email: email,
        password: password,
        userName: name,
      );

      cancel();

      if (result != null) {
        goTo(ResendEmailPage());

        Toast.showSuccess(
          'Registration successful. Please verify your email.',
          context,
          Icon(Icons.check_circle_outlined),
        );

        clearFields();
      }
    } catch (e) {
      cancel();
      Toast.showError(
        e.toString().replaceFirst('Exception: ', ''),
        context,
        Icon(Icons.warning_amber_outlined),
      );
    }
  }

  void clearFields() {
    fullnameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmController.clear();
  }

  void goTo(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => page),
      (((route) => false)),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    emailController.dispose();
    passwordController.dispose();
    fullnameController.dispose();
    confirmController.dispose();
  }

  InputDecoration _registerFieldDecoration({
    required BuildContext context,
    required String label,
    required IconData icon,
    required String? errorText,
    Widget? suffixIcon,
  }) {
    final isDark = _isDark(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF454257) : const Color(0xFFE0E3F5),
        width: 1.2,
      ),
    );
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: isDark ? const Color(0xFFB8B6CC) : const Color(0xFF858DA7),
        fontSize: 15,
      ),
      errorText: errorText,
      prefixIcon: Icon(
        icon,
        color: isDark ? const Color(0xFFB8B6CC) : const Color(0xFF78829F),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? const Color(0xFF242332) : const Color(0xFFFAF9FF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF9D7AFF) : const Color(0xFF7040FF),
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE45B70), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE45B70), width: 1.5),
      ),
    );
  }

  void _openLogin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, animation, _) => const LoginPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          );
          return FadeTransition(
            opacity: curvedAnimation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.98,
                end: 1,
              ).animate(curvedAnimation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _loginPrompt() {
    final isDark = _isDark(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: TextStyle(
            color: isDark ? const Color(0xFFB8B6CC) : const Color(0xFF7D86A0),
            fontSize: 15,
          ),
        ),
        TextButton(
          onPressed: _openLogin,
          style: TextButton.styleFrom(
            foregroundColor: isDark
                ? const Color(0xFFB99AFF)
                : const Color(0xFF7827F4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
          child: const Text(
            'Login',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    final ink = isDark ? const Color(0xFFF4F2FF) : const Color(0xFF171923);
    final muted = isDark ? const Color(0xFFB8B6CC) : const Color(0xFF7D86A0);
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111019) : Colors.white,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(child: LoginBackground(isDark: isDark)),
          Positioned.fill(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SafeArea(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      26,
                      4,
                      26,
                      MediaQuery.viewInsetsOf(context).bottom + 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 44,
                          child: Row(
                            children: [
                              const SizedBox(width: 48),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    'Register',
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),
                        ),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(44),
                            child: Image.asset(
                              'assets/intro_icon.png',
                              width: 145,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Create Your Account!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Join LetsPlay and start your\njourney today!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: muted,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // TextField
                        TextField(
                          controller: fullnameController,
                          style: TextStyle(color: ink),
                          onChanged: (value) {
                            if (value.trim().isEmpty) {
                              setState(() {
                                nameError = "Please enter your full name";
                              });
                            } else {
                              setState(() {
                                nameError = null;
                              });
                            }
                          },
                          keyboardType: TextInputType.name,
                          decoration: _registerFieldDecoration(
                            context: context,
                            label: 'Full Name',
                            icon: Icons.person_outline,
                            errorText: nameError,
                          ),
                        ),

                        const SizedBox(height: 11),

                        // TextField
                        TextField(
                          controller: emailController,
                          style: TextStyle(color: ink),
                          onChanged: (value) {
                            if (value.trim().isEmpty) {
                              setState(() {
                                emailError = "Please enter your email";
                              });
                            } else {
                              setState(() {
                                emailError = null;
                              });
                            }
                          },
                          keyboardType: TextInputType.emailAddress,
                          decoration: _registerFieldDecoration(
                            context: context,
                            label: 'Email Address',
                            icon: Icons.email_outlined,
                            errorText: emailError,
                          ),
                        ),

                        const SizedBox(height: 11),

                        // TextField
                        TextField(
                          controller: passwordController,
                          onChanged: (value) {
                            if (value.trim().isEmpty) {
                              setState(() {
                                passwordError = "Please enter your password";
                              });
                            } else {
                              setState(() {
                                passwordError = null;
                              });
                            }
                          },
                          obscureText: isShowPassword,
                          style: TextStyle(color: ink),
                          decoration: _registerFieldDecoration(
                            context: context,
                            label: 'Password',
                            icon: Icons.lock_outline_rounded,
                            errorText: passwordError,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  isShowPassword = !isShowPassword;
                                });
                              },
                              icon: Icon(
                                isShowPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: muted,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 11),

                        // TextField
                        TextField(
                          obscureText: isShowPassword,
                          controller: confirmController,
                          style: TextStyle(color: ink),
                          onChanged: (value) {
                            if (value.trim().isEmpty) {
                              setState(() {
                                confirmError =
                                    "Please enter your confirm password";
                              });
                            } else {
                              setState(() {
                                confirmError = null;
                              });
                            }
                          },
                          textInputAction: TextInputAction.go,
                          onSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              register();
                            } else {
                              setState(() {
                                confirmError =
                                    "Please enter your confirm password";
                              });
                            }
                          },
                          decoration: _registerFieldDecoration(
                            context: context,
                            label: 'Confirm Password',
                            icon: Icons.lock_outline_rounded,
                            errorText: confirmError,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  isShowPassword = !isShowPassword;
                                });
                              },
                              icon: Icon(
                                isShowPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: muted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        //Button
                        GestureDetector(
                          onTapDown: (_) => setState(() => ispressed = true),
                          onTapUp: (_) => setState(() => ispressed = false),
                          onTapCancel: () => setState(() => ispressed = false),
                          child: AnimatedScale(
                            scale: ispressed ? 0.9 : 1,
                            duration: Duration(milliseconds: 300),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFB99AFF),
                                      Color(0xFF956CFF),
                                      Color(0xFF7B63F5),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark
                                          ? const Color(0x559A72FF)
                                          : const Color(0x337E42EA),
                                      blurRadius: 16,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: TextButton(
                                    onPressed: register,
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Register',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Icon(Icons.arrow_forward_rounded),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _loginPrompt(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
