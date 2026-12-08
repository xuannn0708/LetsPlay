// ignore_for_file: deprecated_member_use

import 'package:letsplay/widgets/chat_list_view_page.dart';
import 'package:letsplay/widgets/chat_search_user_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SMessagePage extends StatefulWidget {
  const SMessagePage({super.key});

  @override
  State<SMessagePage> createState() => _SMessagePageState();
}

class _SMessagePageState extends State<SMessagePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChatListView(emptyWidget: _buildEmptyMessage()),

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: _newChatButton('New Chat', elevated: true),
      ),
    );
  }

  void _openChatSearch() {
    Navigator.push(
      context,
      CupertinoSheetRoute(
        builder: (context) => const ChatSearchUserPage(searchCustomers: true),
      ),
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
