// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:letsplay/components/toast.dart';
import 'package:letsplay/user/screen/loginbackground.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  String? emailError;

  String isType = '';

  bool ispressed = false;

  Future<void>sendResetLink()async{
    
    if(emailController.text.trim().isEmpty){
      Toast.showNotification("Email can not empty!",context,);
    }else{

        final cancel = Toast.showLoadingToast(context);

      try{
        await FirebaseAuth.instance.sendPasswordResetEmail(email: emailController.text);
        
        Toast.showSuccess("Please check your email!",context,Icon(Icons.done));

        cancel();

        setState(() {
          emailController.clear();
          isType = '';
        });

      }on FirebaseAuthException catch(e){
        print("Firebase Error Code: ${e.code}");
        print("Firebase Error Message: ${e.message}");
        

        switch (e.code) {
          case 'user-not-found':
            // throw Exception("User not found.");
             Toast.showError(e.code, context, Icon(Icons.error));


          case 'invalid-email':
            // throw Exception("Invalid email address.");
              Toast.showError(e.code, context, Icon(Icons.error));

          default:
             throw Exception(e.message ?? "Login failed.");           
        }
      }finally{
        if(mounted){
          setState(() {
            cancel();
          });
        }
      }
    }


  }
  
  void backToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }
  
  void goTo(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      CupertinoPageRoute(builder: (_) => page),
      ((route) => false),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF15141D)
          : const Color(0xFFFAFAFE),
      body: Stack(
        children: [
          Positioned.fill(child: LoginBackground(isDark: isDark)),
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
              child: Column(
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/logo_horizontal.png',
                        width: 200,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.asset(
                        'assets/resetpassword_images.png',
                      width: 250,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF4F2FF)
                          : const Color(0xFF15192B),
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "No Worries! Enter your email address\nand we'll send you a link to reset\nyour password.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFB8B6CC)
                          : const Color(0xFF747B96),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: emailController,
                    onChanged: (value) {
                      if (value.trim().isEmpty) {
                        setState(() {
                          emailError = "Please enter your email";
                        });
                      } else {
                        setState(() {
                          emailError = null;
                          isType = value.trim();
                        });
                      }
                    },
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF4F2FF)
                          : const Color(0xFF15192B),
                    ),
                    decoration: InputDecoration(
                      errorText: emailError,
                      hintText: "Email address",
                      hintStyle: TextStyle(
                        color: isDark
                            ? const Color(0xFF9B99AE)
                            : const Color(0xFF747B96),
                      ),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Color(0xFF7040FF),
                      ),
                      suffixIcon: isType.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                emailController.clear();
                                setState(() {
                                  isType = '';
                                });
                              },
                              icon: const Icon(Icons.clear),
                            ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF202131)
                          : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? const Color(0xFF39384E)
                              : const Color(0xFFE2E5F0),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFF7040FF),
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFEE4565)),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFEE4565),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTapDown: (_) => setState(() => ispressed = true),
                    onTapUp: (_) => setState(() => ispressed = false),
                    onTapCancel: () => setState(() => ispressed = false),
                    child: AnimatedScale(
                      scale: ispressed ? 0.9 : 1,
                      duration: Duration(milliseconds: 300),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFB69AFF),
                                  Color(0xFF9270FF),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextButton(
                              onPressed: sendResetLink,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Send Reset Link',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextButton(
                    onPressed: backToLogin,
                    child: const Text(
                      "Back to Login",
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF7040FF),
                        fontWeight: FontWeight.w600,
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
    );
  }
}
