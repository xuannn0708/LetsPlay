import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const _ink = Color(0xFF171B2D);
const _muted = Color(0xFF858BA3);
const _purple = Color(0xFF7040FF);
const _blue = Color(0xFF218BF3);

class SOrderPage extends StatefulWidget {
  const SOrderPage({super.key, this.initialTab = 1});

  final int initialTab;

  @override
  State<SOrderPage> createState() => _SOrderPageState();
}

class _SOrderPageState extends State<SOrderPage> {
  late int _selectedTab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view bookings.')),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          'Bookings',
          style: TextStyle(
            color: isDark ? Colors.white : _ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('playmateId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load bookings.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aDate = a.data()['createdAt'];
              final bDate = b.data()['createdAt'];
              final aMillis = aDate is Timestamp
                  ? aDate.millisecondsSinceEpoch
                  : 0;
              final bMillis = bDate is Timestamp
                  ? bDate.millisecondsSinceEpoch
                  : 0;
              return bMillis.compareTo(aMillis);
            });

          final visibleBookings = bookings.where((booking) {
            final status = booking.data()['status']?.toString().toLowerCase();
            return switch (_selectedTab) {
              0 => status == 'confirmed',
              1 => status == 'pending',
              _ => status != 'pending' && status != 'confirmed',
            };
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF242333)
                        : const Color(0xFFF0EFF8),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      _tab('Pending', _selectedTab == 1, isDark, () {
                        setState(() => _selectedTab = 1);
                      }),
                      _tab('Upcoming', _selectedTab == 0, isDark, () {
                        setState(() => _selectedTab = 0);
                      }),
                      _tab('History', _selectedTab == 2, isDark, () {
                        setState(() => _selectedTab = 2);
                      }),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: visibleBookings.isEmpty
                    ? Center(
                        child: Text(
                          _selectedTab == 2
                              ? 'No booking history yet.'
                              : _selectedTab == 1
                              ? 'No pending booking requests.'
                              : 'No upcoming bookings.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: _muted, fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: visibleBookings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _bookingCard(context, visibleBookings[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tab(String title, bool active, bool isDark, VoidCallback onTap) =>
      Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: active
                  ? const LinearGradient(colors: [_purple, _blue])
                  : null,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              title,
              style: TextStyle(
                color: active
                    ? Colors.white
                    : isDark
                    ? const Color(0xFFB8B6CC)
                    : _muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );

  Widget _bookingCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? const Color(0xFFF4F2FF) : _ink;
    final mutedText = isDark ? const Color(0xFFB8B6CC) : _muted;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final outline = isDark ? const Color(0xFF39384E) : const Color(0xFFE9E7F2);
    final data = document.data();
    final status = data['status']?.toString().toLowerCase() ?? 'pending';
    final isPending = status == 'pending';
    final statusLabel = switch (status) {
      'confirmed' => 'Confirmed',
      'declined' => 'Declined',
      'cancelled' => 'Cancelled',
      'completed' => 'Completed',
      _ => 'Pending',
    };
    final statusColor = status == 'confirmed' || status == 'completed'
        ? const Color(0xFF139C66)
        : status == 'pending'
        ? const Color(0xFFD98A00)
        : const Color(0xFF8B5260);
    final customer = data['customerName']?.toString().trim();
    final customerName = customer == null || customer.isEmpty
        ? 'Customer'
        : customer;
    final customerId = data['customerId']?.toString() ?? '';
    final game = data['game']?.toString() ?? '';
    final date = data['date']?.toString() ?? '';
    final time = data['time']?.toString() ?? '';
    final total = data['total']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: outline),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x080E153A),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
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
                  ? customerName
                  : profileName;
              final rawPhoto = profile['profileImage'];
              final photoUrl = rawPhoto is Map
                  ? rawPhoto['url']?.toString()
                  : rawPhoto?.toString();
              final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;

              return Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isDark
                        ? const Color(0xFF39324F)
                        : const Color(0xFFEDEEF4),
                    foregroundColor: primaryText,
                    backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
                    child: hasPhoto
                        ? null
                        : Text(
                            displayName.isEmpty
                                ? '?'
                                : displayName[0].toUpperCase(),
                          ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
                            color: primaryText,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          game,
                          style: TextStyle(color: mutedText, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 13),
          _detail(Icons.calendar_today_outlined, '$date  ·  $time', isDark),
          const SizedBox(height: 7),
          _detail(Icons.payments_outlined, total, isDark),
          if (isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _respond(context, document, 'declined'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD64550),
                    ),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _respond(context, document, 'confirmed'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Accept booking'),
                  ),
                ),
              ],
            ),
          ] else if (status == 'confirmed') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _respond(context, document, 'cancelled'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD64550),
                    ),
                    child: const Text('Cancel Order'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _respond(context, document, 'completed'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Complete Order'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String text, bool isDark) => Row(
    children: [
      Icon(icon, size: 16, color: isDark ? const Color(0xFFB8B6CC) : _muted),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: isDark ? const Color(0xFFB8B6CC) : _muted,
            fontSize: 12,
          ),
        ),
      ),
    ],
  );

  Future<void> _respond(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> booking,
    String status,
  ) async {
    try {
      if (status == 'completed') {
        final playmateId = FirebaseAuth.instance.currentUser?.uid;
        if (playmateId == null) throw StateError('Please sign in again.');
        final firestore = FirebaseFirestore.instance;
        final bookingRef = booking.reference;
        final earningRef = firestore
            .collection('playmates')
            .doc(playmateId)
            .collection('earnings')
            .doc(booking.id);
        final profileRef = firestore.collection('playmates').doc(playmateId);
        await firestore.runTransaction((transaction) async {
          final bookingSnapshot = await transaction.get(bookingRef);
          final earningSnapshot = await transaction.get(earningRef);
          if (!bookingSnapshot.exists) {
            throw StateError('Booking could not be found.');
          }
          if (bookingSnapshot.data()?['status']?.toString().toLowerCase() !=
              'confirmed') {
            throw StateError('Only confirmed bookings can be completed.');
          }

          final data = bookingSnapshot.data()!;
          final totalText = data['total']?.toString() ?? '';
          final amount = double.tryParse(
            totalText.replaceAll(RegExp(r'[^0-9.]'), ''),
          );
          if (amount == null || amount <= 0) {
            throw StateError('Booking total is missing or invalid.');
          }

          final complaintPending =
              data['complaintStatus']?.toString() == 'pending';
          if (!earningSnapshot.exists && !complaintPending) {
            transaction.set(earningRef, {
              'bookingId': booking.id,
              'customerId': data['customerId'],
              'customerName': data['customerName'],
              'game': data['game'],
              'serviceName': data['serviceName'],
              'amount': amount,
              'type': 'booking_completed',
              'status': 'booking_completed',
              'createdAt': FieldValue.serverTimestamp(),
            });
            transaction.set(profileRef, {
              'earningsBalance': FieldValue.increment(amount),
              'earningsTotal': FieldValue.increment(amount),
            }, SetOptions(merge: true));
          }
          transaction.update(bookingRef, {
            'status': 'completed',
            'completedAt': FieldValue.serverTimestamp(),
            'earningCredited': earningSnapshot.exists || !complaintPending,
            if (complaintPending) 'earningsHeldForComplaint': true,
          });
        });
      } else {
        await booking.reference.update({
          'status': status,
          if (status == 'confirmed' || status == 'declined')
            'respondedAt': FieldValue.serverTimestamp(),
          if (status == 'cancelled')
            'cancelledAt': FieldValue.serverTimestamp(),
        });
      }
      if (!context.mounted) return;
      if (status == 'confirmed') {
        setState(() => _selectedTab = 0);
      } else if (status == 'declined' ||
          status == 'cancelled' ||
          status == 'completed') {
        setState(() => _selectedTab = 2);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (status) {
            'confirmed' => 'Booking accepted.',
            'declined' => 'Booking declined.',
            'cancelled' => 'Order cancelled.',
            'completed' => 'Order marked complete.',
            _ => 'Booking updated.',
          }),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update booking: $error')),
      );
    }
  }
}
