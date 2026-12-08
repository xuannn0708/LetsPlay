import 'package:flutter/material.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/admin/screen/admin_complaints_screen.dart';

class AdminWithdrawalsScreen extends StatelessWidget
    with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminWithdrawalsScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => withdrawalsList();

  Widget withdrawalsList() => Column(
    children: [
      AdminSharedWidgets.pageHeader('Playmate Withdraw'),
      Expanded(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore.collectionGroup('withdrawals').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return AdminSharedWidgets.emptyPanel(
                'Could not load withdrawals',
              );
            }
            final docs = [...?snapshot.data?.docs]
              ..sort((a, b) {
                final aPending = a.data()['status']?.toString() == 'pending';
                final bPending = b.data()['status']?.toString() == 'pending';
                if (aPending != bPending) return aPending ? -1 : 1;
                final aTime = a.data()['createdAt'];
                final bTime = b.data()['createdAt'];
                final ad = aTime is Timestamp ? aTime.toDate() : DateTime(1970);
                final bd = bTime is Timestamp ? bTime.toDate() : DateTime(1970);
                return bd.compareTo(ad);
              });
            if (docs.isEmpty) {
              return AdminSharedWidgets.emptyPanel('No withdrawal requests');
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => withdrawalCard(docs[index]),
            );
          },
        ),
      ),
    ],
  );

  Widget withdrawalCard(QueryDocumentSnapshot<Map<String, dynamic>> request) {
    final data = request.data();
    final status = data['status']?.toString() ?? 'pending';
    final pending = status == 'pending';
    final gross = AdminComplaintsScreen.complaintAmount(
      data['amount'] ?? data['total'],
    );
    final fee = AdminComplaintsScreen.complaintAmount(
      data['platformFee'] ?? gross * .10,
    );
    final net = AdminComplaintsScreen.complaintAmount(
      data['netAmount'] ?? gross - fee,
    );
    final playmateId = request.reference.parent.parent?.id ?? '';
    final createdAt = data['createdAt'];
    final date = createdAt is Timestamp
        ? '${createdAt.toDate().day}/${createdAt.toDate().month}/${createdAt.toDate().year}'
        : 'Recently';
    final statusColor = switch (status) {
      'approved' || 'paid' || 'completed' =>
        isDarkMode ? const Color(0xFF64D9A4) : const Color(0xFF139C66),
      'rejected' =>
        isDarkMode ? const Color(0xFFFF8290) : const Color(0xFFE2475E),
      _ => isDarkMode ? const Color(0xFFFFC65C) : const Color(0xFFD98A00),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF202131) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF343549) : const Color(0xFFE9E6F4),
        ),
        boxShadow: isDarkMode
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x080F1A35),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: isDarkMode
                    ? const Color(0xFF302642)
                    : const Color(0xFFF0EAFF),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: isDarkMode
                      ? const Color(0xFFB29AFF)
                      : const Color(0xFF7040FF),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RM ${gross.toStringAsFixed(2)} withdrawal',
                      style: TextStyle(
                        color: adminInk,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Playmate ${playmateId.isEmpty ? 'unknown' : playmateId} · $date',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: adminMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  status[0].toUpperCase() + status.substring(1),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? const Color(0xFF292A3B)
                  : const Color(0xFFF7F6FC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                withdrawalInfo('Bank', data['bankName']?.toString() ?? '-'),
                withdrawalInfo(
                  'Account holder',
                  data['accountHolder']?.toString() ?? '-',
                ),
                withdrawalInfo(
                  'Account number',
                  data['accountNumber']?.toString() ?? '-',
                ),
                withdrawalInfo(
                  'Request amount',
                  'RM ${gross.toStringAsFixed(2)}',
                ),
                withdrawalInfo(
                  'Platform fee (10%)',
                  '− RM ${fee.toStringAsFixed(2)}',
                ),
                withdrawalInfo(
                  'Playmate receives',
                  'RM ${net.toStringAsFixed(2)}',
                  last: true,
                  valueColor: isDarkMode
                      ? const Color(0xFFB29AFF)
                      : const Color(0xFF7040FF),
                ),
              ],
            ),
          ),
          if (pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => decideWithdrawal(request, approve: false),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDarkMode
                          ? const Color(0xFFFF8290)
                          : const Color(0xFFE2475E),
                      side: BorderSide(
                        color: isDarkMode
                            ? const Color(0xFF6B3541)
                            : const Color(0xFFFFD5DC),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => decideWithdrawal(request, approve: true),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Approve'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF7040FF),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 9),
            Text(
              status == 'approved'
                  ? 'Approved for payout. Transfer RM ${net.toStringAsFixed(2)} to the playmate.'
                  : status == 'rejected'
                  ? 'Request rejected. The full request amount was returned to available earnings.'
                  : 'Net payout: RM ${net.toStringAsFixed(2)}',
              style: TextStyle(color: adminMuted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget withdrawalInfo(
    String label,
    String value, {
    bool last = false,
    Color? valueColor,
  }) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 7),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: adminMuted, fontSize: 11)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: valueColor ?? adminInk,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> decideWithdrawal(
    QueryDocumentSnapshot<Map<String, dynamic>> request, {
    required bool approve,
  }) async {
    final parent = request.reference.parent.parent;
    if (parent == null) return;
    final data = request.data();
    final amount = AdminComplaintsScreen.complaintAmount(
      data['amount'] ?? data['total'],
    );
    final fee = double.parse((amount * .10).toStringAsFixed(2));
    final net = double.parse((amount - fee).toStringAsFixed(2));
    final platformFeeRef = firestore
        .collection('platformFees')
        .doc('${parent.id}_${request.id}');
    final action = approve ? 'approve' : 'reject';
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${approve ? 'Approve' : 'Reject'} withdrawal?'),
        content: Text(
          approve
              ? 'Approve RM ${amount.toStringAsFixed(2)} gross. The 10% fee is RM ${fee.toStringAsFixed(2)}, so the playmate receives RM ${net.toStringAsFixed(2)}.'
              : 'Reject this request and return RM ${amount.toStringAsFixed(2)} to the playmate’s available earnings?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approve ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    try {
      await firestore.runTransaction((transaction) async {
        final requestSnapshot = await transaction.get(request.reference);
        final profileSnapshot = await transaction.get(parent);
        if (requestSnapshot.data()?['status']?.toString() != 'pending') {
          throw StateError(
            'This withdrawal request has already been reviewed.',
          );
        }
        if (!profileSnapshot.exists) {
          throw StateError('Playmate account could not be found.');
        }
        transaction.update(request.reference, {
          'status': approve ? 'approved' : 'rejected',
          'amount': amount,
          'platformFeeRate': .10,
          'platformFee': fee,
          'netAmount': net,
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
          if (approve) 'approvedAt': FieldValue.serverTimestamp(),
          if (!approve) 'rejectedAt': FieldValue.serverTimestamp(),
        });
        if (!approve) {
          transaction.set(parent, {
            'earningsBalance': FieldValue.increment(amount),
          }, SetOptions(merge: true));
        } else {
          transaction.set(platformFeeRef, {
            'playmateId': parent.id,
            'withdrawalId': request.id,
            'grossAmount': amount,
            'feeRate': .10,
            'feeAmount': fee,
            'payoutAmount': net,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Withdrawal approved. Net payout is RM ${net.toStringAsFixed(2)}.'
                : 'Withdrawal rejected and funds returned.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not $action withdrawal: $error')),
      );
    }
  }
}
