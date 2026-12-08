// ignore_for_file: use_build_context_synchronously, avoid_unnecessary_containers

import 'package:animations/animations.dart';
import 'package:letsplay/playmate/screen/playmate_application_page.dart';
import 'package:letsplay/playmate/screen/playmate_page.dart';
import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/user/screen/login_page.dart';
import 'package:letsplay/user/screen/customer_support_page.dart';
import 'package:letsplay/user/screen/user_profile2_page.dart';
import 'package:letsplay/user/screen/user_setting_page.dart';
import 'package:letsplay/widgets/fullscreen_view.dart';
import 'package:letsplay/widgets/connections_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class UProfilePage extends StatefulWidget {
  const UProfilePage({super.key});

  @override
  State<UProfilePage> createState() => _UProfilePageState();
}

class _UProfilePageState extends State<UProfilePage> {
  final AuthService _auth = AuthService();

  final User? user = FirebaseAuth.instance.currentUser;

  final _firestore = FirebaseFirestore.instance;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _userDocumentStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>>
  _playmateApplicationStream;

  final items2 = [
    {
      'icon': Icons.headset_mic_outlined,
      'title': 'Customer Support',
      'iconarrow': Icons.arrow_forward_ios,
      'page': const CustomerSupportPage(),
    },
    {
      'icon': Icons.settings,
      'title': 'Settings',
      'iconarrow': Icons.arrow_forward_ios,
      'page': const UserSettingPage(),
    },
  ];

  Widget _socialStatTile(String label, String userId, ColorScheme theme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : theme.onPrimary;
    final stream = label == 'Followers'
        ? _firestore
              .collectionGroup('following')
              .where('userId', isEqualTo: userId)
              .snapshots()
        : _firestore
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
                      : Colors.grey.withValues(alpha: 0.15),
                ),
                boxShadow: isDark
                    ? const []
                    : [
                        BoxShadow(
                          color: Colors.black12.withValues(alpha: 0.05),
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    switch (label) {
                      'Followers' => Icons.people_outline_rounded,
                      'Following' => Icons.person_add_alt_1_outlined,
                      _ => Icons.favorite_border_rounded,
                    },
                    color: const Color(0xFF6047FF),
                    size: 27,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.data?.docs.length ?? 0}',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF4F2FF)
                          : const Color(0xFF15192B),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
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

  // handle playmate register
  Future<void> handleSellNow(String status, Map<String, dynamic> data) async {
    switch (status) {
      case 'none':
        // Go to playmate application page
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => PlaymateApplicationPage(data: data),
          ),
        );
        break;

      case 'pending':
        break;

      case 'rejected':
        // Go to playmate application page again
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => PlaymateApplicationPage(data: data),
          ),
        );
        break;

      case 'revoked':
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => PlaymateApplicationPage(data: data),
          ),
        );
        break;

      case 'approved':
        final userSnapshot = await _firestore
            .collection('users')
            .doc(user!.uid)
            .get();
        final roles = List<String>.from(
          userSnapshot.data()?['roles'] ?? const <String>[],
        );
        if (!roles.contains('playmate')) {
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => PlaymateApplicationPage(data: data),
            ),
          );
          break;
        }

        await _firestore.collection('users').doc(user!.uid).update({
          'activeRole': 'playmate',
        });

        if (!mounted) break;
        Navigator.of(context).pushReplacement<void, void>(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 650),
            reverseTransitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (context, animation, secondaryAnimation) =>
                const PlaymatePage(),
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
        break;
    }
  }

  // get user approved or not

  void goTo(Map<String, Object> item) {
    final page = item['page'];

    Navigator.push(context, CupertinoPageRoute(builder: (_) => page as Widget));
  }

  void goToPage(Widget page) {
    Navigator.push(context, CupertinoPageRoute(builder: (_) => page));
  }

  @override
  void initState() {
    super.initState();

    //init one user document
    _userDocumentStream = _firestore
        .collection("users")
        .doc(user!.uid)
        .snapshots();

    //init all user document
    _playmateApplicationStream = _firestore
        .collection("playmateApplications")
        .where('uid', isEqualTo: user!.uid)
        .limit(1)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profileSurface = isDark ? const Color(0xFF202131) : theme.onPrimary;
    // final screenWidth = MediaQuery.of(context).size.width;
    // final itemWidth = (screenWidth - 16 * 2 - 4 * 8) / 4;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF15141D) : theme.surface,
      body: StreamBuilder(
        stream: _userDocumentStream,

        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userSnapshot.hasError) {
            return Center(child: Text("${userSnapshot.error}"));
          }

          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return const Center(child: Text("User not found"));
          }

          final data = userSnapshot.data?.data() ?? {};

          final profileImage = data['profileImage'];

          final hasProfileImage =
              profileImage != null && profileImage['url'] != null;

          final String? profileImageUrl = profileImage is Map<String, dynamic>
              ? profileImage['url'] as String?
              : null;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 12,
                left: 12,
                right: 12,
                bottom: 100,
              ),
              child: Column(
                children: [
                  // first hear piuter and name------------------------------------------------------------
                  OpenContainer(
                    transitionDuration: const Duration(milliseconds: 500),
                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    openShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    openColor: profileSurface,
                    closedColor: profileSurface,
                    closedBuilder: (context, openContainer) {
                      final theme = Theme.of(context).colorScheme;

                      return Container(
                        decoration: BoxDecoration(
                          color: profileSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF38384D)
                                : Colors.grey.withValues(alpha: 0.15),
                          ),
                          boxShadow: isDark
                              ? const []
                              : [
                                  BoxShadow(
                                    color: Colors.black12.withValues(
                                      alpha: 0.12,
                                    ),
                                    offset: Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 12,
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
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadiusGeometry.circular(50),
                                        child: hasProfileImage
                                            ? Hero(
                                                tag: profileImageUrl!,
                                                flightShuttleBuilder:
                                                    (
                                                      flightContext,
                                                      animation,
                                                      flightDirection,
                                                      fromHeroContext,
                                                      toHeroContext,
                                                    ) {
                                                      return AnimatedBuilder(
                                                        animation: animation,
                                                        builder: (context, child) {
                                                          final radius =
                                                              Tween<double>(
                                                                begin: 80,
                                                                end: 0,
                                                              ).evaluate(
                                                                animation,
                                                              );

                                                          return ClipRRect(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  radius,
                                                                ),
                                                            child: child,
                                                          );
                                                        },
                                                        child: CachedNetworkImage(
                                                          imageUrl:
                                                              profileImageUrl,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      );
                                                    },
                                                child: GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      CupertinoPageRoute(
                                                        builder: (_) =>
                                                            FullScreenView(
                                                              imagePath: [
                                                                profileImageUrl,
                                                              ],
                                                              initialIndex: 0,
                                                            ),
                                                      ),
                                                    );
                                                  },
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          50,
                                                        ),
                                                    child: CachedNetworkImage(
                                                      imageUrl: profileImageUrl,
                                                      width: 92,
                                                      height: 92,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Icon(
                                                Icons.person,
                                                size: 48,
                                                color: const Color(0xFF7040FF),
                                              ),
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
                                          onTap: openContainer,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      //name
                                      Text(
                                        "${data['userName']}",
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isDark
                                              ? const Color(0xFFF4F2FF)
                                              : theme.primary,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      // email
                                      Text(
                                        "${data['email']}",
                                        style: TextStyle(
                                          color: isDark
                                              ? const Color(0xFFB8B5CE)
                                              : theme.onSurfaceVariant,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      const SizedBox(height: 5),

                                      // user
                                      Container(
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF322A4D)
                                              : const Color(0xFFF0EBFF),
                                          borderRadius: BorderRadius.circular(
                                            50,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 15,
                                            vertical: 5,
                                          ),
                                          child: Text(
                                            "${data['activeRole']}".isNotEmpty
                                                ? "${data['activeRole']![0].toUpperCase()}${data['activeRole'].substring(1)}"
                                                : "",
                                            style: TextStyle(
                                              color: const Color(0xFF6047FF),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Icon(
                                  Icons.navigate_next_outlined,
                                  color: isDark
                                      ? const Color(0xFFF4F2FF)
                                      : theme.primary,
                                  size: 30,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    openBuilder: (context, closeContainer) {
                      return const UProfile2Page();
                    },
                  ),

                  const SizedBox(height: 15),

                  // second small widget------------------------------------------------------------
                  Row(
                    children: [
                      _socialStatTile('Followers', user!.uid, theme),
                      _socialStatTile('Following', user!.uid, theme),
                      _socialStatTile('Favourite', user!.uid, theme),
                    ],
                  ),

                  const SizedBox(height: 20),

                  //become a playmate button------------------------------------------------------------
                  StreamBuilder(
                    stream: _playmateApplicationStream,
                    builder: (context, playmateSnapshot) {
                      if (playmateSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const SizedBox(
                          height: 110,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (playmateSnapshot.hasError) {
                        return const SizedBox(
                          height: 110,
                          child: Center(
                            child: Text('Unable to load playmate status'),
                          ),
                        );
                      }

                      if (!playmateSnapshot.hasData ||
                          playmateSnapshot.data!.docs.isEmpty) {
                        return _buildPlaymateCard(
                          context,
                          status: 'none',
                          data: data,
                        );
                      }

                      final application = playmateSnapshot.data!.docs.first
                          .data();

                      final status = application['status'] as String? ?? 'none';

                      return _buildPlaymateCard(
                        context,
                        status: status,
                        data: data,
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // fourth column------------------------------------------------------------
                  Container(
                    decoration: BoxDecoration(
                      color: profileSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF38384D)
                            : Colors.grey.withValues(alpha: 0.15),
                      ),
                      boxShadow: isDark
                          ? const []
                          : [
                              BoxShadow(
                                color: Colors.black12.withValues(alpha: 0.12),
                                offset: Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Column(
                        children: List.generate(items2.length, (index) {
                          final item2 = items2[index];

                          return Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(15),
                              splashColor: Colors.black.withValues(alpha: 0.08),
                              highlightColor: Colors.black.withValues(
                                alpha: 0.06,
                              ),
                              onTap: () {
                                goTo(item2);
                              },
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 5,
                                    ),

                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(
                                          item2['icon'] as IconData,
                                          color: const Color(0xFF6047FF),
                                          size: 23,
                                        ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Text(
                                            item2['title'] as String,
                                            style: TextStyle(
                                              color: theme.primary,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          item2['iconarrow'] as IconData,
                                          color: theme.primary,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),

                                  // if (index != items2.length - 1)
                                  //   Divider(
                                  //     height: 1,
                                  //     thickness: 1,
                                  //     color: Colors.grey.withValues(alpha: 0.15),
                                  //   ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // logout button
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                          ),
                        ),
                        child: CupertinoButton(
                          padding: EdgeInsets.zero,
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                          child: const Text(
                            "Logout",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () async {
                            await _auth.logout();

                            if (!context.mounted) return;

                            Navigator.pushReplacement(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // create widget
  Widget _buildPlaymateCard(
    BuildContext context, {
    required String status,
    required Map<String, dynamic> data,
  }) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String title;
    String description;
    String buttonText;
    IconData icon;

    switch (status) {
      case 'pending':
        title = 'Application Under Review';
        description =
            'Your playmate application is being\n'
            'reviewed by our admin.';
        buttonText = 'Pending...';
        icon = Icons.hourglass_top_rounded;
        break;

      case 'rejected':
        title = 'Application Rejected';
        description =
            'Please review the reason\n'
            'and submit again.';
        buttonText = 'Resubmit';
        icon = Icons.cancel_outlined;
        break;

      case 'revoked':
        title = 'Playmate Access Removed';
        description = 'Submit a new application to become a Playmate again.';
        buttonText = 'Apply Again';
        icon = Icons.workspace_premium_outlined;
        break;

      case 'approved':
        title = "You're a Playmate!";
        description = 'Your playmate account is ready.';
        buttonText = 'Playmate';
        icon = Icons.sports_esports_rounded;
        break;

      default:
        title = 'Become a Playmate';
        description =
            'Offer your gaming services on LetsPlay and connect with more customers!';
        buttonText = 'Apply Playmate';
        icon = Icons.sports_esports_rounded;
    }

    final actionButton = DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: TextButton(
        onPressed: () => handleSellNow(status, data),
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(buttonText, style: const TextStyle(color: Colors.white)),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF242036), Color(0xFF202A3A)]
              : const [Color(0xFFF4EFFF), Color(0xFFEEF5FF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF39364F) : const Color(0xFFEAE5FF),
        ),
      ),
      child: SizedBox(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 46, color: const Color(0xFF6047FF)),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),

                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      color: theme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 5),

                  actionButton,
                ],
              ),
            ),

            const SizedBox(width: 5),

            Image.asset('assets/game_profile.png', width: 110),
          ],
        ),
      ),
    );
  }
}
