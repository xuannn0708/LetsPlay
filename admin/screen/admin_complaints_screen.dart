import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';

class AdminComplaintsScreen extends StatelessWidget
    with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminComplaintsScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => complaintsPage();

  Widget complaintsPage() => Column(
    children: [
      AdminSharedWidgets.pageHeader('Booking Complaints'),
      Expanded(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore.collection('bookingComplaints').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return AdminSharedWidgets.emptyPanel(
                'Could not load booking complaints',
              );
            }
            final docs = [...?snapshot.data?.docs]
              ..sort((a, b) {
                final aTime = a.data()['createdAt'];
                final bTime = b.data()['createdAt'];
                final ad = aTime is Timestamp ? aTime.toDate() : DateTime(1970);
                final bd = bTime is Timestamp ? bTime.toDate() : DateTime(1970);
                return bd.compareTo(ad);
              });
            if (docs.isEmpty) {
              return AdminSharedWidgets.emptyPanel('No booking complaints');
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data();
                final status = data['status']?.toString() ?? 'pending';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFFFEEF1),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Color(0xFFEE4565),
                      ),
                    ),
                    title: Text(
                      '${data['playmateName'] ?? 'Playmate'} · RM ${AdminComplaintsScreen.complaintAmount(data['amount']).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${data['customerName'] ?? 'Customer'} · ${data['game'] ?? ''} · ${status.toUpperCase()}\n${data['description'] ?? ''}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => reviewComplaint(doc),
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );

  static double complaintAmount(dynamic value) =>
      double.tryParse(
        (value?.toString() ?? '').replaceAll(RegExp(r'[^0-9.]'), ''),
      ) ??
      0;

  Future<void> reviewComplaint(
    QueryDocumentSnapshot<Map<String, dynamic>> complaint,
  ) async {
    final data = complaint.data();
    final images = List<String>.from(data['imageUrls'] ?? const <String>[]);
    final pending = data['status']?.toString() == 'pending';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final innerSurface = isDark
        ? const Color(0xFF29283A)
        : const Color(0xFFF7F6FC);
    final ink = isDark ? const Color(0xFFF4F2FF) : const Color(0xFF17192B);
    final muted = isDark ? const Color(0xFFB8B6CC) : const Color(0xFF7D8497);
    final status = data['status']?.toString() ?? 'pending';
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 460,
            maxHeight: MediaQuery.sizeOf(context).height * .86,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 19, 12, 13),
                child: Row(
                  children: [
                    Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1ECFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Color(0xFF7040FF),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Complaint review',
                            style: TextStyle(
                              color: ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Playmate: ${data['playmateName'] ?? 'Playmate'}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pending
                            ? const Color(0xFFFFF3D9)
                            : const Color(0xFFE8F8F0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status[0].toUpperCase() + status.substring(1),
                        style: TextStyle(
                          color: pending
                              ? const Color(0xFFD98A00)
                              : const Color(0xFF139C66),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: Icon(Icons.close_rounded, color: muted),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: muted.withValues(alpha: .18)),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: complaintInfoTile(
                              'CUSTOMER',
                              data['customerName']?.toString() ?? '-',
                              Icons.person_outline_rounded,
                              innerSurface,
                              ink,
                              muted,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: complaintInfoTile(
                              'GAME',
                              data['game']?.toString() ?? '-',
                              Icons.sports_esports_outlined,
                              innerSurface,
                              ink,
                              muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: complaintInfoTile(
                              'BOOKING ID',
                              data['bookingId']?.toString() ?? '-',
                              Icons.confirmation_number_outlined,
                              innerSurface,
                              ink,
                              muted,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: complaintInfoTile(
                              'AMOUNT',
                              'RM ${AdminComplaintsScreen.complaintAmount(data['amount']).toStringAsFixed(2)}',
                              Icons.account_balance_wallet_outlined,
                              innerSurface,
                              ink,
                              muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Customer’s description',
                        style: TextStyle(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: innerSurface,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          data['description']?.toString() ??
                              'No description provided.',
                          style: TextStyle(
                            color: ink,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          Text(
                            'Evidence',
                            style: TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${images.length} ${images.length == 1 ? 'image' : 'images'}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      if (images.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 19),
                          decoration: BoxDecoration(
                            color: innerSurface,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.image_not_supported_outlined,
                                color: muted,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'No images attached',
                                style: TextStyle(color: muted, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      else
                        SizedBox(
                          height: 112,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 9),
                            itemBuilder: (context, index) => InkWell(
                              borderRadius: BorderRadius.circular(13),
                              onTap: () => _showComplaintImage(images[index]),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: CachedNetworkImage(
                                  imageUrl: images[index],
                                  width: 112,
                                  height: 112,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: muted.withValues(alpha: .18)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 15),
                child: pending
                    ? Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                Navigator.pop(dialogContext);
                                await decideComplaint(complaint, refund: false);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: muted,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                side: BorderSide(
                                  color: muted.withValues(alpha: .35),
                                ),
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Dismiss / Ignore',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF7040FF),
                                    Color(0xFF218BF3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(dialogContext);
                                  await decideComplaint(
                                    complaint,
                                    refund: true,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  minimumSize: const Size.fromHeight(46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.currency_exchange_rounded,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Refund Customer',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Close'),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget complaintInfoTile(
    String label,
    String value,
    IconData icon,
    Color background,
    Color ink,
    Color muted,
  ) => Container(
    constraints: const BoxConstraints(minHeight: 74),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF7040FF)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .35,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _showComplaintImage(String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height * .78,
          child: InteractiveViewer(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> decideComplaint(
    QueryDocumentSnapshot<Map<String, dynamic>> complaint, {
    required bool refund,
  }) async {
    final data = complaint.data();
    final bookingDocumentId = data['bookingDocumentId']?.toString() ?? '';
    final bookingRef = firestore.collection('bookings').doc(bookingDocumentId);
    final playmateId = data['playmateId']?.toString() ?? '';
    final customerId = data['customerId']?.toString() ?? '';
    if (bookingDocumentId.isEmpty || playmateId.isEmpty || customerId.isEmpty) {
      return;
    }
    final playmateRef = firestore.collection('playmates').doc(playmateId);
    final customerRef = firestore.collection('users').doc(customerId);
    final earningRef = playmateRef.collection('earnings').doc(bookingRef.id);
    final refundRef = customerRef.collection('refunds').doc(complaint.id);
    final amount = AdminComplaintsScreen.complaintAmount(data['amount']);
    try {
      await firestore.runTransaction((transaction) async {
        final complaintSnapshot = await transaction.get(complaint.reference);
        final bookingSnapshot = await transaction.get(bookingRef);
        final earningSnapshot = await transaction.get(earningRef);
        final refundSnapshot = await transaction.get(refundRef);
        if (complaintSnapshot.data()?['status']?.toString() != 'pending') {
          throw StateError('This complaint has already been decided.');
        }
        if (!bookingSnapshot.exists) throw StateError('Booking was not found.');
        final earning = earningSnapshot.data();
        final held = earning?['status'] == 'held_for_complaint';
        if (refund) {
          if (!refundSnapshot.exists) {
            transaction.set(refundRef, {
              'bookingId': data['bookingId'],
              'complaintId': complaint.id,
              'amount': amount,
              'status': 'refund_credit_issued',
              'createdAt': FieldValue.serverTimestamp(),
            });
            transaction.set(customerRef, {
              'refundBalance': FieldValue.increment(amount),
            }, SetOptions(merge: true));
          }
          if (held) {
            transaction.update(earningRef, {
              'status': 'refunded',
              'complaintId': complaint.id,
            });
          }
          transaction.update(bookingRef, {
            'complaintStatus': 'refunded',
            'paymentStatus': 'refund_credit_issued',
          });
          transaction.update(complaint.reference, {
            'status': 'refunded',
            'resolvedAt': FieldValue.serverTimestamp(),
            'resolvedBy': FirebaseAuth.instance.currentUser?.uid,
          });
        } else {
          if (held) {
            transaction.update(earningRef, {
              'status': 'booking_completed',
              'complaintId': FieldValue.delete(),
            });
            transaction.set(playmateRef, {
              'earningsBalance': FieldValue.increment(amount),
              'earningsTotal': FieldValue.increment(amount),
            }, SetOptions(merge: true));
          } else if (!earningSnapshot.exists &&
              bookingSnapshot.data()?['status']?.toString().toLowerCase() ==
                  'completed') {
            transaction.set(earningRef, {
              'bookingId': bookingRef.id,
              'customerId': customerId,
              'customerName': data['customerName'] ?? '',
              'game': data['game'] ?? '',
              'amount': amount,
              'type': 'booking_completed',
              'status': 'booking_completed',
              'createdAt': FieldValue.serverTimestamp(),
            });
            transaction.set(playmateRef, {
              'earningsBalance': FieldValue.increment(amount),
              'earningsTotal': FieldValue.increment(amount),
            }, SetOptions(merge: true));
          }
          transaction.update(bookingRef, {'complaintStatus': 'dismissed'});
          transaction.update(complaint.reference, {
            'status': 'dismissed',
            'resolvedAt': FieldValue.serverTimestamp(),
            'resolvedBy': FirebaseAuth.instance.currentUser?.uid,
          });
        }
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            refund
                ? 'Refund credit issued to the customer.'
                : 'Complaint dismissed; held playmate earnings released.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not decide complaint: $error')),
      );
    }
  }
}
