import 'dart:async';
import 'package:animations/animations.dart';
import 'package:letsplay/components/playmate_navigation_bar.dart';
import 'package:letsplay/playmate/screen/playmate_home_page.dart';
import 'package:letsplay/playmate/screen/playmate_me_page.dart';
import 'package:letsplay/playmate/screen/playmate_message_page.dart';
import 'package:letsplay/playmate/screen/playmate_order_page.dart';
import 'package:letsplay/playmate/screen/playmate_profile_management_page.dart';
import 'package:letsplay/widgets/notification_his_page.dart';
import 'package:letsplay/user/screen/user_post_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlaymatePage extends StatefulWidget {
  const PlaymatePage({super.key});

  @override
  State<PlaymatePage> createState() => _PlaymatePageState();
}

class _PlaymatePageState extends State<PlaymatePage> {
  final PageController pageController = PageController();

  final User? user = FirebaseAuth.instance.currentUser;

  final _firestore = FirebaseFirestore.instance;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>>
  _playmateDocumentStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _notificationStream;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _userAccessSubscription;
  bool _redirectingAfterRoleRemoval = false;
  double _horizontalDragDistance = 0;

  int currentIndex = 0;
  int _bookingInitialTab = 1;

  void _handleTabSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final swipedLeft = _horizontalDragDistance < -60 || velocity < -600;
    final swipedRight = _horizontalDragDistance > 60 || velocity > 600;
    _horizontalDragDistance = 0;

    if (swipedLeft && currentIndex < 4) {
      setState(() {
        currentIndex++;
        if (currentIndex == 1) _bookingInitialTab = 1;
      });
    } else if (swipedRight && currentIndex > 0) {
      setState(() => currentIndex--);
    }
  }

  List<Widget> get pages => [
    const SizedBox.shrink(),
    SOrderPage(initialTab: _bookingInitialTab),
    const SizedBox.shrink(),
    const SMessagePage(),
    const SMePage(),
  ];

  @override
  void initState() {
    super.initState();

    //init one user document
    _playmateDocumentStream = _firestore
        .collection("playmates")
        .doc(user!.uid)
        .snapshots();

    _notificationStream = _firestore
        .collection("notification")
        .doc(user!.uid)
        .collection("items")
        .where('isRead', isEqualTo: false)
        .snapshots();

    _userAccessSubscription = _firestore
        .collection('users')
        .doc(user!.uid)
        .snapshots()
        .listen((snapshot) {
          final roles = List<String>.from(
            snapshot.data()?['roles'] ?? const <String>[],
          );
          if (roles.contains('playmate') || _redirectingAfterRoleRemoval) {
            return;
          }
          _redirectingAfterRoleRemoval = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil<void>(
              CupertinoPageRoute<void>(
                builder: (_) => const UserPage(initialIndex: 4),
              ),
              (route) => false,
            );
          });
        });
  }

  @override
  void dispose() {
    pageController.dispose();
    _userAccessSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context);
    final theme = appTheme.colorScheme;
    final isDark = appTheme.brightness == Brightness.dark;
    final pageSurface = appTheme.scaffoldBackgroundColor;
    final avatarSurface = isDark
        ? theme.surfaceContainerHigh
        : const Color(0xFFF0EAFF);
    final avatarAccent = isDark ? theme.tertiary : const Color(0xFF7040FF);

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: pageSurface,
      appBar: AppBar(
        backgroundColor: pageSurface,
        foregroundColor: theme.onSurface,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 9,
        toolbarHeight: 64,
        title: Padding(
          padding: const EdgeInsets.only(left: 1),
          child: SizedBox(
            width: 130,
            height: 40,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/logo_horizontal.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _notificationStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Icon(Icons.error, color: Colors.red);
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              }

              final notifications = (snapshot.data?.docs ?? [])
                  .where((doc) => doc.data()['type'] != 'chat')
                  .toList();

              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute<void>(
                            builder: (_) => NotificationHisPage(
                              notificationData: notifications,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_outlined, size: 23),
                    ),
                    if (notifications.isNotEmpty)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            notifications.length > 99
                                ? '99+'
                                : notifications.length.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _playmateDocumentStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: CircleAvatar(
                    radius: 21,
                    backgroundColor: avatarSurface,
                    child: const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF7040FF),
                      ),
                    ),
                  ),
                );
              }
              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  !snapshot.data!.exists) {
                return const SizedBox(width: 8);
              }

              final data = snapshot.data!.data() ?? {};
              final profileImage = data['profileImage'];
              final imageUrl = profileImage is Map
                  ? profileImage['url']?.toString()
                  : profileImage is String
                  ? profileImage
                  : null;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: OpenContainer<void>(
                  transitionDuration: const Duration(milliseconds: 500),
                  closedShape: const CircleBorder(),
                  openShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  closedElevation: 0,
                  openElevation: 0,
                  closedColor: Colors.transparent,
                  openColor: Colors.transparent,
                  closedBuilder: (context, openContainer) => GestureDetector(
                    onTap: openContainer,
                    child: CircleAvatar(
                      radius: 21,
                      backgroundColor: avatarSurface,
                      child: ClipOval(
                        child: imageUrl == null || imageUrl.isEmpty
                            ? Icon(
                                Icons.person_rounded,
                                color: avatarAccent,
                              )
                            : CachedNetworkImage(
                                imageUrl: imageUrl,
                                width: 42,
                                height: 42,
                                memCacheWidth: 126,
                                memCacheHeight: 126,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => Icon(
                                  Icons.person_rounded,
                                  color: avatarAccent,
                                ),
                              ),
                      ),
                    ),
                  ),
                  openBuilder: (context, closeContainer) =>
                      PlaymateProfileManagementPage(
                        onNavigate: (index) =>
                            setState(() => currentIndex = index),
                      ),
                ),
              );
            },
          ),
        ],
        systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      // change navigation bar page
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) => _horizontalDragDistance = 0,
        onHorizontalDragUpdate: (details) {
          _horizontalDragDistance += details.delta.dx;
        },
        onHorizontalDragEnd: _handleTabSwipe,
        child: PageTransitionSwitcher(
          duration: const Duration(milliseconds: 420),
          transitionBuilder: (child, primaryAnimation, secondaryAnimation) =>
              SharedAxisTransition(
                animation: primaryAnimation,
                secondaryAnimation: secondaryAnimation,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              ),
          child: KeyedSubtree(
            key: ValueKey(currentIndex),
            child: currentIndex == 0
                ? ShomePage(
                    onNavigate: (index) => setState(() => currentIndex = index),
                    onOpenBookings: (tab) => setState(() {
                      _bookingInitialTab = tab;
                      currentIndex = 1;
                    }),
                  )
                : currentIndex == 2
                ? const UPostPage()
                : pages[currentIndex],
          ),
        ),
      ),

      bottomNavigationBar: PlaymateNavigationBarPage(
        currentIndex: currentIndex,
        onDestinationSelected: (value) {
          setState(() {
            currentIndex = value;
          });
        },
      ),
    );
  }
}
