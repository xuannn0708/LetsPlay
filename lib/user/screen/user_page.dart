import 'package:animations/animations.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/user_mybooking_page.dart';
import 'package:letsplay/user/screen/user_home_page.dart';
import 'package:letsplay/user/screen/user_message_page.dart';
import 'package:letsplay/user/screen/user_post_page.dart';
import 'package:letsplay/user/screen/user_profile2_page.dart';
import 'package:letsplay/user/screen/user_profile_page.dart';
import 'package:letsplay/widgets/notification_his_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UserPage extends StatefulWidget {
  final int initialIndex;

  const UserPage({super.key, this.initialIndex = 0});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  final PageController pageController = PageController();
  final GlobalKey<UserMyBookingPageState> _bookingsPageKey =
      GlobalKey<UserMyBookingPageState>();

  final _firestore = FirebaseFirestore.instance;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _userDocumentStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _notificationStream;

  late int currentIndex = widget.initialIndex;
  bool _isWritingReview = false;
  double _horizontalDragDistance = 0;

  late final List<Widget> pages;

  void _handleTabSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final swipedLeft = _horizontalDragDistance < -60 || velocity < -600;
    final swipedRight = _horizontalDragDistance > 60 || velocity > 600;
    _horizontalDragDistance = 0;

    final nextIndex = swipedLeft && currentIndex < pages.length - 1
        ? currentIndex + 1
        : swipedRight && currentIndex > 0
        ? currentIndex - 1
        : currentIndex;
    if (nextIndex == currentIndex) return;

    if (_isWritingReview) {
      _bookingsPageKey.currentState?.closeReviewPage();
    }
    setState(() => currentIndex = nextIndex);
  }

  @override
  void initState() {
    super.initState();

    pages = [
      const UhomePage(),
      UserMyBookingPage(
        key: _bookingsPageKey,
        onReviewScreenChanged: (isReviewing) {
          if (mounted) setState(() => _isWritingReview = isReviewing);
        },
      ),
      const UPostPage(),
      const UMessagePage(),
      const UProfilePage(),
    ];

    //init one user document
    _userDocumentStream = _firestore
        .collection("users")
        .doc(user!.uid)
        .snapshots();

    _notificationStream = _firestore
        .collection("notification")
        .doc(user!.uid)
        .collection("items")
        .where('isRead', isEqualTo: false)
        .snapshots();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      extendBody: true,
      resizeToAvoidBottomInset: _isWritingReview,
      appBar: _isWritingReview
          ? null
          : AppBar(
              backgroundColor: colors.surface,
              foregroundColor: colors.onSurface,
              automaticallyImplyLeading: false,
              scrolledUnderElevation: 0,
              surfaceTintColor: colors.surface,
              toolbarHeight: 75,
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
              actions: [
                StreamBuilder(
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

                    final docs = snapshot.data?.docs ?? [];

                    final notificationDocs = docs.where((doc) {
                      final data = doc.data();
                      return data['type'] != 'chat';
                    }).toList();

                    final length = notificationDocs.length;

                    //List<QueryDocumentSnapshot<Map<String, dynamic>>>
                    final nitificaitiondata = notificationDocs;

                    //final quertdata = snapshot.data;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => NotificationHisPage(
                                  notificationData: nitificaitiondata,
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.notifications_outlined,
                            size: 23,
                            color: colors.onSurface,
                          ),
                        ),

                        if (length > 0)
                          Positioned(
                            right: 5,
                            top: 5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Text(
                                length > 99 ? '99+' : length.toString(),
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
                    );
                  },
                ),

                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: _userDocumentStream,
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.primary,
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      );
                    }

                    if (userSnapshot.hasError) {
                      return const SizedBox.shrink();
                    }

                    if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                      return const SizedBox.shrink();
                    }

                    final data = userSnapshot.data!.data() ?? {};

                    final profileImage = data['profileImage'];

                    final hasProfileImage =
                        profileImage != null && profileImage['url'] != null;

                    final String? profileImageUrl =
                        profileImage is Map<String, dynamic>
                        ? profileImage['url'] as String?
                        : null;

                    return Container(
                      margin: EdgeInsets.only(right: 8),
                      child: OpenContainer(
                        transitionDuration: const Duration(milliseconds: 500),

                        // Shape of the profile button
                        closedShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                        closedElevation: 0,
                        openElevation: 0,

                        // Shape after opening
                        openShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),

                        // Don't let OpenContainer add its own background
                        closedColor: Colors.transparent,
                        openColor: Colors.transparent,

                        // Small profile button
                        closedBuilder: (context, openContainer) {
                          return Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF0EAFF),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: hasProfileImage
                                ? CachedNetworkImage(
                                    imageUrl: profileImageUrl!,
                                    width: 45,
                                    height: 45,
                                    memCacheWidth: 300,
                                    memCacheHeight: 300,
                                    fit: BoxFit.cover,

                                    placeholder: (context, url) {
                                      return Center(
                                        child: SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF7040FF),
                                          ),
                                        ),
                                      );
                                    },

                                    errorWidget: (context, url, error) {
                                      return Icon(
                                        Icons.person_rounded,
                                        size: 25,
                                        color: Color(0xFF7040FF),
                                      );
                                    },
                                  )
                                : Icon(
                                    Icons.person_rounded,
                                    size: 25,
                                    color: Color(0xFF7040FF),
                                  ),
                          );
                        },

                        // Page that opens
                        openBuilder: (context, closeContainer) {
                          return const UProfile2Page();
                        },
                      ),
                    );
                  },
                ),
              ],
              systemOverlayStyle:
                  Theme.of(context).brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.surface, colors.surface],
                  ),
                  border: Border(
                    bottom: BorderSide(color: colors.outlineVariant, width: 1),
                  ),
                ),
              ),
            ),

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
            child: pages[currentIndex],
          ),
        ),
      ),

      bottomNavigationBar: NavigationBarPage(
        currentIndex: currentIndex,
        onDestinationSelected: (value) {
          if (value != currentIndex && _isWritingReview) {
            _bookingsPageKey.currentState?.closeReviewPage();
          }
          setState(() {
            currentIndex = value;
          });
        },
      ),
    );
  }
}
