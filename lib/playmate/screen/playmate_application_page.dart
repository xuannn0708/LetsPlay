// ignore_for_file: use_build_context_synchronously

import 'dart:ui';

import 'package:letsplay/components/toast.dart';
import 'package:letsplay/playmate/model/user_apply_playmate_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlaymateApplicationPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const PlaymateApplicationPage({super.key, required this.data});

  @override
  State<PlaymateApplicationPage> createState() =>
      _PlaymateApplicationPageState();
}

class _PlaymateApplicationPageState extends State<PlaymateApplicationPage> {
  static const _themePurple = Color(0xFF7040FF);
  static const _themeBlue = Color(0xFF218BF3);

  TextEditingController shopNController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  final _firestore = FirebaseFirestore.instance;

  bool _initialized = false;

  String _originalEmail = '';

  Future<void> submit() async {
    final currentName = shopNController.text.trim();
    final currentEmail = emailController.text.trim();
    final currentPhone = phoneController.text.trim();
    final currentd = descriptionController.text.trim();
    final currentDiscord = addressController.text.trim();

    if (currentName.isEmpty ||
        currentEmail.isEmpty ||
        currentPhone.isEmpty ||
        currentd.isEmpty ||
        currentDiscord.isEmpty) {
      Toast.showError(
        "Please enter all information",
        context,
        Icon(Icons.error),
      );
      return;
    }

    final cancel = Toast.showLoadingToast(context);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      //create UserApplyPlaymateModel object
      final UserApplyPlaymate userApplyPlaymate = UserApplyPlaymate(
        uid: widget.data['uid'],
        userName: widget.data['userName'],
        email: currentEmail,
        phone: currentPhone,
        shopName: currentName,
        shopDescription: currentd,
        discord: currentDiscord,
        status: 'pending',
        submittedAt: DateTime.now(),
      );

      await _firestore
          .collection("playmateApplications")
          .doc(widget.data['uid'])
          .set(userApplyPlaymate.toMap());

      // create customer notification history
      await _firestore
          .collection("notification")
          .doc(widget.data['uid'])
          .collection("items")
          .add({
            'title': 'Playmate Application Submitted',
            'message':
                'Your playmate application has been submitted successfully and is now under review.',
            'type': 'playmate_application',
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });

      // create admin notification history
      final adminSnapshot = await _firestore
          .collection("users")
          .where("roles", arrayContains: 'admin')
          .get();
      for (final adminDoc in adminSnapshot.docs) {
        await _firestore
            .collection("notification")
            .doc(adminDoc.id)
            .collection("items")
            .add({
              'title': 'New Playmate Application',
              'message':
                  '${widget.data['userName']} has submitted a playmate application for $currentName.',
              'type': 'playmate_application',
              'isRead': false,
              'createdAt': FieldValue.serverTimestamp(),
              'applicationUid': widget.data['uid'],
            });
      }

      if (!mounted) return;

      Toast.showSuccess("Submit Successfully", context, Icon(Icons.done));

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      Toast.showError("submit failed: $e", context, Icon(Icons.error));
    } finally {
      cancel();
    }
  }

  @override
  void initState() {
    super.initState();
    if (!_initialized) {
      _originalEmail = widget.data['email'];

      emailController.text = _originalEmail;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    super.dispose();
    shopNController.dispose();
    emailController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    addressController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context);
    final theme = appTheme.colorScheme;

    return Theme(
      data: appTheme.copyWith(
        colorScheme: theme.copyWith(primary: _themePurple),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: _themePurple,
          selectionColor: Color(0x557040FF),
          selectionHandleColor: _themePurple,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: _themePurple,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 75,
          centerTitle: true,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back_ios_new),
          ),
          title: SizedBox(
            height: 45,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/logo_horizontal.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          flexibleSpace: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF1F1F1), width: 1),
                  ),
                ),
              ),
            ),
          ),
        ),

        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // first text--------------------------------------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Playmate Application",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _themePurple,
                            ),
                          ),
                          Text(
                            "Fill in your information to become a playmate",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _themePurple,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // second container--------------------------------------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.onPrimary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withValues(alpha: 0.12),
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 10,
                          ),
                          child: Column(
                            children: [
                              // name textfield----
                              TextField(
                                controller: shopNController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.person_outlined),
                                  label: RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Full Name',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText:
                                      'Enter your playmate name or shop name',
                                ),
                              ),
                              const SizedBox(height: 10),

                              // email textfield-----
                              TextField(
                                readOnly: true,
                                controller: emailController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  label: RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Email Address',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // phone textfield----
                              TextField(
                                controller: phoneController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.phone_android_outlined,
                                  ),
                                  label: RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Phone Number',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText: 'Enter your phone number',
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Discord textfield----
                              TextField(
                                maxLines: 1,
                                textInputAction: TextInputAction.done,
                                controller: addressController,
                                decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  label: RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Discord',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText: 'Enter your Discord username or ID',
                                ),
                              ),

                              const SizedBox(height: 10),

                              // description textfield----
                              TextField(
                                maxLines: 4,
                                textInputAction: TextInputAction.newline,
                                controller: descriptionController,
                                decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  label: RichText(
                                    text: const TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Description',
                                          style: TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16,
                                          ),
                                        ),
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  hintText:
                                      'Describe your gaming services and experience',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // submit button
                    SizedBox(
                      height: 55,
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_themePurple, _themeBlue],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          onPressed: submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text("Submit"),
                        ),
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
}
