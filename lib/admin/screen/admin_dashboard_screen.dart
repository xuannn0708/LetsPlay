import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/user/screen/user_message_page.dart';

class AdminDashboardScreen extends StatelessWidget
    with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminDashboardScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => dashboard();

  Widget dashboard() => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 5, 16, 20),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            bookingChart(),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    metricCard(
                      width: cardWidth,
                      title: 'User Management',
                      collection: 'users',
                      icon: Icons.groups_rounded,
                      color: const Color(0xFFEF4444),
                      background: const Color(0xFFFFEEEE),
                      tab: 1,
                    ),
                    metricCard(
                      width: cardWidth,
                      title: 'Become Playmate',
                      collection: 'playmateApplications',
                      icon: Icons.workspace_premium_rounded,
                      color: const Color(0xFFF28C28),
                      background: const Color(0xFFFFF2E5),
                      tab: 2,
                      pendingOnly: true,
                    ),
                    withdrawMetricCard(cardWidth),
                    metricCard(
                      width: cardWidth,
                      title: 'Booking Complaints',
                      collection: 'bookingComplaints',
                      icon: Icons.flag_rounded,
                      color: const Color(0xFF16A36A),
                      background: const Color(0xFFEAF8F0),
                      tab: 4,
                      reports: true,
                    ),
                    supportActionCard(width: cardWidth, liveChat: true),
                    supportActionCard(width: cardWidth, liveChat: false),
                  ],
                );
              },
            ),
          ]),
        ),
      ),
    ],
  );

  Widget adminAvatar() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return adminAvatarFallback();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        final profileImage = snapshot.data?.data()?['profileImage'];
        final url = profileImage is Map
            ? profileImage['url']?.toString()
            : profileImage?.toString();
        final imageUrl = url != null && url.startsWith('http')
            ? url
            : user.photoURL;
        if (imageUrl == null || imageUrl.isEmpty) {
          return adminAvatarFallback();
        }
        return ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => adminAvatarFallback(),
          ),
        );
      },
    );
  }

  Widget adminAvatarFallback() => CircleAvatar(
    radius: 20,
    backgroundColor: isDarkMode
        ? const Color(0xFF302642)
        : const Color(0xFFF0EAFF),
    child: Icon(
      Icons.person_rounded,
      color: isDarkMode ? const Color(0xFFB29AFF) : const Color(0xFF7040FF),
      size: 24,
    ),
  );

  String get chartPeriodLabel {
    final now = DateTime.now();
    if (chartMonth == now.month && chartYear == now.year) {
      return 'This Month';
    }
    return '${monthShortName(chartMonth)} $chartYear';
  }

  String monthShortName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];

  Future<void> chooseChartPeriod() async {
    var selectedMonth = chartMonth;
    var selectedYear = chartYear;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDarkMode
              ? const Color(0xFF202131)
              : const Color(0xFFFAF9FF),
          surfaceTintColor: Colors.transparent,
          elevation: 18,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isDarkMode
                  ? const Color(0xFF3A3B50)
                  : const Color(0xFFE8E3FF),
            ),
          ),
          title: Text(
            'Choose month and year',
            style: TextStyle(
              color: adminInk,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedMonth,
                dropdownColor: isDarkMode
                    ? const Color(0xFF292A3B)
                    : const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(14),
                style: TextStyle(color: adminInk, fontWeight: FontWeight.w600),
                decoration: chartPeriodInputDecoration('Month'),
                items: [
                  for (var month = 1; month <= 12; month++)
                    DropdownMenuItem(
                      value: month,
                      child: Text(monthShortName(month)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedMonth = value);
                  }
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: selectedYear,
                dropdownColor: isDarkMode
                    ? const Color(0xFF292A3B)
                    : const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(14),
                style: TextStyle(color: adminInk, fontWeight: FontWeight.w600),
                decoration: chartPeriodInputDecoration('Year'),
                items: [
                  for (
                    var year = 2020;
                    year <= DateTime.now().year + 10;
                    year++
                  )
                    DropdownMenuItem(value: year, child: Text('$year')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedYear = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: TextButton.styleFrom(
                foregroundColor: adminMuted,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6545FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      updateState(() {
        chartMonth = selectedMonth;
        chartYear = selectedYear;
      });
    }
  }

  InputDecoration chartPeriodInputDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: adminMuted),
    filled: true,
    fillColor: isDarkMode ? const Color(0xFF191A28) : Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: isDarkMode ? const Color(0xFF3A3B50) : const Color(0xFFE4E5F0),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF8A62FF), width: 1.5),
    ),
  );

  Widget bookingChart() => Column(
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Bookings month',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          InkWell(
            onTap: chooseChartPeriod,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDarkMode
                      ? const Color(0xFF3A3B50)
                      : const Color(0xFFE7E9F0),
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Text(
                    chartPeriodLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 7),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
        decoration: AdminSharedWidgets.panelDecoration(isDarkMode: isDarkMode),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore.collection('bookings').snapshots(),
          builder: (context, snapshot) {
            final counts = <String, int>{};
            for (final document in snapshot.data?.docs ?? []) {
              final createdAt = document.data()['createdAt'];
              if (createdAt is Timestamp &&
                  createdAt.toDate().year == chartYear &&
                  createdAt.toDate().month == chartMonth) {
                final game = document.data()['game']?.toString().trim();
                if (game != null && game.isNotEmpty) {
                  counts[game] = (counts[game] ?? 0) + 1;
                }
              }
            }
            final entries = counts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));
            final visible = entries.take(5).toList();
            if (visible.isEmpty) {
              return SizedBox(
                height: 190,
                child: Center(
                  child: Text(
                    'No bookings for $chartPeriodLabel',
                    style: TextStyle(color: adminMuted),
                  ),
                ),
              );
            }
            final maxCount = visible.first.value;
            return SizedBox(
              height: 205,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in visible)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final barHeight =
                                      constraints.maxHeight *
                                      .72 *
                                      entry.value /
                                      maxCount;
                                  return Stack(
                                    alignment: Alignment.bottomCenter,
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        bottom: 0,
                                        child: Container(
                                          width: 44,
                                          height: barHeight,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFF7040FF),
                                                Color(0xFFB9A5FF),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              7,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: barHeight + 5,
                                        child: Text(
                                          '${entry.value}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 30,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Text(
                                  entry.key,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: adminMuted,
                                    fontSize: 11,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );

  Widget metricCard({
    required double width,
    required String title,
    required String collection,
    required IconData icon,
    required Color color,
    required Color background,
    required int tab,
    bool pendingOnly = false,
    bool reports = false,
  }) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: firestore.collection(collection).snapshots(),
    builder: (context, snapshot) {
      final docs = snapshot.data?.docs ?? [];
      final count = pendingOnly
          ? docs.where((doc) => doc.data()['status'] == 'pending').length
          : docs.length;
      return metricCardContent(
        width: width,
        title: title,
        count: count,
        icon: icon,
        color: color,
        background: background,
        onTap: () => updateState(() {
          selectedTab = tab;
          showReports = reports;
          showSystemReports = false;
        }),
      );
    },
  );

  Widget withdrawMetricCard(double width) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestore.collectionGroup('withdrawals').snapshots(),
        builder: (context, snapshot) => metricCardContent(
          width: width,
          title: 'Playmate Withdraw',
          count: snapshot.data?.docs.length ?? 0,
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFFFFB51F),
          background: const Color(0xFFFFF7E5),
          onTap: () => updateState(() => selectedTab = 3),
        ),
      );

  Widget metricCardContent({
    required double width,
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      width: width,
      height: 116,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: metricBackground(color, background),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: .10),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    color: adminInk,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: adminMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: color, size: 22),
        ],
      ),
    ),
  );

  Widget supportActionCard({required double width, required bool liveChat}) {
    if (liveChat) {
      const chatBlue = Color(0xFF168BEA);
      return InkWell(
        onTap: () => Navigator.of(context).push(
          CupertinoPageRoute<void>(
            builder: (_) => UMessagePage(
              adminMode: true,
              onAdminTabSelected: (index) {
                if (!mounted) return;
                updateState(() {
                  selectedTab = index;
                  showReports = false;
                  showSystemReports = false;
                });
              },
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: width,
          height: 116,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: metricBackground(chatBlue, const Color(0xFFEAF5FF)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: chatBlue.withValues(alpha: .12),
                child: const Icon(
                  Icons.chat_bubble_rounded,
                  color: chatBlue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Chat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: adminInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Messages',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: adminMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF168BEA),
                size: 22,
              ),
            ],
          ),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('systemReports').snapshots(),
      builder: (context, snapshot) => metricCardContent(
        width: width,
        title: 'Report a Problem',
        count: snapshot.data?.docs.length ?? 0,
        icon: Icons.flag_rounded,
        color: const Color(0xFF7040FF),
        background: const Color(0xFFF3EEFF),
        onTap: () => updateState(() {
          selectedTab = 4;
          showReports = false;
          showSystemReports = true;
        }),
      ),
    );
  }
}
