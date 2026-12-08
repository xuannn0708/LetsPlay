import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

part 'create_post_page.dart';
part 'post_comments_page.dart';

const _postInk = Color(0xFF15192B);
const _postMuted = Color(0xFF777E99);
const _postPurple = Color(0xFF7040FF);
const _postBlue = Color(0xFF218BF3);

String? _imageUrlForPost(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  if (value is Map) {
    final url = value['url']?.toString().trim();
    if (url != null && url.isNotEmpty) return url;
  }
  return null;
}

class UPostPage extends StatefulWidget {
  const UPostPage({super.key});

  @override
  State<UPostPage> createState() => _UPostPageState();
}

class _UPostPageState extends State<UPostPage> {
  final _searchController = TextEditingController();
  int _selectedTab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view posts.')),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('following')
          .snapshots(),
      builder: (context, followingSnapshot) {
        final followingIds =
            followingSnapshot.data?.docs
                .map((document) => document.id)
                .toSet() ??
            <String>{};
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('posts')
              .orderBy('createdAt', descending: true)
              .limit(100)
              .snapshots(),
          builder: (context, postSnapshot) {
            if (postSnapshot.hasError) {
              return const Scaffold(
                body: Center(child: Text('Could not load posts.')),
              );
            }
            if (!postSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final posts = postSnapshot.data!.docs
                .map(
                  (document) =>
                      _FeedPost.fromDocument(document, followingIds, user.uid),
                )
                .where(
                  (post) =>
                      _selectedTab == 0 ||
                      followingIds.contains(post.authorId),
                )
                .where((post) {
                  final query = _searchController.text.trim().toLowerCase();
                  return query.isEmpty ||
                      post.author.toLowerCase().contains(query) ||
                      post.message.toLowerCase().contains(query);
                })
                .toList();
            return _buildFeed(context, isDark, posts, user.uid);
          },
        );
      },
    );
  }

  Widget _buildFeed(
    BuildContext context,
    bool isDark,
    List<_FeedPost> visiblePosts,
    String currentUserId,
  ) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
              child: SizedBox(
                height: 38,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Post',
                        style: TextStyle(
                          color: isDark ? Colors.white : _postInk,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 34,
                        height: 34,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: _showComposer,
                      icon: const Icon(
                        Icons.add_rounded,
                        color: _postPurple,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                height: 44,
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search people or posts',
                    hintStyle: TextStyle(
                      color: isDark ? const Color(0xFFB5B3C8) : _postMuted,
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? const Color(0xFFB5B3C8) : _postMuted,
                      size: 20,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 42,
                      minHeight: 42,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF202131)
                        : const Color(0xFFF2F1F8),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: [
                  _filterChip('Recommend', 0),
                  _filterChip('Followed', 1),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: visiblePosts.isEmpty
                  ? Center(
                      child: Text(
                        _selectedTab == 1
                            ? 'Follow people to see their posts'
                            : 'No posts found',
                        style: TextStyle(
                          color: isDark ? const Color(0xFFB5B3C8) : _postMuted,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 22),
                      itemCount: visiblePosts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _postCard(visiblePosts[index], currentUserId),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, int index) {
    final selected = _selectedTab == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: [_postPurple, _postBlue])
                : null,
            color: selected ? null : colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? Colors.transparent : colors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : isDark
                  ? colors.onSurface
                  : _postInk,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _postCard(_FeedPost post, String currentUserId) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardInk = isDark ? Colors.white : _postInk;
    final cardMuted = isDark ? const Color(0xFFB5B3C8) : _postMuted;
    final cardSurface = isDark ? const Color(0xFF202131) : Colors.white;
    final outline = isDark ? const Color(0xFF3A3B50) : const Color(0xFFE6E3FB);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _postAvatar(post, 48, cardInk),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author,
                      style: TextStyle(
                        color: cardInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.date,
                      style: TextStyle(color: cardMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (post.authorId != currentUserId)
                post.isFollowing
                    ? OutlinedButton(
                        onPressed: () => _toggleFollow(post, currentUserId),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cardMuted,
                          side: BorderSide(color: outline),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          minimumSize: const Size(76, 34),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Following',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_postPurple, Color(0xFF218BF3)],
                          ),
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        child: TextButton(
                          onPressed: () => _toggleFollow(post, currentUserId),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            minimumSize: const Size(76, 34),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Follow',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(Icons.more_horiz_rounded, color: cardInk),
                onSelected: (value) {
                  if (value == 'follow') _toggleFollow(post, currentUserId);
                  if (value == 'report') _showInfo('Post reported.');
                  if (value == 'delete') _deletePost(post, currentUserId);
                },
                itemBuilder: (_) => [
                  if (post.authorId == currentUserId)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete post'),
                    )
                  else ...[
                    if (post.isFollowing)
                      const PopupMenuItem(
                        value: 'follow',
                        child: Text('Unfollow'),
                      ),
                    const PopupMenuItem(
                      value: 'report',
                      child: Text('Report'),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (post.message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 12, 2, 0),
              child: Text(
                post.message,
                style: TextStyle(color: cardInk, fontSize: 15, height: 1.35),
              ),
            ),
          if (post.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: _NetworkPostGallery(images: post.imageUrls),
            ),
          ],
          if (post.message.isNotEmpty) const SizedBox(height: 11),
          Divider(height: 1, color: outline),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => _toggleLike(post, currentUserId),
                icon: Icon(
                  post.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: post.isLiked ? Colors.pinkAccent : cardInk,
                  size: 22,
                ),
                label: Text(
                  '${post.likes}',
                  style: TextStyle(color: cardInk, fontSize: 13),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: () => _showComments(post),
                icon: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: cardInk,
                  size: 21,
                ),
                label: Text(
                  '${post.comments}',
                  style: TextStyle(color: cardInk, fontSize: 13),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _postAvatar(_FeedPost post, double size, Color fallbackColor) {
    final imageUrl = post.authorImageUrl;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFEDEEF4),
      foregroundColor: fallbackColor,
      backgroundImage: imageUrl == null || imageUrl.isEmpty
          ? null
          : CachedNetworkImageProvider(imageUrl),
      child: imageUrl == null || imageUrl.isEmpty
          ? Text(
              post.initial,
              style: TextStyle(
                fontSize: size * .38,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }

  Future<void> _toggleFollow(_FeedPost post, String currentUserId) async {
    if (post.authorId == currentUserId) return;
    final reference = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .collection('following')
        .doc(post.authorId);
    try {
      if (post.isFollowing) {
        await reference.delete();
      } else {
        await reference.set({
          'userId': post.authorId,
          'userName': post.author,
          'profileImage': post.authorImageUrl,
          'followedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      _showInfo('Could not update follow: $error');
    }
  }

  Future<void> _deletePost(_FeedPost post, String currentUserId) async {
    if (post.authorId != currentUserId) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This post will be removed from the feed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(post.id)
          .delete();
      for (var index = 0; index < post.imageUrls.length; index++) {
        try {
          await FirebaseStorage.instance
              .ref()
              .child('posts/$currentUserId/${post.id}/image_$index.jpg')
              .delete();
        } catch (_) {
          // The feed post is already deleted; an unavailable image can be
          // cleaned up later without blocking the user's delete action.
        }
      }
    } catch (error) {
      _showInfo('Could not delete post: $error');
    }
  }

  Future<void> _toggleLike(_FeedPost post, String currentUserId) async {
    final firestore = FirebaseFirestore.instance;
    final postReference = firestore.collection('posts').doc(post.id);
    try {
      await firestore.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postReference);
        if (!postSnapshot.exists) return;
        final data = postSnapshot.data() ?? {};
        final likes = (data['likes'] as num?)?.toInt() ?? 0;
        final likedBy =
            (data['likedBy'] as List?)?.cast<String>() ?? <String>[];
        if (likedBy.contains(currentUserId)) {
          transaction.update(postReference, {
            'likes': likes > 0 ? likes - 1 : 0,
            'likedBy': FieldValue.arrayRemove([currentUserId]),
          });
        } else {
          transaction.update(postReference, {
            'likes': likes + 1,
            'likedBy': FieldValue.arrayUnion([currentUserId]),
          });
        }
      });
    } catch (error) {
      _showInfo('Could not update like: $error');
    }
  }

  Future<void> _showComposer() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    var profile =
        (await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get())
            .data() ??
        {};
    String? authorImageUrl = _imageUrl(profile['profileImage']);
    var authorName = profile['userName']?.toString().trim();
    if (profile['activeRole'] == 'playmate') {
      final playmate =
          (await FirebaseFirestore.instance
                  .collection('playmates')
                  .doc(user.uid)
                  .get())
              .data();
      if (playmate != null) {
        final shopName = playmate['shopName']?.toString().trim();
        if (shopName != null && shopName.isNotEmpty) authorName = shopName;
        authorImageUrl = _imageUrl(playmate['profileImage']) ?? authorImageUrl;
      }
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _CreatePostPage(
          authorName: authorName == null || authorName.isEmpty
              ? user.displayName ?? 'Player'
              : authorName,
          authorImageUrl: authorImageUrl,
        ),
      ),
    );
  }

  String? _imageUrl(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map) {
      final url = value['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  Future<void> _showComments(_FeedPost post) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CommentsSheet(post: post),
    );
    if (mounted) setState(() {});
  }

  void _showInfo(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}

class _PostPhotoGallery extends StatefulWidget {
  final List<Uint8List> images;

  const _PostPhotoGallery({required this.images});

  @override
  State<_PostPhotoGallery> createState() => _PostPhotoGalleryState();
}

class _PostPhotoGalleryState extends State<_PostPhotoGallery> {
  int _currentIndex = 0;
  List<Size?> _imageSizes = [];

  @override
  void initState() {
    super.initState();
    _loadImageSizes();
  }

  Future<void> _loadImageSizes() async {
    final sizes = await Future.wait(widget.images.map(_decodeImageSize));
    if (mounted) setState(() => _imageSizes = sizes);
  }

  Future<Size?> _decodeImageSize(Uint8List bytes) async {
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final size = Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
      frame.image.dispose();
      return size;
    } catch (_) {
      return null;
    } finally {
      codec?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageSize = _currentIndex < _imageSizes.length
            ? _imageSizes[_currentIndex]
            : null;
        final imageHeight = imageSize == null
            ? (constraints.maxWidth * 0.38).clamp(100.0, 240.0).toDouble()
            : (constraints.maxWidth * imageSize.height / imageSize.width)
                  .clamp(100.0, constraints.maxWidth * 1.5)
                  .toDouble();

        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: SizedBox(
            height: imageHeight,
            child: Stack(
              children: [
                PageView.builder(
                  itemCount: widget.images.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) => Container(
                    color: const Color(0xFFF2F1F8),
                    alignment: Alignment.center,
                    child: Image.memory(
                      widget.images[index],
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (widget.images.length > 1)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_currentIndex + 1}/${widget.images.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeedPost {
  final String id;
  final String authorId;
  final String author;
  final String initial;
  final String date;
  final String message;
  final String? authorImageUrl;
  final List<String> imageUrls;
  int likes;
  int comments;
  final bool isLiked;
  final bool isFollowing;

  _FeedPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.initial,
    required this.date,
    required this.message,
    required this.authorImageUrl,
    required this.imageUrls,
    required this.likes,
    required this.comments,
    required this.isLiked,
    required this.isFollowing,
  });

  factory _FeedPost.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
    Set<String> followingIds,
    String currentUserId,
  ) {
    final data = document.data();
    final authorId = data['authorId']?.toString() ?? '';
    final author = data['authorName']?.toString().trim();
    final imageValue = data['imageUrls'];
    final likedBy = data['likedBy'];
    final createdAt = data['createdAt'];
    final date = createdAt is Timestamp
        ? '${createdAt.toDate().day} ${_monthName(createdAt.toDate().month)} ${createdAt.toDate().year}'
        : 'Just now';
    return _FeedPost(
      id: document.id,
      authorId: authorId,
      author: author == null || author.isEmpty ? 'Player' : author,
      initial: author == null || author.isEmpty ? 'P' : author[0].toUpperCase(),
      date: date,
      message: data['caption']?.toString() ?? '',
      authorImageUrl: data['authorImageUrl']?.toString(),
      imageUrls: imageValue is List
          ? imageValue.whereType<String>().toList()
          : const [],
      likes: (data['likes'] as num?)?.toInt() ?? 0,
      comments: (data['comments'] as num?)?.toInt() ?? 0,
      isLiked: likedBy is List && likedBy.contains(currentUserId),
      isFollowing: followingIds.contains(authorId),
    );
  }
}

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

class _NetworkPostGallery extends StatefulWidget {
  const _NetworkPostGallery({required this.images});

  final List<String> images;

  @override
  State<_NetworkPostGallery> createState() => _NetworkPostGalleryState();
}

class _NetworkPostGalleryState extends State<_NetworkPostGallery> {
  int _index = 0;
  List<Size?> _imageSizes = [];

  @override
  void initState() {
    super.initState();
    _loadImageSizes();
  }

  @override
  void didUpdateWidget(covariant _NetworkPostGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images != widget.images) {
      _index = 0;
      _loadImageSizes();
    }
  }

  Future<void> _loadImageSizes() async {
    final sizes = await Future.wait(widget.images.map(_decodeImageSize));
    if (mounted) setState(() => _imageSizes = sizes);
  }

  Future<Size?> _decodeImageSize(String url) {
    final completer = Completer<Size?>();
    final stream = CachedNetworkImageProvider(
      url,
    ).resolve(const ImageConfiguration());
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (imageInfo, _) {
        if (!completer.isCompleted) {
          completer.complete(
            Size(
              imageInfo.image.width.toDouble(),
              imageInfo.image.height.toDouble(),
            ),
          );
        }
        stream.removeListener(listener);
        imageInfo.image.dispose();
      },
      onError: (Object _, StackTrace? _) {
        if (!completer.isCompleted) completer.complete(null);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final imageSize = _index < _imageSizes.length
          ? _imageSizes[_index]
          : null;
      final imageHeight = imageSize == null
          ? 190.0
          : (constraints.maxWidth * imageSize.height / imageSize.width)
                .clamp(100.0, constraints.maxWidth * 1.5)
                .toDouble();
      return SizedBox(
        height: imageHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => Container(
                color: const Color(0xFFF2F1F8),
                alignment: Alignment.center,
                child: CachedNetworkImage(
                  imageUrl: widget.images[index],
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                  placeholder: (_, _) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, _, _) =>
                      const Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_index + 1}/${widget.images.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
