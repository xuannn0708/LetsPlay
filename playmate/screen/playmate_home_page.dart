import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:letsplay/playmate/screen/playmate_service_management_page.dart';
import 'package:letsplay/playmate/screen/playmate_earnings_page.dart';
import 'package:letsplay/user/screen/customer_support_page.dart';

const _purple = Color(0xFF7040FF);
const _blue = Color(0xFF218BF3);
const _ink = Color(0xFF15192B);
const _muted = Color(0xFF747B96);

class ShomePage extends StatelessWidget {
  const ShomePage({super.key, this.onNavigate, this.onOpenBookings});

  final ValueChanged<int>? onNavigate;
  final ValueChanged<int>? onOpenBookings;

  void _go(int index) => onNavigate?.call(index);

  void _openBookings(int tab) {
    if (onOpenBookings != null) {
      onOpenBookings!(tab);
    } else {
      _go(1);
    }
  }

  void _openServiceManagement(BuildContext context) {
    final playmateId = FirebaseAuth.instance.currentUser?.uid;
    if (playmateId == null) return;
    Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => PlaymateServiceManagementPage(onNavigate: onNavigate),
      ),
    );
  }

  void _openEarnings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PlaymateEarningsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final card = isDark ? const Color(0xFF202131) : Colors.white;
    final ink = isDark ? const Color(0xFFF4F2FF) : _ink;
    final muted = isDark ? const Color(0xFFAAA8BE) : _muted;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
          children: [
            _welcomeCard(isDark, ink, muted),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 9,
              mainAxisSpacing: 9,
              childAspectRatio: 1,
              children: [
                _shortcut(
                  'Service\nManagement',
                  Icons.add_box_outlined,
                  card,
                  ink,
                  isDark: isDark,
                  onTap: () => _openServiceManagement(context),
                ),
                _shortcut(
                  'My Bookings',
                  Icons.calendar_month_outlined,
                  card,
                  ink,
                  isDark: isDark,
                  onTap: () => _go(1),
                ),
                _shortcut(
                  'Earnings',
                  Icons.account_balance_wallet_outlined,
                  card,
                  ink,
                  isDark: isDark,
                  onTap: () => _openEarnings(context),
                ),
                _shortcut(
                  'Customer\nSupport',
                  Icons.headset_mic_outlined,
                  card,
                  ink,
                  isDark: isDark,
                  onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (_) => const CustomerSupportPage(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _bookingSections(ink, muted, card, isDark),
          ],
        ),
      ),
    );
  }

  Widget _welcomeCard(bool isDark, Color ink, Color muted) => Container(
    height: 176,
    padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: isDark
            ? const [Color(0xFF28213E), Color(0xFF202B3C)]
            : const [Color(0xFFF2EDFF), Color(0xFFEEF5FF)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: isDark ? const Color(0xFF39364F) : const Color(0xFFEAE5FF),
      ),
    ),
    child: Stack(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Icon(
            Icons.sports_esports_rounded,
            size: 138,
            color: _purple.withValues(alpha: 0.16),
          ),
        ),
        Positioned(
          right: 27,
          top: 16,
          child: Icon(
            Icons.workspace_premium_rounded,
            size: 43,
            color: _blue.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(
          width: 230,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome back,',
                style: TextStyle(
                  color: muted,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Playmate!',
                style: TextStyle(
                  color: ink,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Manage your services, check bookings and grow your profile.',
                style: TextStyle(color: muted, fontSize: 14, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _shortcut(
    String label,
    IconData icon,
    Color card,
    Color ink, {
    required bool isDark,
    required VoidCallback onTap,
  }) => Material(
    color: card,
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: isDark ? const Color(0xFF343447) : const Color(0x1A7040FF),
          ),
          boxShadow: isDark
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x100D1740),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _purple, size: 30),
            const SizedBox(height: 5),
            SizedBox(
              height: 25,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(color: ink, fontSize: 11, height: 1.1),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _sectionHeader(
    String title,
    String action,
    Color ink,
    VoidCallback onTap,
  ) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: _purple),
        child: Text(
          action,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  Widget _emptyBookingCard(
    Color card,
    Color muted,
    IconData icon,
    String title,
    String description,
    bool isDark,
  ) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    decoration: BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x1A7040FF)),
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: isDark
                  ? [Color(0xFF39324F), Color(0xFF273548)]
                  : [Color(0xFFECE5FF), Color(0xFFE6F2FF)],
            ),
          ),
          child: Icon(icon, color: _purple, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: muted, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(description, style: TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _bookingSections(Color ink, Color muted, Color card, bool isDark) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('playmateId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Could not load bookings.'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final bookings = snapshot.data!.docs.toList()
          ..sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];
            final aMillis = aTime is Timestamp
                ? aTime.millisecondsSinceEpoch
                : 0;
            final bMillis = bTime is Timestamp
                ? bTime.millisecondsSinceEpoch
                : 0;
            return bMillis.compareTo(aMillis);
          });
        final pending = bookings
            .where(
              (booking) =>
                  booking.data()['status']?.toString().toLowerCase() ==
                  'pending',
            )
            .take(3)
            .toList();
        final upcoming = bookings
            .where(
              (booking) =>
                  booking.data()['status']?.toString().toLowerCase() ==
                  'confirmed',
            )
            .take(3)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(
              'Pending Bookings',
              'See All',
              ink,
              () => _openBookings(1),
            ),
            const SizedBox(height: 10),
            if (pending.isEmpty)
              _emptyBookingCard(
                card,
                muted,
                Icons.hourglass_top_rounded,
                'No pending bookings',
                'New customer requests will appear here.',
                isDark,
              )
            else
              ...pending.map(
                (booking) => _bookingPreview(booking, muted, card, ink, isDark),
              ),
            const SizedBox(height: 12),
            _sectionHeader(
              'Upcoming Bookings',
              'See All',
              ink,
              () => _openBookings(0),
            ),
            const SizedBox(height: 10),
            if (upcoming.isEmpty)
              _emptyBookingCard(
                card,
                muted,
                Icons.event_available_outlined,
                'No upcoming bookings',
                'Confirmed bookings will appear here.',
                isDark,
              )
            else
              ...upcoming.map(
                (booking) => _bookingPreview(booking, muted, card, ink, isDark),
              ),
          ],
        );
      },
    );
  }

  Widget _bookingPreview(
    QueryDocumentSnapshot<Map<String, dynamic>> booking,
    Color muted,
    Color card,
    Color ink,
    bool isDark,
  ) {
    final data = booking.data();
    final name = data['customerName']?.toString().trim();
    final customer = name == null || name.isEmpty ? 'Customer' : name;
    final customerId = data['customerId']?.toString() ?? '';
    final game = data['game']?.toString() ?? '';
    final date = data['date']?.toString() ?? '';
    final time = data['time']?.toString() ?? '';
    final total = data['total']?.toString() ?? '';
    final rawStatus = data['status']?.toString() ?? 'Pending';
    final status = switch (rawStatus.toLowerCase()) {
      'pending' => 'Pending',
      'confirmed' => 'Confirmed',
      _ => rawStatus,
    };
    final statusColor = status.toLowerCase() == 'confirmed'
        ? const Color(0xFF139C66)
        : status.toLowerCase() == 'pending'
        ? const Color(0xFFD98A00)
        : muted;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: customerId.isEmpty
          ? null
          : FirebaseFirestore.instance
                .collection('users')
                .doc(customerId)
                .snapshots(),
      builder: (context, customerSnapshot) {
        final profile = customerSnapshot.data?.data() ?? {};
        final profileName = profile['userName']?.toString().trim();
        final displayName = profileName == null || profileName.isEmpty
            ? customer
            : profileName;
        final photoValue = profile['profileImage'];
        final photoUrl = photoValue is Map
            ? photoValue['url']?.toString()
            : photoValue?.toString();
        final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

        return Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? const Color(0xFF343447) : const Color(0x1A7040FF),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isDark
                    ? const Color(0xFF39324F)
                    : const Color(0xFFECE5FF),
                foregroundColor: isDark ? const Color(0xFFC6B6FF) : _purple,
                backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
                child: hasPhoto ? null : Text(displayName[0].toUpperCase()),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(game, style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text(
                      '$date · $time',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    total,
                    style: const TextStyle(
                      color: _purple,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
