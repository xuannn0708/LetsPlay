// ignore_for_file: deprecated_member_use

import 'package:letsplay/widgets/chat_list_view_page.dart';
import 'package:letsplay/widgets/chat_search_user_page.dart';
import 'package:letsplay/user/screen/user_profile2_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class UMessagePage extends StatefulWidget {
  final bool adminMode;
  final ValueChanged<int>? onAdminTabSelected;

  const UMessagePage({
    super.key,
    this.adminMode = false,
    this.onAdminTabSelected,
  });

  @override
  State<UMessagePage> createState() => _UMessagePageState();
}

class _UMessagePageState extends State<UMessagePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.adminMode
          ? Theme.of(context).scaffoldBackgroundColor
          : Theme.of(context).colorScheme.surface,
      body: widget.adminMode
          ? SafeArea(
              child: Column(
                children: [
                  _adminHeader(),
                  Expanded(child: ChatListView(emptyWidget: _buildEmptyMessage())),
                ],
              ),
            )
          : ChatListView(emptyWidget: _buildEmptyMessage()),
      bottomNavigationBar: widget.adminMode ? _adminBottomBar() : null,

      floatingActionButton: Padding(
        padding: widget.adminMode
            ? EdgeInsets.zero
            : const EdgeInsets.only(bottom: 90),
        child: _newChatButton('New Chat', elevated: true),
      ),
    );
  }

  Widget _adminHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 130,
                height: 40,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/logo_horizontal.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => _selectAdminTab(4),
            icon: const Icon(Icons.notifications_none_rounded),
            color: Theme.of(context).colorScheme.onSurface,
            iconSize: 21,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              CupertinoPageRoute<void>(
                builder: (_) => const UProfile2Page(),
              ),
            ),
            child: SizedBox(width: 40, height: 40, child: _adminAvatar()),
          ),
        ],
      ),
    ),
  );

  Widget _adminAvatar() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return _adminAvatarFallback();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final rawImage = snapshot.data?.data()?['profileImage'];
        final storedUrl = rawImage is Map
            ? rawImage['url']?.toString()
            : rawImage?.toString();
        final imageUrl = storedUrl != null && storedUrl.startsWith('http')
            ? storedUrl
            : user.photoURL;
        if (imageUrl == null || imageUrl.isEmpty) {
          return _adminAvatarFallback();
        }
        return ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => _adminAvatarFallback(),
          ),
        );
      },
    );
  }

  Widget _adminAvatarFallback() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CircleAvatar(
      radius: 20,
      backgroundColor: isDark
          ? const Color(0xFF302642)
          : const Color(0xFFF0EAFF),
      child: Icon(
        Icons.person_rounded,
        color: isDark ? const Color(0xFFB29AFF) : const Color(0xFF7040FF),
        size: 24,
      ),
    );
  }

  Widget _adminBottomBar() {
    const tabs = [
      (Icons.home_rounded, 'Dashboard'),
      (Icons.groups_rounded, 'Users'),
      (Icons.workspace_premium_rounded, 'Apply'),
      (Icons.account_balance_wallet_rounded, 'Withdraw'),
      (Icons.person_rounded, 'Profile'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF191A28)
              : Colors.white,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF343549)
                  : const Color(0xFFEEF0F5),
            ),
          ),
        ),
        child: Row(
          children: [
            for (var index = 0; index < tabs.length; index++)
              Expanded(
                child: InkWell(
                  onTap: () => _selectAdminTab(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: index == 0
                          ? const LinearGradient(
                              colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          tabs[index].$1,
                          size: 20,
                          color: index == 0
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tabs[index].$2,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            height: 1.1,
                            fontSize: 9,
                            fontWeight: index == 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: index == 0
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _selectAdminTab(int index) {
    Navigator.of(context).pop();
    widget.onAdminTabSelected?.call(index);
  }

  void _openChatSearch() {
    Navigator.push(
      context,
      CupertinoSheetRoute(builder: (context) => const ChatSearchUserPage()),
    );
  }

  Widget _newChatButton(String label, {IconData? icon, bool elevated = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openChatSearch,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: elevated
                ? const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyMessage() {
    final theme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: theme.secondary),

            const SizedBox(height: 20),

            Text(
              'No messages yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.primary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Start a conversation with a customer or playmate.',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.primary),
            ),

            const SizedBox(height: 24),

            _newChatButton('Start New Chat', icon: Icons.search),
          ],
        ),
      ),
    );
  }
}
