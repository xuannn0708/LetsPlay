import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/user/screen/report_problem_page.dart';
import 'package:letsplay/widgets/chat_room_page.dart';

const _supportInk = Color(0xFF15192B);
const _supportMuted = Color(0xFF747B96);
const _supportPurple = Color(0xFF7040FF);
const _supportBlue = Color(0xFF218BF3);

class CustomerSupportPage extends StatefulWidget {
  const CustomerSupportPage({super.key});

  @override
  State<CustomerSupportPage> createState() => _CustomerSupportPageState();
}

class _CustomerSupportPageState extends State<CustomerSupportPage> {
  bool _showAllFaqs = false;
  bool _openingAdminChat = false;
  final _faqs = const [
    (
      'How do I become a Playmate?',
      Icons.person_outline_rounded,
      'Open your profile and choose Apply Playmate. Complete the application form and submit it for review.',
    ),
    (
      'How do I make a booking?',
      Icons.calendar_month_outlined,
      'Choose a Playmate, select an available time, and follow the booking steps to confirm.',
    ),
    (
      'How do I receive my payment?',
      Icons.credit_card_outlined,
      'Payments are handled through the payment method selected during checkout. Check your Playmate account for earnings.',
    ),
    (
      'What should I do if there is a problem?',
      Icons.help_outline_rounded,
      'Use Report a Problem to send our team the details. Include the booking ID when your issue is about a booking.',
    ),
    (
      'Can I cancel a booking?',
      Icons.event_busy_outlined,
      'Cancellation options depend on the booking status. Open the booking details to see available actions.',
    ),
    (
      'How can I update my account?',
      Icons.manage_accounts_outlined,
      'Open Profile, then Edit Profile to update your personal details and photos.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark
        ? const Color(0xFF15141D)
        : const Color(0xFFFAFAFE);
    final visibleFaqs = _showAllFaqs ? _faqs : _faqs.take(4).toList();
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: pageColor,
        foregroundColor: isDark ? const Color(0xFFF4F2FF) : _supportInk,
        surfaceTintColor: pageColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Customer Support',
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            _heroCard(),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _contactCard(liveChat: true)),
                const SizedBox(width: 12),
                Expanded(child: _contactCard(liveChat: false)),
              ],
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _showAllFaqs = !_showAllFaqs),
                  child: Text(
                    _showAllFaqs ? 'Show Less' : 'See All',
                    style: const TextStyle(
                      color: _supportPurple,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF202131) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF39384E)
                      : const Color(0xFFE9EAF4),
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < visibleFaqs.length; i++) ...[
                    _faqTile(visibleFaqs[i]),
                    if (i != visibleFaqs.length - 1)
                      Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: isDark
                            ? const Color(0xFF39384E)
                            : const Color(0xFFEDEEF5),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 14, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF29233D), Color(0xFF202B3C)]
              : const [Color(0xFFF2F0FF), Color(0xFFF0F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF39364F) : const Color(0xFFE9E7F8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "We're Here to Help!",
                  style: TextStyle(
                    color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Get support for your bookings, accounts or any issues on LetsPlay.',
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB8B6CC) : _supportMuted,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 76,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.headset_rounded, size: 80, color: _supportPurple),
                Positioned(
                  right: 0,
                  bottom: 22,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9AC7FF),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Color(0x338080FF), blurRadius: 10),
                      ],
                    ),
                    child: const Icon(
                      Icons.chat_bubble_rounded,
                      size: 25,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard({required bool liveChat}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = liveChat ? 'Live Chat' : 'Report a Problem';
    final description = liveChat
        ? 'Chat with our support team in real-time.'
        : "Let us know the issue you're facing.";
    final icon = liveChat
        ? Icons.chat_bubble_outline_rounded
        : Icons.report_gmailerrorred_rounded;
    final actionIcon = liveChat
        ? Icons.chat_bubble_outline_rounded
        : Icons.article_outlined;

    return Container(
      height: 250,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? (liveChat
                    ? const [Color(0xFF242333), Color(0xFF202B3C)]
                    : const [Color(0xFF29233D), Color(0xFF242333)])
              : (liveChat
                    ? const [Color(0xFFF7F6FF), Color(0xFFF2F5FF)]
                    : const [Color(0xFFFFF8FF), Color(0xFFF8F4FF)]),
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF39384E) : const Color(0xFFE9E7F5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark
                      ? (liveChat
                            ? const Color(0xFF39324F)
                            : const Color(0xFF40314F))
                      : (liveChat
                            ? const Color(0xFFE9E5FF)
                            : const Color(0xFFF3E4FF)),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _supportPurple, size: 32),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right,
                size: 30,
                color: isDark ? const Color(0xFFE1DFEA) : _supportInk,
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 24,
            child: liveChat
                ? const Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: Color(0xFF10B981)),
                      SizedBox(width: 6),
                      Text(
                        'Online now',
                        style: TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 22,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 50,
            child: Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? const Color(0xFFB8B6CC) : _supportMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: liveChat
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_supportPurple, _supportBlue],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextButton.icon(
                      onPressed: _openingAdminChat ? null : _openAdminChat,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: _openingAdminChat
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(actionIcon, size: 20),
                      label: Text(
                        _openingAdminChat ? 'Connecting...' : 'Start Chat',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReportProblemPage(),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _supportPurple,
                      side: const BorderSide(color: _supportPurple, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(actionIcon, size: 20),
                    label: const Text(
                      'Report Now',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _faqTile((String, IconData, String) faq) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(70, 0, 18, 16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF39324F) : const Color(0xFFEEF0FF),
            shape: BoxShape.circle,
          ),
          child: Icon(faq.$2, color: _supportPurple, size: 25),
        ),
        title: Text(
          faq.$1,
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F2FF) : _supportInk,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDark ? const Color(0xFFE1DFEA) : _supportInk,
          size: 25,
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              faq.$3,
              style: TextStyle(
                color: isDark ? const Color(0xFFB8B6CC) : _supportMuted,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAdminChat() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showChatError('Please sign in to contact support.');
      return;
    }

    setState(() => _openingAdminChat = true);
    try {
      final admins = await FirebaseFirestore.instance
          .collection('users')
          .where('roles', arrayContains: 'admin')
          .get();
      final availableAdmins = admins.docs
          .where((admin) => admin.id != currentUser.uid)
          .toList();

      if (!mounted) return;
      if (availableAdmins.isEmpty) {
        _showChatError('No support admin is available right now.');
        return;
      }

      final admin = availableAdmins.first;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatRoomPage(
            otherUserId: admin.id,
            otherUserName: 'Admin',
          ),
        ),
      );
    } catch (error) {
      _showChatError('Could not connect to support: $error');
    } finally {
      if (mounted) setState(() => _openingAdminChat = false);
    }
  }

  void _showChatError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
