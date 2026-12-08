// ignore_for_file: use_build_context_synchronously

import 'package:letsplay/admin/screen/admin_page.dart';
import 'package:letsplay/components/toast.dart';
import 'package:letsplay/playmate/screen/playmate_page.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/services/input_validation.dart';
import 'package:letsplay/user/model/user_model.dart';
import 'package:letsplay/user/screen/forgotpassword.dart';
import 'package:letsplay/user/screen/loginbackground.dart';
import 'package:letsplay/user/screen/register_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/introduction_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService _auth = AuthService();
  late final AnimationController _introController;
  late final Animation<double> _topBarEntrance;
  late final Animation<double> _logoEntrance;
  late final Animation<double> _logoScale;
  late final Animation<double> _welcomeEntrance;
  late final Animation<double> _emailEntrance;
  late final Animation<double> _passwordEntrance;
  late final Animation<double> _forgotEntrance;
  late final Animation<double> _loginEntrance;
  late final Animation<double> _socialEntrance;
  late final Animation<double> _registerEntrance;

  String? emailError;
  String? passworError;
  bool isShowPassword = true;

  Animation<double> _entranceInterval(
    double begin,
    double end, {
    Curve curve = Curves.easeOutCubic,
  }) => CurvedAnimation(
    parent: _introController,
    curve: Interval(begin, end, curve: curve),
  );

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _topBarEntrance = _entranceInterval(0, .38);
    _logoEntrance = _entranceInterval(0, .46);
    _logoScale = Tween<double>(begin: .72, end: 1).animate(
      _entranceInterval(0, .62, curve: Curves.elasticOut),
    );
    _welcomeEntrance = _entranceInterval(.16, .56);
    _emailEntrance = _entranceInterval(.28, .68);
    _passwordEntrance = _entranceInterval(.37, .76);
    _forgotEntrance = _entranceInterval(.44, .82);
    _loginEntrance = _entranceInterval(.5, .88);
    _socialEntrance = _entranceInterval(.58, .96);
    _registerEntrance = _entranceInterval(.68, 1);
    _introController.forward();
  }

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _ink(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF4F2FF) : const Color(0xFF171923);

  Color _muted(BuildContext context) =>
      _isDark(context) ? const Color(0xFFB8B6CC) : const Color(0xFF7D86A0);

  Future<void> loginAccount() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    final emailValidation = InputValidation.emailError(email);
    final passwordValidation = InputValidation.passwordError(password);
    if (emailValidation != null || passwordValidation != null) {
      Toast.showNotification(
        emailValidation ?? passwordValidation!,
        context,
      );
      return;
    }

    final cancel = Toast.showLoadingToast(context);

    try {
      final result = await _auth.Login(
        context: context,
        email: email,
        password: password,
      );

      cancel();
      if (!mounted) return;

      if (result != null) {
        if (result.roles.length == 1 && result.roles.first == "admin") {
          _goTo(AdminPage());
          return;
        } else if (result.roles.contains("customer") &&
            result.roles.contains("playmate")) {
          await _checkActiveRole(result);
        } else if (result.roles.contains("customer")) {
          _goTo(const UserPage());
          return;
        }
      }

      clearfield();
    } catch (e) {
      cancel();
      debugPrint('$e.');
      Toast.showWarning(
        e.toString().replaceFirst('Exception: ', ''),
        context,
        const Icon(Icons.warning_amber_outlined),
      );
    }
  }

  Future<void> _checkActiveRole(UserModel result) async {
    final activeRole = result.activeRole;

    if (activeRole == "customer") {
      _goTo(const UserPage());
      return;
    }

    if (activeRole == "playmate") {
      _goTo(const PlaymatePage());
      return;
    }

    Toast.showToast("Check Active Role error", context);
  }

  Future<void> googleLogin() async {
    try {
      final result = await _auth.googlelogin(context: context);

      if (result != null) {
        if (result.roles.contains("playmate") &&
            result.roles.contains("customer")) {
          await _checkActiveRole(result);
          return;
        }

        if (result.roles.contains("customer")) {
          _goTo(const UserPage());
          return;
        }
      }
    } catch (e) {
      Toast.showWarning(
        e.toString().replaceFirst('Exception: ', ''),
        context,
        const Icon(Icons.warning_amber_outlined),
      );
    }
  }

  void _goTo(Widget page) {
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final entrance = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: entrance,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(.035, 0),
                end: Offset.zero,
              ).animate(entrance),
              child: ScaleTransition(
                scale: Tween<double>(begin: .95, end: 1).animate(entrance),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  void clearfield() {
    emailController.clear();
    passwordController.clear();
  }

  Future<void> _goBack() async {
    final didPop = await Navigator.of(context).maybePop();
    if (!didPop && mounted) {
      Navigator.pushReplacement(
        context,
        CupertinoPageRoute(builder: (_) => const IntroductionPage()),
      );
    }
  }

  void _openForgotPassword() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => ForgotPasswordPage()),
    );
  }

  void _openRegister() {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const RegisterPage()),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget _entrance(Animation<double> animation, Widget child) =>
      FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .14),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: _isDark(context)
            ? const Color(0xFF9D9AAF)
            : const Color(0xFF858DA7),
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      errorText: errorText,
      prefixIcon: Icon(
        icon,
        color: _isDark(context)
            ? const Color(0xFFB8B6CC)
            : const Color(0xFF78829F),
        size: 25,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _isDark(context)
          ? const Color(0xFF242332)
          : Colors.white.withValues(alpha: 0.72),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: _isDark(context)
              ? const Color(0xFF454257)
              : const Color(0xFFE0E3F5),
          width: 1.4,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: _isDark(context)
              ? const Color(0xFF454257)
              : const Color(0xFFE0E3F5),
          width: 1.4,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF8E45FF), width: 1.7),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFFE45B70), width: 1.3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFFE45B70), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF15141D)
          : const Color(0xFFFEFDFF),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(child: LoginBackground(isDark: isDark)),
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(26, 4, 26, 22),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight > 26
                            ? constraints.maxHeight - 26
                            : 0,
                      ),
                      child: Column(
                        children: [
                          _entrance(_topBarEntrance, _buildTopBar()),
                          const SizedBox(height: 2),
                          ScaleTransition(
                            scale: _logoScale,
                            child: FadeTransition(
                              opacity: _logoEntrance,
                              child: Image.asset(
                                'assets/intro_icon.png',
                                width: 150,
                                height: 150,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          _entrance(_welcomeEntrance, _buildWelcome()),
                          const SizedBox(height: 16),
                          _entrance(_emailEntrance, _buildEmailField()),
                          const SizedBox(height: 11),
                          _entrance(_passwordEntrance, _buildPasswordField()),
                          _entrance(
                            _forgotEntrance,
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _openForgotPassword,
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF7827F4),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 4,
                                  ),
                                ),
                                child: const Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          _entrance(_loginEntrance, _buildLoginButton()),
                          const SizedBox(height: 13),
                          _entrance(_socialEntrance, _buildDivider()),
                          const SizedBox(height: 9),
                          _entrance(_socialEntrance, _buildGoogleButton()),
                          const SizedBox(height: 8),
                          _entrance(_registerEntrance, _buildRegisterPrompt()),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final ink = _ink(context);
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back, size: 27),
            color: ink,
            tooltip: 'Back',
          ),
          Expanded(
            child: Center(
              child: Text(
                'Login',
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
    );
  }

  Widget _buildWelcome() {
    final ink = _ink(context);
    final muted = _muted(context);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 9,
          children: [
            Text(
              'Welcome',
              style: TextStyle(
                color: ink,
                fontSize: 34,
                height: 1.12,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF982CFF), Color(0xFF347DF4)],
              ).createShader(bounds),
              child: const Text(
                'Back',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'Log in to continue to LetsPlay',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: muted,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    final ink = _ink(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            'Email',
            style: TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          onChanged: (value) {
            setState(() {
              emailError = value.trim().isEmpty
                  ? 'Please enter your email'
                  : null;
            });
          },
          decoration: _fieldDecoration(
            context: context,
            hint: 'Email Address',
            icon: Icons.mail_outline_rounded,
            errorText: emailError,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    final ink = _ink(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            'Password',
            style: TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextField(
          controller: passwordController,
          obscureText: isShowPassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => loginAccount(),
          onChanged: (value) {
            setState(() {
              passworError = value.trim().isEmpty
                  ? 'Please enter your password'
                  : null;
            });
          },
          decoration: _fieldDecoration(
            context: context,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            errorText: passworError,
            suffixIcon: IconButton(
              tooltip: isShowPassword ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => isShowPassword = !isShowPassword),
              icon: Icon(
                isShowPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _isDark(context)
                    ? const Color(0xFFB8B6CC)
                    : const Color(0xFF78829F),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    final isDark = _isDark(context);
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          colors: [Color(0xFFB99AFF), Color(0xFF956CFF), Color(0xFF7B63F5)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF9A72FF,
            ).withValues(alpha: isDark ? 0.34 : 0.24),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loginAccount,
          borderRadius: BorderRadius.circular(27),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Login',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 18),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 27),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final muted = _muted(context);
    final line = _isDark(context)
        ? const Color(0xFF454257)
        : const Color(0xFFCBD0E2);
    return Row(
      children: [
        Expanded(child: Divider(color: line, thickness: 1.2)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'or continue with',
            style: TextStyle(
              color: muted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: line, thickness: 1.2)),
      ],
    );
  }

  Widget _buildGoogleButton() {
    final isDark = _isDark(context);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: googleLogin,
        icon: Image.asset(
          'assets/google_image.png',
          width: 31,
          height: 31,
          fit: BoxFit.contain,
        ),
        label: Text(
          'Continue with Google',
          style: TextStyle(
            color: _ink(context),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark
              ? const Color(0xFF242332)
              : Colors.white.withValues(alpha: 0.78),
          side: BorderSide(
            color: isDark ? const Color(0xFF454257) : const Color(0xFFB8C0D8),
            width: 1.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterPrompt() {
    final muted = _muted(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: TextStyle(
            color: muted,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        TextButton(
          onPressed: _openRegister,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF7827F4),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          ),
          child: const Text(
            'Register',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
