import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/widgets/chat_room_page.dart';

class ChatSearchUserPage extends StatefulWidget {
  const ChatSearchUserPage({super.key, this.searchCustomers = false});

  /// Playmate New Chat enables this to search both customers and playmates.
  final bool searchCustomers;

  @override
  State<ChatSearchUserPage> createState() => _ChatSearchUserPageState();
}

class _ChatSearchUserPageState extends State<ChatSearchUserPage> {
  static const _purple = Color(0xFF7040FF);

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  String _searchText = '';

  Stream<QuerySnapshot<Map<String, dynamic>>> get _playmateStream =>
      FirebaseFirestore.instance
          .collection('playmates')
          .where('status', isEqualTo: 'approved')
          .snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> get _customerStream =>
      FirebaseFirestore.instance.collection('users').snapshots();

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (mounted) setState(() => _isSearching = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _cancelSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
      _searchText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _playmateStream,
        builder: (context, playmateSnapshot) {
          if (playmateSnapshot.hasError) {
            return Center(child: Text('Error: ${playmateSnapshot.error}'));
          }
          if (!playmateSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final playmates = playmateSnapshot.data!.docs;
          if (!widget.searchCustomers) {
            return _buildSearchContent(context, theme, playmates, const []);
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _customerStream,
            builder: (context, customerSnapshot) {
              if (customerSnapshot.hasError) {
                return Center(child: Text('Error: ${customerSnapshot.error}'));
              }
              if (!customerSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildSearchContent(
                context,
                theme,
                playmates,
                customerSnapshot.data!.docs,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSearchContent(
    BuildContext context,
    ColorScheme theme,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> playmateDocuments,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> customerDocuments,
  ) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final users = <_ChatSearchUser>[];
    final seenIds = <String>{};

    for (final document in playmateDocuments) {
      if (document.id == currentUserId) continue;
      final profile = document.data();
      final name = profile['shopName']?.toString().trim();
      final username = profile['userName']?.toString().trim();
      users.add(
        _ChatSearchUser(
          id: document.id,
          name: name != null && name.isNotEmpty
              ? name
              : username != null && username.isNotEmpty
              ? username
              : 'Playmate',
          subtitle: profile['email']?.toString() ?? username ?? '',
          imageUrl: _imageUrl(profile['profileImage']),
          role: 'Playmate',
        ),
      );
      seenIds.add(document.id);
    }

    if (widget.searchCustomers) {
      for (final document in customerDocuments) {
        if (document.id == currentUserId ||
            seenIds.contains(document.id) ||
            document.data()['activeRole']?.toString() == 'playmate') {
          continue;
        }
        final profile = document.data();
        final name = profile['userName']?.toString().trim();
        users.add(
          _ChatSearchUser(
            id: document.id,
            name: name == null || name.isEmpty ? 'Customer' : name,
            subtitle: profile['email']?.toString() ?? '',
            imageUrl: _imageUrl(profile['profileImage']),
            role: 'Customer',
          ),
        );
      }
    }

    final filteredUsers = users.where((user) {
      final query = _searchText;
      return user.name.toLowerCase().contains(query) ||
          user.subtitle.toLowerCase().contains(query) ||
          user.role.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'New Chat',
                  style: TextStyle(
                    color: theme.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  color: _purple,
                  icon: const Icon(Icons.close_rounded, size: 25),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CupertinoSearchTextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    placeholder: widget.searchCustomers
                        ? 'Name, email, customer or playmate'
                        : 'Name, email, playmate',
                    backgroundColor: const Color(0xFFF5F2FF),
                    borderRadius: BorderRadius.circular(13),
                    itemColor: _purple,
                    style: TextStyle(color: theme.onSurface),
                    placeholderStyle: const TextStyle(color: Color(0xFF8990A8)),
                    onChanged: (value) => setState(
                      () => _searchText = value.trim().toLowerCase(),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    axis: Axis.horizontal,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _isSearching
                      ? Padding(
                          key: const ValueKey('cancel'),
                          padding: const EdgeInsets.only(left: 8),
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: _cancelSearch,
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: _purple),
                            ),
                          ),
                        )
                      : const SizedBox(key: ValueKey('empty')),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Expanded(
              child: _searchText.isEmpty
                  ? Center(
                      child: Text(
                        widget.searchCustomers
                            ? 'Search for a customer or playmate'
                            : 'Search for a playmate',
                        style: TextStyle(
                          fontSize: 17,
                          color: theme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : filteredUsers.isEmpty
                  ? Center(
                      child: Text(
                        widget.searchCustomers
                            ? 'No customer or playmate found'
                            : 'No playmate found',
                        style: TextStyle(
                          fontSize: 17,
                          color: theme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredUsers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final result = filteredUsers[index];
                        return ListTile(
                          tileColor: const Color(0xFFFAF9FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFFEAE5FF)),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: const Color(0xFFEFEAFF),
                            backgroundImage: result.imageUrl == null
                                ? null
                                : NetworkImage(result.imageUrl!),
                            child: result.imageUrl == null
                                ? const Icon(Icons.person, size: 28)
                                : null,
                          ),
                          title: Text(
                            result.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Color(0xFF18152D),
                            ),
                          ),
                          subtitle: Text(
                            '${result.subtitle} · ${result.role}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF858BA9)),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => ChatRoomPage(
                                  otherUserId: result.id,
                                  otherUserName: result.name,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _imageUrl(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map) {
      final url = value['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }
}

class _ChatSearchUser {
  const _ChatSearchUser({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.role,
  });

  final String id;
  final String name;
  final String subtitle;
  final String? imageUrl;
  final String role;
}
