import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/booking_success_page.dart';
import 'package:letsplay/user/screen/user_page.dart';

const _confirmInk = Color(0xFF15192B);
const _confirmMuted = Color(0xFF858BA0);
const _confirmPurple = Color(0xFF6047FF);
const _confirmBlue = Color(0xFF198FF5);

class ConfirmBookingPage extends StatefulWidget {
  final String playmateId;
  final String playmate;
  final String playmateImage;
  final String game;
  final String serviceName;
  final String serviceId;
  final num unitPrice;
  final String gameImage;
  final String date;
  final String time;
  final String total;

  const ConfirmBookingPage({
    super.key,
    required this.playmateId,
    required this.playmate,
    required this.playmateImage,
    required this.game,
    this.serviceName = 'Service',
    this.serviceId = '',
    this.unitPrice = 0,
    required this.gameImage,
    required this.date,
    required this.time,
    required this.total,
  });

  @override
  State<ConfirmBookingPage> createState() => _ConfirmBookingPageState();
}

class _ConfirmBookingPageState extends State<ConfirmBookingPage> {
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _ink => _isDark ? const Color(0xFFF4F2FF) : _confirmInk;
  Color get _muted => _isDark ? const Color(0xFFB8B6CC) : _confirmMuted;
  Color get _surface => _isDark ? const Color(0xFF202131) : Colors.white;
  Color get _softSurface =>
      _isDark ? const Color(0xFF242332) : const Color(0xFFF8F7FC);
  Color get _border =>
      _isDark ? const Color(0xFF39384E) : const Color(0xFFE9E6FF);

  String _paymentMethod = 'E-Wallet';
  bool _submitting = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _isDark ? const Color(0xFF15141D) : Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: _ink),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Confirm Booking',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 18),
                _bookingSummary(),
                const SizedBox(height: 22),
                Text(
                  'Payment Method',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _paymentOption(
                        'E-Wallet',
                        Icons.account_balance_wallet_outlined,
                      ),
                      _paymentOption(
                        'Online Banking',
                        Icons.account_balance_outlined,
                      ),
                      _paymentOption('Card', Icons.credit_card_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: _softSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      _iconTile(Icons.monetization_on_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Total',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        widget.total,
                        style: const TextStyle(
                          color: _confirmPurple,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                onPressed: _submitting ? null : _sendBookingRequest,
                style: FilledButton.styleFrom(
                  backgroundColor: _confirmPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Confirm & Pay',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward_rounded, size: 24),
                        ],
                      ),
              ),
            ),
          ),
          _bottomNavigation(),
        ],
      ),
    ),
  );

  Future<void> _sendBookingRequest() async {
    final customer = FirebaseAuth.instance.currentUser;
    if (customer == null || widget.playmateId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to create this booking. Please sign in and try again.',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final booking = FirebaseFirestore.instance.collection('bookings').doc();
      await booking.set({
        'bookingId': booking.id,
        'customerId': customer.uid,
        'customerName': customer.displayName?.trim().isNotEmpty == true
            ? customer.displayName!.trim()
            : customer.email?.split('@').first ?? 'Customer',
        'playmateId': widget.playmateId,
        'playmateName': widget.playmate,
        if (widget.playmateImage.startsWith('http'))
          'playmateImage': widget.playmateImage,
        'game': widget.game,
        'serviceName': widget.serviceName,
        'serviceId': widget.serviceId,
        'unitPrice': widget.unitPrice,
        'date': widget.date,
        'time': widget.time,
        'paymentMethod': _paymentMethod,
        'total': widget.total,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookingSuccessPage(playmate: widget.playmate),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send booking request: $error')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _bookingSummary() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: _softSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _border),
    ),
    child: Column(
      children: [
        _summaryRow(
          icon: Icons.person,
          label: 'Playmate',
          value: widget.playmate,
          portrait: widget.playmateImage,
        ),
        _summaryRow(
          icon: Icons.sports_esports_rounded,
          label: 'Game',
          value: widget.game,
          image: widget.gameImage,
        ),
        _summaryRow(
          icon: Icons.sell_outlined,
          label: 'Service',
          value: widget.serviceName,
        ),
        _summaryRow(
          icon: Icons.calendar_month_rounded,
          label: 'Date',
          value: widget.date,
        ),
        _summaryRow(
          icon: Icons.access_time_filled_rounded,
          label: 'Time',
          value: widget.time,
        ),
        _summaryRow(
          icon: Icons.credit_card_rounded,
          label: 'Price',
          value: widget.total,
          last: true,
        ),
      ],
    ),
  );

  Widget _summaryRow({
    required IconData icon,
    required String label,
    required String value,
    String? image,
    String? portrait,
    bool last = false,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 70),
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(
              bottom: BorderSide(
                color: _isDark
                    ? const Color(0xFF39384E)
                    : const Color(0xFFE9E7F2),
              ),
            ),
    ),
    child: Row(
      children: [
        if (portrait != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: portrait.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: portrait,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => _iconTile(icon),
                  )
                : Image.asset(
                    portrait,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _iconTile(icon),
                  ),
          )
        else if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(image, width: 46, height: 46, fit: BoxFit.cover),
          )
        else
          _iconTile(icon),
        const SizedBox(width: 12),
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: TextStyle(
              color: _muted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _iconTile(IconData icon) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: _isDark ? const Color(0xFF30284A) : const Color(0xFFEDEAFF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: _confirmPurple, size: 23),
  );

  Widget _paymentOption(String label, IconData icon) {
    final selected = _paymentMethod == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _paymentMethod = label),
        borderRadius: BorderRadius.circular(17),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: [_confirmPurple, _confirmBlue])
                : null,
            color: selected ? null : _surface,
            border: Border.all(
              color: selected ? Colors.transparent : _border,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? Colors.white : _muted, size: 21),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomNavigation() => NavigationBarPage(
    currentIndex: 1,
    onDestinationSelected: _openNavigationDestination,
  );

  void _openNavigationDestination(int index) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => UserPage(initialIndex: index)),
      (route) => false,
    );
  }
}
