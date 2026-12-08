import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/user/screen/user_profile2_page.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/playmate/screen/playmate_system_setting_page.dart';
import 'package:letsplay/playmate/screen/playmate_display_page.dart';
import 'package:letsplay/playmate/screen/playmate_about_page.dart';

class AdminProfileScreen extends StatelessWidget with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminProfileScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => profilePage();

  Widget profilePage() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return AdminSharedWidgets.emptyPanel('Admin account not found');
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        final isDark = isDarkMode;
        final data = snapshot.data?.data() ?? const <String, dynamic>{};
        final name =
            [data['userName'], data['name'], data['fullName'], user.displayName]
                .map((value) => value?.toString().trim() ?? '')
                .firstWhere((value) => value.isNotEmpty, orElse: () => 'Admin');
        final email = data['email']?.toString().trim().isNotEmpty == true
            ? data['email'].toString().trim()
            : user.email ?? '';
        final image = data['profileImage'];
        final imageUrl = image is Map
            ? image['url']?.toString()
            : image?.toString();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 28),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute<void>(
                    builder: (_) => const UProfile2Page(),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF202131) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF343549)
                          : const Color(0xFFEAE8F2),
                    ),
                    boxShadow: isDark
                        ? const []
                        : const [
                            BoxShadow(
                              color: Color(0x100F1A35),
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: isDark
                                ? const Color(0xFF302642)
                                : const Color(0xFFF0EAFF),
                            backgroundImage:
                                imageUrl != null && imageUrl.startsWith('http')
                                ? CachedNetworkImageProvider(imageUrl)
                                : (user.photoURL == null
                                      ? null
                                      : CachedNetworkImageProvider(
                                          user.photoURL!,
                                        )),
                            child:
                                (imageUrl == null ||
                                        !imageUrl.startsWith('http')) &&
                                    user.photoURL == null
                                ? Icon(
                                    Icons.person_rounded,
                                    color: isDark
                                        ? const Color(0xFFB29AFF)
                                        : const Color(0xFF7040FF),
                                    size: 42,
                                  )
                                : null,
                          ),
                          Positioned(
                            right: -2,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: const Color(0xFF7040FF),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFF6F4FF)
                                    : const Color(0xFF173B68),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFB5B3C8)
                                      : const Color(0xFF737B8F),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF302642)
                                    : const Color(0xFFF0EAFF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Admin',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFB29AFF)
                                      : const Color(0xFF7040FF),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF202131) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF343549)
                        : const Color(0xFFEAE8F2),
                  ),
                  boxShadow: isDark
                      ? const []
                      : const [
                          BoxShadow(
                            color: Color(0x100F1A35),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(8, 8, 8, 2),
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFF6F4FF)
                              : const Color(0xFF25283A),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    adminProfileAction(
                      icon: Icons.settings_rounded,
                      label: 'System Settings',
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute<void>(
                          builder: (_) => const PlaymateSystemSettingPage(),
                        ),
                      ),
                    ),
                    adminProfileAction(
                      icon: Icons.dark_mode_outlined,
                      label: 'Display',
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute<void>(
                          builder: (_) => const PlaymateDisplayPage(),
                        ),
                      ),
                    ),
                    adminProfileAction(
                      icon: Icons.info_outline_rounded,
                      label: 'About',
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute<void>(
                          builder: (_) => const PlaymateAboutPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextButton(
                    onPressed: () async {
                      await auth.logout();
                      if (!context.mounted) return;
                      Navigator.pushReplacement(
                        context,
                        CupertinoPageRoute(builder: (_) => LoginPage()),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget adminProfileAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDarkMode
                  ? const Color(0xFFB29AFF)
                  : const Color(0xFF6047FF),
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: adminInk, fontSize: 14),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDarkMode
                  ? const Color(0xFFB5B3C8)
                  : const Color(0xFF173B68),
              size: 21,
            ),
          ],
        ),
      ),
    ),
  );
}
