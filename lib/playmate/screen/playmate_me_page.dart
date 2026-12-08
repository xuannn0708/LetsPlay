import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/playmate/screen/playmate_profile_management_page.dart';
import 'package:letsplay/playmate/screen/playmate_about_page.dart';
import 'package:letsplay/playmate/screen/playmate_display_page.dart';
import 'package:letsplay/playmate/screen/playmate_system_setting_page.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/user/screen/customer_support_page.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/connections_page.dart';

part 'playmate_settings_page.dart';

class SMePage extends StatefulWidget {
  const SMePage({super.key});

  @override
  State<SMePage> createState() => _SMePageState();
}

class _SMePageState extends State<SMePage> {
  final AuthService _auth = AuthService();
  final User? _user = FirebaseAuth.instance.currentUser;

  String? _imageUrl(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map) {
      final url = value['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  Future<void> _goCustomer() async {
    final user = _user;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'activeRole': 'customer',
      }, SetOptions(merge: true));
      if (!mounted) return;
      Navigator.of(context).pushReplacement<void, void>(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 650),
          reverseTransitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const UserPage(),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) =>
                  SharedAxisTransition(
                    animation: animation,
                    secondaryAnimation: secondaryAnimation,
                    transitionType: SharedAxisTransitionType.horizontal,
                    child: child,
                  ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not switch to customer mode: $error')),
      );
    }
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void _openSettings() => Navigator.push(
    context,
    CupertinoPageRoute(builder: (_) => const _PlaymateSettingsPage()),
  );

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return const Center(child: Text('Please sign in again.'));

    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('playmates')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? <String, dynamic>{};
        final name = data['shopName']?.toString().trim().isNotEmpty == true
            ? data['shopName'].toString().trim()
            : (user.displayName?.trim().isNotEmpty == true
                  ? user.displayName!.trim()
                  : 'Playmate');
        final email = data['email']?.toString() ?? user.email ?? '';
        final photoUrl = _imageUrl(data['profileImage']);

        return SizedBox.expand(
          child: ColoredBox(
            color: isDark ? const Color(0xFF15141D) : Colors.white,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
              child: Column(
                children: [
                  OpenContainer<void>(
                    transitionDuration: const Duration(milliseconds: 500),
                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    openShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    openColor: isDark ? const Color(0xFF202131) : Colors.white,
                    closedColor: isDark
                        ? const Color(0xFF202131)
                        : Colors.white,
                    closedBuilder: (context, openContainer) => _profileCard(
                      context,
                      name: name,
                      email: email,
                      photoUrl: photoUrl,
                      theme: theme,
                      onTap: openContainer,
                    ),
                    openBuilder: (context, closeContainer) =>
                        const PlaymateProfileManagementPage(),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      _statCard(
                        context,
                        'Followers',
                        Icons.people_alt_outlined,
                        user.uid,
                      ),
                      _statCard(
                        context,
                        'Following',
                        Icons.person_add_alt_1_outlined,
                        user.uid,
                      ),
                      _statCard(
                        context,
                        'Favourite',
                        Icons.favorite_border_rounded,
                        user.uid,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _switchRoleCard(context),
                  const SizedBox(height: 15),
                  _menuCard(
                    context,
                    supportTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const CustomerSupportPage(),
                      ),
                    ),
                    settingsTap: _openSettings,
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: TextButton(
                        onPressed: _logout,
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
            ),
          ),
        );
      },
    );
  }

  Widget _profileCard(
    BuildContext context, {
    required String name,
    required String email,
    required String? photoUrl,
    required ColorScheme theme,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: surface,
            border: Border.all(
              color: isDark ? const Color(0xFF38384D) : const Color(0xFFE8E7EF),
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: isDark
                ? const []
                : const [
                    BoxShadow(
                      color: Color(0x14000000),
                      offset: Offset(0, 2),
                      blurRadius: 2,
                    ),
                  ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 112,
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? const Color(0xFF39324F)
                            : const Color(0xFFF0EAFF),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: photoUrl == null
                          ? const Icon(
                              Icons.person,
                              size: 48,
                              color: Color(0xFF9A7BFF),
                            )
                          : CachedNetworkImage(
                              imageUrl: photoUrl,
                              width: 92,
                              height: 92,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: 0,
                      child: Material(
                        color: const Color(0xFF7040FF),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onTap,
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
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
                              ? const Color(0xFFF4F2FF)
                              : theme.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFB8B5CE)
                              : theme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF322A4D)
                              : const Color(0xFFF0EBFF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'Playmate',
                          style: TextStyle(
                            color: Color(0xFF6047FF),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.navigate_next_outlined,
                  color: isDark ? const Color(0xFFF4F2FF) : theme.primary,
                  size: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String label,
    IconData icon,
    String userId,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final firestore = FirebaseFirestore.instance;
    final stream = label == 'Followers'
        ? firestore
              .collectionGroup('following')
              .where('userId', isEqualTo: userId)
              .snapshots()
        : firestore
              .collection('users')
              .doc(userId)
              .collection(label == 'Following' ? 'following' : 'favorites')
              .snapshots();
    return Expanded(
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => ConnectionsPage(userId: userId, type: label),
            ),
          ),
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: stream,
            builder: (context, snapshot) => Container(
              height: 118,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF38384D)
                      : const Color(0xFFE8E7EF),
                ),
                boxShadow: isDark
                    ? const []
                    : const [
                        BoxShadow(
                          color: Color(0x10000000),
                          offset: Offset(0, 2),
                          blurRadius: 2,
                        ),
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: const Color(0xFF6047FF), size: 27),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.data?.docs.length ?? 0}',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFF4F2FF) : null,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFB8B5CE)
                          : const Color(0xFF858BA9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _switchRoleCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF29233D), Color(0xFF202B3C)]
              : const [Color(0xFFF4EFFF), Color(0xFFEEF5FF)],
        ),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: isDark ? const Color(0xFF3B3552) : const Color(0xFFEAE5FF),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.sports_esports_rounded,
            color: Color(0xFF7040FF),
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Play as a customer',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFF0EDFF)
                        : const Color(0xFF12345E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Find and book a playmate.',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB8B5CE)
                        : const Color(0xFF12345E),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  child: TextButton.icon(
                    onPressed: _goCustomer,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: const Text('Customer'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      minimumSize: const Size(0, 34),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Image.asset('assets/game_profile.png', width: 100),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required VoidCallback supportTap,
    required VoidCallback settingsTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border.all(
            color: isDark ? const Color(0xFF38384D) : const Color(0xFFE8E7EF),
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: isDark
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x10000000),
                    offset: Offset(0, 2),
                    blurRadius: 2,
                  ),
                ],
        ),
        child: Column(
          children: [
            _menuRow(
              context,
              icon: Icons.headset_mic_outlined,
              title: 'Customer Support',
              onTap: supportTap,
            ),
            _menuRow(
              context,
              icon: Icons.settings,
              title: 'Settings',
              onTap: settingsTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF6047FF), size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFFE7E3F5)
                      : Theme.of(context).colorScheme.primary,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.navigate_next_outlined,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFFE7E3F5)
                  : Theme.of(context).colorScheme.primary,
              size: 25,
            ),
          ],
        ),
      ),
    ),
  );
}
