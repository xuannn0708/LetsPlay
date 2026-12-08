import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const _earningsPurple = Color(0xFF7040FF);
const _earningsBlue = Color(0xFF218BF3);
const _earningsInk = Color(0xFF171B2D);
const _earningsMuted = Color(0xFF858BA3);

class PlaymateEarningsPage extends StatefulWidget {
  const PlaymateEarningsPage({super.key});

  @override
  State<PlaymateEarningsPage> createState() => _PlaymateEarningsPageState();
}

class _PlaymateEarningsPageState extends State<PlaymateEarningsPage> {
  final _amountController = TextEditingController();
  final _bankController = TextEditingController();
  final _holderController = TextEditingController();
  final _accountController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _bankController.dispose();
    _holderController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark
        ? const Color(0xFF15141D)
        : const Color(0xFFF8F8FC);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view earnings.')),
      );
    }
    final firestore = FirebaseFirestore.instance;
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        title: const Text('Earnings'),
        centerTitle: true,
        backgroundColor: pageColor,
        foregroundColor: isDark ? const Color(0xFFF4F2FF) : _earningsInk,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: firestore.collection('playmates').doc(uid).snapshots(),
        builder: (context, profileSnapshot) {
          if (!profileSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = profileSnapshot.data?.data() ?? {};
          final balance = _number(profile['earningsBalance']);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_earningsPurple, _earningsBlue],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available earnings',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'RM ${balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _totalEarned(
                            uid,
                            _number(profile['earningsTotal']),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: balance > 0 && !_submitting
                              ? () => _showWithdrawForm(uid, balance)
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _earningsPurple,
                          ),
                          icon: const Icon(Icons.account_balance_outlined),
                          label: const Text('Withdraw'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Earnings history',
                style: TextStyle(
                  color: isDark ? const Color(0xFFF4F2FF) : _earningsInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              _combinedHistory(uid, isDark),
              Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  'Withdrawals are submitted as requests for processing.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB8B6CC) : _earningsMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _totalEarned(String uid, double fallback) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('playmates')
            .doc(uid)
            .collection('earnings')
            .snapshots(),
        builder: (context, snapshot) {
          var total = fallback;
          if (snapshot.hasData) {
            total = 0;
            for (final document in snapshot.data!.docs) {
              final data = document.data();
              final status = data['status']?.toString();
              if (status == 'held_for_complaint' || status == 'refunded') {
                continue;
              }
              total += _number(data['amount']);
            }
          }
          return Text(
            'Total earned  RM ${total.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          );
        },
      );

  Widget _combinedHistory(
    String uid,
    bool isDark,
  ) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('playmates')
        .doc(uid)
        .collection('earnings')
        .orderBy('createdAt', descending: true)
        .snapshots(),
    builder: (context, earningSnapshot) {
      if (earningSnapshot.hasError) {
        return const _HistoryMessage(text: 'Could not load earnings history.');
      }
      if (!earningSnapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('playmates')
            .doc(uid)
            .collection('withdrawals')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, withdrawalSnapshot) {
          if (withdrawalSnapshot.hasError) {
            return const _HistoryMessage(
              text: 'Could not load withdrawal history.',
            );
          }
          if (!withdrawalSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = <MapEntry<DateTime, Widget>>[];
          for (final document in earningSnapshot.data!.docs) {
            final data = document.data();
            entries.add(
              MapEntry(
                _historyDate(data['createdAt']),
                _earningHistoryCard(data, isDark),
              ),
            );
          }
          for (final document in withdrawalSnapshot.data!.docs) {
            final data = document.data();
            entries.add(
              MapEntry(
                _historyDate(data['createdAt']),
                _withdrawalHistoryCard(data, isDark),
              ),
            );
          }
          entries.sort((a, b) => b.key.compareTo(a.key));
          if (entries.isEmpty) {
            return const _HistoryMessage(
              text: 'Bookings and withdrawals will appear here.',
            );
          }
          return Column(children: entries.map((entry) => entry.value).toList());
        },
      );
    },
  );

  DateTime _historyDate(Object? value) => value is Timestamp
      ? value.toDate()
      : DateTime.fromMillisecondsSinceEpoch(0);

  String _formatHistoryDate(Object? value) {
    final date = _historyDate(value);
    if (date.millisecondsSinceEpoch == 0) return 'Recently';
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _earningHistoryCard(Map<String, dynamic> data, bool isDark) {
    final amount = _number(data['amount']);
    final status = data['status']?.toString() ?? 'booking_completed';
    final onHold = status == 'held_for_complaint';
    final refunded = status == 'refunded';
    final color = onHold
        ? const Color(0xFFD98A00)
        : refunded
        ? const Color(0xFFE2475E)
        : const Color(0xFF139C66);
    return _historyCard(
      isDark,
      icon: onHold
          ? Icons.hourglass_top_rounded
          : refunded
          ? Icons.currency_exchange_rounded
          : Icons.check_rounded,
      iconColor: onHold ? color : _earningsPurple,
      title: data['customerName']?.toString() ?? 'Completed booking',
      detail: [
        data['game']?.toString() ?? '',
        _formatHistoryDate(data['createdAt']),
        if (onHold) 'Pending refund review',
        if (refunded) 'Refunded',
      ].where((value) => value.isNotEmpty).join(' · '),
      amount: onHold
          ? 'RM ${amount.toStringAsFixed(2)} on hold'
          : refunded
          ? 'Refunded'
          : '+ RM ${amount.toStringAsFixed(2)}',
      amountColor: color,
      iconBackground: onHold
          ? (isDark ? const Color(0xFF40351F) : const Color(0xFFFFF3D9))
          : (isDark ? const Color(0xFF39324F) : const Color(0xFFF0EAFF)),
    );
  }

  Widget _withdrawalHistoryCard(Map<String, dynamic> data, bool isDark) {
    final status = data['status']?.toString() ?? 'pending';
    final amount = _number(data['amount'] ?? data['total']);
    final fee = _number(data['platformFee'] ?? amount * .10);
    final net = _number(data['netAmount'] ?? amount - fee);
    final date = _formatHistoryDate(data['createdAt']);
    final color = switch (status) {
      'approved' || 'paid' || 'completed' => const Color(0xFF139C66),
      'rejected' => const Color(0xFFE2475E),
      _ => const Color(0xFFD98A00),
    };
    final title = switch (status) {
      'approved' || 'paid' || 'completed' => 'Withdrawal approved',
      'rejected' => 'Withdrawal rejected',
      _ => 'Withdrawal pending approval',
    };
    return _historyCard(
      isDark,
      icon: status == 'rejected'
          ? Icons.close_rounded
          : status == 'pending'
          ? Icons.hourglass_top_rounded
          : Icons.account_balance_wallet_outlined,
      iconColor: color,
      title: title,
      detail:
          '${data['bankName']?.toString() ?? 'Bank transfer'} · $date · 10% fee RM ${fee.toStringAsFixed(2)} · Net RM ${net.toStringAsFixed(2)}',
      amount: status == 'rejected'
          ? 'Returned RM ${amount.toStringAsFixed(2)}'
          : '− RM ${amount.toStringAsFixed(2)}',
      amountColor: color,
      iconBackground: status == 'pending'
          ? (isDark ? const Color(0xFF40351F) : const Color(0xFFFFF3D9))
          : (isDark ? const Color(0xFF39324F) : const Color(0xFFF0EAFF)),
    );
  }

  Widget _historyCard(
    bool isDark, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String detail,
    required String amount,
    required Color amountColor,
    required Color iconBackground,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF202131) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? const Color(0xFF39384E) : const Color(0xFFEAE8F2),
      ),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: iconBackground,
          child: Icon(icon, color: iconColor),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? const Color(0xFFF4F2FF) : _earningsInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? const Color(0xFFB8B6CC) : _earningsMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            amount,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _showWithdrawForm(String uid, double balance) async {
    _amountController.clear();
    _bankController.clear();
    _holderController.clear();
    _accountController.clear();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF202131)
              : null,
          title: const Text('Withdraw earnings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Available: RM ${balance.toStringAsFixed(2)}'),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _amountController,
                  builder: (context, _) {
                    final requested =
                        double.tryParse(_amountController.text.trim()) ?? 0;
                    final fee = requested * .10;
                    final payout = requested - fee;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF29283A)
                            : const Color(0xFFF3F0FF),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '10% platform charge applies after admin approval.',
                            style: TextStyle(
                              color: _earningsPurple,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Fee: RM ${fee.toStringAsFixed(2)}  ·  You receive: RM ${payout.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: _earningsMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _formField(
                  _amountController,
                  'Amount (RM)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _formField(_bankController, 'Bank name'),
                _formField(_holderController, 'Account holder name'),
                _formField(
                  _accountController,
                  'Bank account number',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Do not enter your card PIN or security code.',
                  style: TextStyle(color: _earningsMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _submitting
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: _submitting
                  ? null
                  : () async {
                      setDialogState(() => _submitting = true);
                      final success = await _submitWithdrawal(uid, balance);
                      if (!mounted) return;
                      setDialogState(() => _submitting = false);
                      if (success && dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFF4F2FF)
            : _earningsInk,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFB8B6CC)
              : _earningsMuted,
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF29283A)
            : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF47465B)
                : const Color(0xFFEAE8F2),
          ),
        ),
      ),
    ),
  );

  Future<bool> _submitWithdrawal(String uid, double shownBalance) async {
    final rawAmount = double.tryParse(_amountController.text.trim());
    final amount = rawAmount == null
        ? null
        : double.parse(rawAmount.toStringAsFixed(2));
    if (amount == null ||
        amount <= 0 ||
        _bankController.text.trim().isEmpty ||
        _holderController.text.trim().isEmpty ||
        _accountController.text.trim().isEmpty) {
      _showMessage('Enter a valid amount and complete all bank details.');
      return false;
    }
    if (amount > shownBalance) {
      _showMessage('The withdrawal amount exceeds your available balance.');
      return false;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      final profileRef = firestore.collection('playmates').doc(uid);
      final requestRef = profileRef.collection('withdrawals').doc();
      await firestore.runTransaction((transaction) async {
        final profileSnapshot = await transaction.get(profileRef);
        final currentBalance = _number(
          profileSnapshot.data()?['earningsBalance'],
        );
        if (amount > currentBalance) {
          throw StateError('The withdrawal amount exceeds your balance.');
        }
        transaction.update(profileRef, {
          'earningsBalance': currentBalance - amount,
        });
        final platformFee = double.parse((amount * .10).toStringAsFixed(2));
        transaction.set(requestRef, {
          'amount': amount,
          'platformFeeRate': 0.10,
          'platformFee': platformFee,
          'netAmount': double.parse((amount - platformFee).toStringAsFixed(2)),
          'bankName': _bankController.text.trim(),
          'accountHolder': _holderController.text.trim(),
          'accountNumber': _accountController.text.trim(),
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      _showMessage('Withdrawal request submitted for processing.');
      return true;
    } catch (error) {
      _showMessage('Could not submit withdrawal: $error');
      return false;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  double _number(Object? value) => value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '') ?? 0;
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202131) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isDark ? const Color(0xFFB8B6CC) : _earningsMuted,
        ),
      ),
    );
  }
}
