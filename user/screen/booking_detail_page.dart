import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/chat_room_page.dart';

const _detailInk = Color(0xFF15192B);
const _detailMuted = Color(0xFF747B96);
const _detailPurple = Color(0xFF7040FF);
const _detailBlue = Color(0xFF218BF3);

class BookingDetailPage extends StatelessWidget {
  final String playmate;
  final String playmateId;
  final String? playmateImage;
  final String game;
  final String date;
  final String time;
  final String payment;
  final String status;
  final String bookingId;
  final String initial;
  final VoidCallback? onRate;
  final VoidCallback? onReport;

  const BookingDetailPage({
    super.key,
    required this.playmate,
    this.playmateId = '',
    this.playmateImage,
    required this.game,
    required this.date,
    required this.time,
    required this.payment,
    required this.status,
    required this.bookingId,
    required this.initial,
    this.onRate,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? const Color(0xFFF4F2FF) : _detailInk;
    final muted = isDark ? const Color(0xFFB8B6CC) : _detailMuted;
    final statusColor = switch (status) {
      'Confirmed' ||
      'Completed' => isDark ? const Color(0xFF42D392) : const Color(0xFF139C66),
      'Pending' => isDark ? const Color(0xFFFFC451) : const Color(0xFFD98A00),
      _ => isDark ? const Color(0xFFFF91A2) : const Color(0xFF8B5260),
    };
    final statusBackground = switch (status) {
      'Confirmed' ||
      'Completed' => isDark ? const Color(0xFF1D392F) : const Color(0xFFE0F8ED),
      'Pending' => isDark ? const Color(0xFF3A3020) : const Color(0xFFFFF3D9),
      _ => isDark ? const Color(0xFF3A252D) : const Color(0xFFF9E8EC),
    };

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF15141D)
          : const Color(0xFFFAFAFE),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: ink),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Booking Details',
                          style: TextStyle(
                            color: ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: _cardDecoration(isDark),
                    child: Row(
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF303044)
                                : const Color(0xFFE8E9EF),
                            shape: BoxShape.circle,
                          ),
                          child: playmateImage == null
                              ? _initialAvatar(ink)
                              : CachedNetworkImage(
                                  imageUrl: playmateImage!,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, _) =>
                                      _initialAvatar(ink),
                                ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                playmate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                game,
                                style: TextStyle(color: muted, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _statusBadge(status, statusColor, statusBackground),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: _cardDecoration(isDark),
                    child: Column(
                      children: [
                        _infoRow('Booking ID', bookingId, isDark: isDark),
                        _infoRow('Date', date, isDark: isDark),
                        _infoRow('Time', time, isDark: isDark),
                        _infoRow('Payment', payment, isDark: isDark),
                        _infoRow(
                          'Status',
                          status,
                          valueColor: statusColor,
                          isDark: isDark,
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: muted, size: 22),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          status == 'Pending'
                              ? 'Your booking request is waiting for the playmate to accept or decline.'
                              : status == 'Confirmed'
                              ? 'The playmate accepted this booking. They will update it when the order is completed or cancelled.'
                              : 'This booking is in your history.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  if (onRate != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_detailPurple, _detailBlue],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton.icon(
                          onPressed: onRate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.star_rounded),
                          label: const Text(
                            'Rate Playmate',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (onReport != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: onReport,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE2475E),
                          side: const BorderSide(color: Color(0xFFFFD5DC)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text(
                          'Report a Problem',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_detailPurple, _detailBlue],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () => _openChat(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text(
                          'Message Playmate',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _bottomNavigation(context),
          ],
        ),
      ),
    );
  }

  Widget _initialAvatar(Color ink) => Center(
    child: Text(
      initial,
      style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w700),
    ),
  );

  void _openChat(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to message this playmate.'),
        ),
      );
      return;
    }
    if (playmateId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not find this playmate account.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ChatRoomPage(otherUserId: playmateId, otherUserName: playmate),
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) => BoxDecoration(
    color: isDark ? const Color(0xFF202131) : const Color(0xFFF8F7FC),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: isDark ? const Color(0xFF39384E) : const Color(0xFFE6E3FB),
    ),
  );

  Widget _statusBadge(String label, Color foreground, Color background) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: foreground, size: 10),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );

  Widget _infoRow(
    String label,
    String value, {
    Color? valueColor,
    required bool isDark,
    bool last = false,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(
              bottom: BorderSide(
                color: isDark
                    ? const Color(0xFF39384E)
                    : const Color(0xFFE7E6EE),
              ),
            ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isDark ? const Color(0xFFB8B6CC) : _detailMuted,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color:
                  valueColor ?? (isDark ? const Color(0xFFF4F2FF) : _detailInk),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bottomNavigation(BuildContext context) => NavigationBarPage(
    currentIndex: 1,
    onDestinationSelected: (index) {
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => UserPage(initialIndex: index)),
        (route) => false,
      );
    },
  );
}
