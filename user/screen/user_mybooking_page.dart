import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/user/screen/report_booking_page.dart';
import 'package:letsplay/user/screen/booking_detail_page.dart';

const _bookingInk = Color(0xFF15192B);
const _bookingMuted = Color(0xFF747B96);
const _bookingPurple = Color(0xFF7040FF);
const _bookingBlue = Color(0xFF218BF3);

class UserMyBookingPage extends StatefulWidget {
  final ValueChanged<bool>? onReviewScreenChanged;

  const UserMyBookingPage({super.key, this.onReviewScreenChanged});

  @override
  UserMyBookingPageState createState() => UserMyBookingPageState();
}

class UserMyBookingPageState extends State<UserMyBookingPage> {
  bool _showHistory = false;
  _Booking? _reviewingBooking;
  final TextEditingController _reviewController = TextEditingController();
  int _selectedRating = 0;
  bool _isSubmittingReview = false;
  final Map<String, Future<String?>> _playmateImageRequests = {};

  @override
  Widget build(BuildContext context) {
    if (_reviewingBooking != null) {
      return _buildReviewPage(_reviewingBooking!);
    }

    final customer = FirebaseAuth.instance.currentUser;
    if (customer == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view your bookings.')),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('customerId', isEqualTo: customer.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Could not load your bookings.')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final allBookings =
            snapshot.data!.docs.map(_Booking.fromDocument).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final bookings = allBookings
            .where(
              (booking) =>
                  _showHistory ? booking.isHistory : booking.isUpcoming,
            )
            .toList();
        return _buildBookingsPage(bookings);
      },
    );
  }

  Widget _buildBookingsPage(List<_Booking> bookings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                height: 40,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'My Bookings',
                    style: TextStyle(
                      color: isDark ? Colors.white : _bookingInk,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF242333)
                      : const Color(0xFFF0EFF8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    _tab(
                      'Upcoming',
                      !_showHistory,
                      () => setState(() => _showHistory = false),
                    ),
                    _tab(
                      'History',
                      _showHistory,
                      () => setState(() => _showHistory = true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: bookings.isEmpty
                  ? Center(
                      child: Text(
                        _showHistory
                            ? 'No booking history yet'
                            : 'No upcoming bookings',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFB5B3C8)
                              : _bookingMuted,
                          fontSize: 15,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _bookingCard(bookings[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(colors: [_bookingPurple, _bookingBlue])
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : _bookingMuted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    ),
  );

  Widget _bookingCard(_Booking booking) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF202131) : Colors.white;
    final primaryText = isDark ? const Color(0xFFF4F2FF) : _bookingInk;
    final mutedText = isDark ? const Color(0xFFB5B3C8) : _bookingMuted;
    final avatarColor = isDark
        ? const Color(0xFF303146)
        : const Color(0xFFEDEEF4);
    final outlineColor = isDark
        ? const Color(0xFF39384E)
        : const Color(0xFFE6E3FB);
    final statusColor = switch (booking.status) {
      'Refunded' => const Color(0xFFE2475E),
      'Confirmed' || 'Completed' => const Color(0xFF139C66),
      'Pending' => const Color(0xFFD98A00),
      _ => const Color(0xFF8B5260),
    };
    final statusBg = switch (booking.status) {
      'Refunded' => const Color(0xFFFFE9ED),
      'Confirmed' || 'Completed' => const Color(0xFFE0F8ED),
      'Pending' => const Color(0xFFFFF3D9),
      _ => const Color(0xFFF9E8EC),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: outlineColor),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x080E153A),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FutureBuilder<String?>(
                future: _playmateImageUrl(booking),
                builder: (context, snapshot) {
                  final imageUrl = snapshot.data;
                  Widget initials = Center(
                    child: Text(
                      booking.initial,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                  return Container(
                    width: 50,
                    height: 50,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: avatarColor,
                      shape: BoxShape.circle,
                    ),
                    child: imageUrl == null
                        ? initials
                        : CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => initials,
                          ),
                  );
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.playmate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.game,
                      style: TextStyle(color: mutedText, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${booking.date}, ${booking.time.split(' – ').first}',
                      style: TextStyle(color: mutedText, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: statusColor, size: 8),
                    const SizedBox(width: 5),
                    Text(
                      booking.status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_bookingPurple, _bookingBlue],
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: TextButton(
                      onPressed: () => _showDetails(booking),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (booking.status == 'Completed' && !booking.isReviewed) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_bookingPurple, _bookingBlue],
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: TextButton(
                        onPressed: () => _rateBooking(booking),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'Rate',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (booking.status == 'Completed' && booking.isReviewed) ...[
                const SizedBox(width: 10),
                const Expanded(
                  child: SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        'Rated',
                        style: TextStyle(color: _bookingMuted),
                      ),
                    ),
                  ),
                ),
              ],
              if (booking.complaintStatus.isNotEmpty &&
                  booking.status != 'Refunded') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        'Report ${booking.complaintStatus}',
                        style: const TextStyle(
                          color: Color(0xFFE2475E),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<String?> _playmateImageUrl(_Booking booking) {
    final savedUrl = booking.playmateImage;
    if (savedUrl != null && savedUrl.startsWith('http')) {
      return Future.value(savedUrl);
    }
    if (booking.playmateId.isEmpty) return Future.value(null);
    return _playmateImageRequests.putIfAbsent(booking.playmateId, () async {
      try {
        final profile = await FirebaseFirestore.instance
            .collection('playmates')
            .doc(booking.playmateId)
            .get();
        final rawImage = profile.data()?['profileImage'];
        final url = rawImage is Map
            ? rawImage['url']?.toString()
            : rawImage?.toString();
        return url != null && url.startsWith('http') ? url : null;
      } catch (_) {
        return null;
      }
    });
  }

  Future<void> _showDetails(_Booking booking) async {
    final imageUrl = await _playmateImageUrl(booking);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingDetailPage(
          playmate: booking.playmate,
          playmateId: booking.playmateId,
          playmateImage: imageUrl,
          game: booking.game,
          date: booking.date,
          time: booking.time,
          payment: booking.payment,
          status: booking.status,
          bookingId: booking.bookingId,
          initial: booking.initial,
          onRate: booking.status == 'Completed' && !booking.isReviewed
              ? () {
                  Navigator.pop(context);
                  _rateBooking(booking);
                }
              : null,
          onReport:
              booking.status == 'Completed' && booking.complaintStatus.isEmpty
              ? () {
                  Navigator.of(context).pop();
                  _reportBooking(booking);
                }
              : null,
        ),
      ),
    );
  }

  Future<void> _reportBooking(_Booking booking) async {
    final customer = FirebaseAuth.instance.currentUser;
    if (customer == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportBookingPage(
          bookingDocumentId: booking.documentId,
          bookingId: booking.bookingId,
          playmateId: booking.playmateId,
          playmateName: booking.playmate,
          customerId: customer.uid,
          total: booking.total,
          game: booking.game,
        ),
      ),
    );
  }

  Future<void> _rateBooking(_Booking booking) async {
    _reviewController.clear();
    setState(() {
      _reviewingBooking = booking;
      _selectedRating = 0;
      _isSubmittingReview = false;
    });
    widget.onReviewScreenChanged?.call(true);
  }

  Widget _buildReviewPage(_Booking booking) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? const Color(0xFFF4F2FF) : _bookingInk;
    final muted = isDark ? const Color(0xFFB8B6CC) : _bookingMuted;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF15141D)
          : Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 76),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: closeReviewPage,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: ink,
                  ),
                  Expanded(
                    child: Text(
                      'Write a Review',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Center(
                      child: Icon(Icons.more_horiz_rounded, color: ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF202131)
                      : const Color(0xFFF8F7FC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF39384E)
                        : const Color(0xFFE8E6F0),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: isDark
                          ? const Color(0xFF303044)
                          : const Color(0xFFECEBF2),
                      child: Text(
                        booking.initial,
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.playmate,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${booking.game} · ${booking.date}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: muted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Your rating',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(5, (index) {
                  final rating = index + 1;
                  final selected = _selectedRating == rating;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index == 4 ? 0 : 5),
                      child: InkWell(
                        onTap: () => setState(() => _selectedRating = rating),
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: selected
                                ? const LinearGradient(
                                    colors: [_bookingPurple, _bookingBlue],
                                  )
                                : null,
                            color: selected
                                ? null
                                : isDark
                                ? const Color(0xFF242332)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : isDark
                                  ? const Color(0xFF454257)
                                  : const Color(0xFFDADCE8),
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              rating,
                              (_) => Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: selected ? Colors.white : ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              Text(
                'Your review',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF202131)
                        : const Color(0xFFFAFAFD),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF454257)
                          : const Color(0xFFE6E6F0),
                    ),
                  ),
                  child: Stack(
                    children: [
                      TextField(
                        controller: _reviewController,
                        maxLength: 500,
                        maxLines: null,
                        expands: true,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: ink),
                        decoration: InputDecoration(
                          hintText: 'Share your experience...',
                          hintStyle: TextStyle(color: muted),
                          contentPadding: const EdgeInsets.all(16),
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                      Positioned(
                        right: 14,
                        bottom: 10,
                        child: Text(
                          '${_reviewController.text.length}/500',
                          style: TextStyle(color: muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient:
                        _selectedRating > 0 &&
                            _reviewController.text.trim().isNotEmpty &&
                            !_isSubmittingReview
                        ? const LinearGradient(
                            colors: [_bookingPurple, _bookingBlue],
                          )
                        : null,
                    color:
                        _selectedRating > 0 &&
                            _reviewController.text.trim().isNotEmpty &&
                            !_isSubmittingReview
                        ? null
                        : isDark
                        ? const Color(0xFF454257)
                        : const Color(0xFFBFC2D0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ElevatedButton(
                    onPressed:
                        _selectedRating == 0 ||
                            _reviewController.text.trim().isEmpty ||
                            _isSubmittingReview
                        ? null
                        : () => _submitReview(booking),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      disabledForegroundColor: isDark
                          ? const Color(0xFFB8B6CC)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isSubmittingReview
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Review',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void closeReviewPage() {
    setState(() => _reviewingBooking = null);
    widget.onReviewScreenChanged?.call(false);
  }

  Future<void> _submitReview(_Booking booking) async {
    setState(() => _isSubmittingReview = true);
    try {
      final customer = FirebaseAuth.instance.currentUser;
      if (customer == null) {
        throw StateError('Please sign in to submit a review.');
      }
      final firestore = FirebaseFirestore.instance;
      final bookingRef = firestore
          .collection('bookings')
          .doc(booking.documentId);
      final reviewRef = firestore
          .collection('reviews')
          .doc('${customer.uid}_${booking.bookingId}');
      final profileRef = firestore
          .collection('playmates')
          .doc(booking.playmateId);
      await firestore.runTransaction((transaction) async {
        final bookingSnapshot = await transaction.get(bookingRef);
        final reviewSnapshot = await transaction.get(reviewRef);
        final profileSnapshot = await transaction.get(profileRef);
        if (bookingSnapshot.data()?['status']?.toString().toLowerCase() !=
            'completed') {
          throw StateError('Only completed bookings can be reviewed.');
        }
        if (reviewSnapshot.exists ||
            bookingSnapshot.data()?['reviewSubmitted'] == true) {
          throw StateError('This booking has already been reviewed.');
        }
        final profile = profileSnapshot.data() ?? <String, dynamic>{};
        final oldCount =
            int.tryParse(profile['reviewCount']?.toString() ?? '') ?? 0;
        final oldAverage =
            double.tryParse(profile['ratingAverage']?.toString() ?? '') ?? 0;
        final newCount = oldCount + 1;
        final newAverage =
            ((oldAverage * oldCount) + _selectedRating) / newCount;
        transaction.set(reviewRef, {
          'bookingId': booking.bookingId,
          'playmateId': booking.playmateId,
          'playmateName': booking.playmate,
          'game': booking.game,
          'rating': _selectedRating,
          'review': _reviewController.text.trim(),
          'customerId': customer.uid,
          'customerName': customer.displayName ?? customer.email ?? 'Customer',
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(bookingRef, {'reviewSubmitted': true});
        transaction.set(profileRef, {
          'ratingAverage': double.parse(newAverage.toStringAsFixed(2)),
          'reviewCount': newCount,
        }, SetOptions(merge: true));
      });
      if (!mounted) return;
      closeReviewPage();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Thanks for reviewing ${booking.playmate}!')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmittingReview = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save review: $error')));
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}

class _Booking {
  final String documentId;
  final String playmate;
  final String game;
  final String date;
  final String time;
  final String payment;
  final String status;
  final String initial;
  final String bookingId;
  final String playmateId;
  final String? playmateImage;
  final bool isReviewed;
  final String complaintStatus;
  final double total;
  final DateTime createdAt;

  const _Booking(
    this.documentId,
    this.playmate,
    this.game,
    this.date,
    this.time,
    this.payment,
    this.status,
    this.initial,
    this.bookingId,
    this.playmateId,
    this.playmateImage,
    this.isReviewed,
    this.complaintStatus,
    this.total,
    this.createdAt,
  );

  factory _Booking.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final playmate = data['playmateName']?.toString() ?? 'Playmate';
    final rawStatus = data['status']?.toString().toLowerCase() ?? 'pending';
    final complaintStatus = data['complaintStatus']?.toString() ?? '';
    final status = complaintStatus == 'refunded'
        ? 'Refunded'
        : switch (rawStatus) {
            'confirmed' || 'accepted' => 'Confirmed',
            'declined' || 'rejected' => 'Declined',
            'cancelled' || 'canceled' => 'Cancelled',
            'completed' => 'Completed',
            _ => 'Pending',
          };
    final createdAt = data['createdAt'];
    return _Booking(
      document.id,
      playmate,
      data['game']?.toString() ?? '',
      data['date']?.toString() ?? '',
      data['time']?.toString() ?? '',
      '${data['paymentMethod']?.toString() ?? ''} · ${data['total']?.toString() ?? ''}',
      status,
      playmate.isEmpty ? '?' : playmate[0].toUpperCase(),
      data['bookingId']?.toString() ?? document.id,
      data['playmateId']?.toString() ?? '',
      data['playmateImage']?.toString(),
      data['reviewSubmitted'] == true,
      complaintStatus,
      double.tryParse(
            (data['total']?.toString() ?? '').replaceAll(
              RegExp(r'[^0-9.]'),
              '',
            ),
          ) ??
          0,
      createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  bool get isUpcoming => status == 'Pending' || status == 'Confirmed';
  bool get isHistory => !isUpcoming;
}
