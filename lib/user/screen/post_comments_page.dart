part of 'user_post_page.dart';

class _CommentsSheet extends StatefulWidget {
  final _FeedPost post;

  const _CommentsSheet({required this.post});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.78,
      padding: EdgeInsets.only(bottom: keyboardInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 54,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFB8BAC5),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  const SizedBox(width: 38),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Comments',
                        style: TextStyle(
                          color: _postInk,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.of(context).maybePop();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: _postInk,
                      size: 27,
                    ),
                  ),  
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('posts')
                    .doc(widget.post.id)
                    .collection('comments')
                    .orderBy('createdAt')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final comments = snapshot.data!.docs;
                  if (comments.isEmpty) {
                    return const Center(
                      child: Text(
                        'No comments yet.',
                        style: TextStyle(color: _postMuted),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    itemCount: comments.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 26, color: Color(0xFFE9EAF0)),
                    itemBuilder: (context, index) {
                      final data = comments[index].data();
                      final name = data['authorName']?.toString() ?? 'Player';
                      final image = data['authorImageUrl']?.toString();
                      final message = data['message']?.toString() ?? '';
                      final createdAt = data['createdAt'];
                      final time = createdAt is Timestamp
                          ? '${createdAt.toDate().hour.toString().padLeft(2, '0')}:${createdAt.toDate().minute.toString().padLeft(2, '0')}'
                          : 'Just now';
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFEDEEF4),
                            backgroundImage: image == null || image.isEmpty
                                ? null
                                : CachedNetworkImageProvider(image),
                            child: image == null || image.isEmpty
                                ? Text(
                                    name.isEmpty ? 'P' : name[0].toUpperCase(),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          color: _postInk,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      time,
                                      style: const TextStyle(
                                        color: _postMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  message,
                                  style: const TextStyle(
                                    color: _postInk,
                                    fontSize: 15,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE9EAF0)),
            SizedBox(
              height: 66,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                children: ['❤️', '🙌', '🔥', '😂', '😍']
                    .map(
                      (emoji) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: () => _commentController.text += emoji,
                          child: Container(
                            width: 70,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE6E7EF),
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 25),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  _currentUserAvatar(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitComment(),
                      decoration: InputDecoration(
                        hintText: 'Add a comment...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFAFAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(
                            color: Color(0xFFE6E7EF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(
                            color: Color(0xFFE6E7EF),
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: _postPurple,
                          ),
                          onPressed: _submitComment,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String initial, double size) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Color(0xFFEDEEF4),
      shape: BoxShape.circle,
    ),
    child: Text(
      initial,
      style: TextStyle(
        color: _postInk,
        fontSize: size * 0.38,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _currentUserAvatar() {
    final user = FirebaseAuth.instance.currentUser;
    final initial =
        (user?.displayName?.isNotEmpty == true
                ? user!.displayName![0]
                : user?.email?.isNotEmpty == true
                ? user!.email![0]
                : 'P')
            .toUpperCase();
    return _avatar(initial, 42);
  }

  Future<void> _submitComment() async {
    final message = _commentController.text.trim();
    if (message.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final userData =
          (await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .get())
              .data() ??
          {};
      final name = userData['userName']?.toString().trim();
      final postRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id);
      final commentRef = postRef.collection('comments').doc();
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) return;
        final count = (postSnapshot.data()?['comments'] as num?)?.toInt() ?? 0;
        transaction.set(commentRef, {
          'authorId': user.uid,
          'authorName': name == null || name.isEmpty
              ? user.displayName ?? 'Player'
              : name,
          'authorImageUrl': _imageUrlForPost(userData['profileImage']),
          'message': message,
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(postRef, {'comments': count + 1});
      });
      _commentController.clear();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not add comment: $error')));
    }
  }
}
