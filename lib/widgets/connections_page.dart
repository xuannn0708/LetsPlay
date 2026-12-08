import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/user/screen/playmate_detail_page.dart';

class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key, required this.userId, required this.type});

  final String userId;
  final String type;

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    final firestore = FirebaseFirestore.instance;
    if (type == 'Followers') {
      return firestore
          .collectionGroup('following')
          .where('userId', isEqualTo: userId)
          .snapshots();
    }
    return firestore
        .collection('users')
        .doc(userId)
        .collection(type == 'Following' ? 'following' : 'favorites')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF15141D) : Colors.white;
    final primaryText = isDark
        ? const Color(0xFFF4F2FF)
        : const Color(0xFF17172A);
    final mutedText = isDark
        ? const Color(0xFFB8B6CC)
        : const Color(0xFF858BA9);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(type, style: TextStyle(color: primaryText)),
        centerTitle: true,
        foregroundColor: primaryText,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final error = snapshot.error;
            final errorCode = error is FirebaseException
                ? error.code
                : 'unknown';
            debugPrint('Failed to load $type for $userId: $error');
            return Center(
              child: Text(
                'Could not load this list ($errorCode).',
                style: TextStyle(color: mutedText),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.where((doc) {
            // Old or malformed follow records can contain the signed-in user.
            // Never show that account in its own connections list.
            if (type == 'Followers') {
              final followerId = doc.reference.parent.parent?.id;
              return followerId != userId;
            }
            final linkedUserId = doc.data()['userId']?.toString();
            return doc.id != userId && linkedUserId != userId;
          }).toList();
          if (docs.isEmpty) {
            final message = switch (type) {
              'Followers' => 'No followers yet',
              'Following' => 'You are not following anyone yet',
              _ => 'You have not favorited any playmates yet',
            };
            return Center(
              child: Text(message, style: TextStyle(color: mutedText)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: isDark ? const Color(0xFF39384E) : const Color(0xFFEAEAF2),
            ),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final followerId = type == 'Followers'
                  ? doc.reference.parent.parent?.id
                  : null;
              if (followerId != null) {
                return FutureBuilder<Map<String, dynamic>>(
                  future: _personData(followerId),
                  builder: (context, person) => _connectionTile(
                    person.data ?? const {},
                    title: 'User',
                    targetUserId: followerId,
                    isDark: isDark,
                    primaryText: primaryText,
                    mutedText: mutedText,
                  ),
                );
              }
              return FutureBuilder<Map<String, dynamic>>(
                future: _personData(doc.id),
                builder: (context, person) {
                  final currentProfile = person.data;
                  return _connectionTile(
                    currentProfile == null || currentProfile.isEmpty
                        ? data
                        : currentProfile,
                    title: 'Playmate',
                    subtitle: type == 'Favourite' ? 'Playmate' : null,
                    targetUserId: doc.id,
                    isDark: isDark,
                    primaryText: primaryText,
                    mutedText: mutedText,
                    onTap: type == 'Favourite'
                        ? () => _openPlaymate(context, doc.id)
                        : null,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _personData(String followerId) async {
    final firestore = FirebaseFirestore.instance;
    final snapshots = await Future.wait([
      firestore.collection('users').doc(followerId).get(),
      firestore.collection('playmates').doc(followerId).get(),
    ]);
    final userData = snapshots[0].data() ?? <String, dynamic>{};
    final playmateData = snapshots[1].data() ?? <String, dynamic>{};
    // Prefer the current playmate profile fields (shop name and avatar) while
    // retaining user fields that are not duplicated in the playmate document.
    final data = <String, dynamic>{...userData, ...playmateData};

    final imageValue = data['profileImage'];
    String? imagePath;
    if (imageValue is Map) {
      imagePath = imageValue['path']?.toString().trim();
    } else if (imageValue is String && imageValue.startsWith('http')) {
      try {
        imagePath = FirebaseStorage.instance.refFromURL(imageValue).fullPath;
      } on FirebaseException {
        // Leave non-Firebase image URLs as they are.
      }
    }
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        final url = await FirebaseStorage.instance
            .ref(imagePath)
            .getDownloadURL();
        data['profileImage'] = imageValue is Map
            ? {...imageValue, 'url': url}
            : url;
      } on FirebaseException catch (error) {
        debugPrint(
          'Could not refresh profile image for $followerId: ${error.code}',
        );
      }
    }
    return data;
  }

  Widget _connectionTile(
    Map<String, dynamic> data, {
    required String title,
    required String targetUserId,
    String? subtitle,
    VoidCallback? onTap,
    required bool isDark,
    required Color primaryText,
    required Color mutedText,
  }) {
    String nonEmptyValue(Iterable<Object?> candidates) {
      for (final candidate in candidates) {
        final value = candidate?.toString().trim();
        if (value != null && value.isNotEmpty) return value;
      }
      return title;
    }

    final name = nonEmptyValue([
      data['shopName'],
      data['userName'],
      data['name'],
      data['displayName'],
    ]);
    final profileImage = data['profileImage'];
    final image = profileImage is Map
        ? profileImage['url']?.toString() ?? ''
        : profileImage?.toString() ?? '';
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: _connectionAvatar(image: image, isDark: isDark),
      title: Text(
        name,
        style: TextStyle(fontWeight: FontWeight.w600, color: primaryText),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: TextStyle(color: mutedText)),
      onTap: onTap,
      trailing: _followButton(
        targetUserId: targetUserId,
        name: name,
        image: image,
        isDark: isDark,
      ),
    );
  }

  Widget _connectionAvatar({required String image, required bool isDark}) {
    final backgroundColor = isDark
        ? const Color(0xFF29263A)
        : const Color(0xFFF0EAFF);
    Widget fallback() => CircleAvatar(
      backgroundColor: backgroundColor,
      child: const Icon(Icons.person, color: Color(0xFF7040FF)),
    );

    if (image.isEmpty) return fallback();
    return CachedNetworkImage(
      imageUrl: image,
      imageBuilder: (context, provider) => CircleAvatar(
        backgroundColor: backgroundColor,
        backgroundImage: provider,
      ),
      placeholder: (context, url) => fallback(),
      errorWidget: (context, url, error) => fallback(),
    );
  }

  Widget _followButton({
    required String targetUserId,
    required String name,
    required String image,
    required bool isDark,
  }) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || currentUser.uid == targetUserId) {
      return const SizedBox.shrink();
    }
    final followRef = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('following')
        .doc(targetUserId);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: followRef.snapshots(),
      builder: (context, snapshot) {
        final isFollowing = snapshot.data?.exists ?? false;
        return SizedBox(
          height: 34,
          child: isFollowing
              ? OutlinedButton(
                  onPressed: () => followRef.delete(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? const Color(0xFFD3C7FF)
                        : const Color(0xFF6047FF),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF65578D)
                          : const Color(0xFFDED5FF),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text(
                    'Following',
                    style: TextStyle(fontSize: 12),
                  ),
                )
              : FilledButton(
                  onPressed: () => followRef.set({
                    'userId': targetUserId,
                    'userName': name,
                    'profileImage': image,
                    'followedAt': FieldValue.serverTimestamp(),
                  }),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7040FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Follow', style: TextStyle(fontSize: 12)),
                ),
        );
      },
    );
  }

  Future<void> _openPlaymate(BuildContext context, String playmateId) async {
    final firestore = FirebaseFirestore.instance;
    try {
      final playmateDoc = await firestore
          .collection('playmates')
          .doc(playmateId)
          .get();
      if (!context.mounted) return;
      if (!playmateDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This playmate profile is unavailable.'),
          ),
        );
        return;
      }
      final data = playmateDoc.data() ?? <String, dynamic>{};
      final serviceSnapshot = await firestore
          .collection('services')
          .where('playmateId', isEqualTo: playmateId)
          .get();
      if (!context.mounted) return;
      final services = serviceSnapshot.docs
          .where((service) => service.data()['isAvailable'] == true)
          .toList();
      final games = serviceSnapshot.docs
          .map((service) => service.data()['brand']?.toString().trim() ?? '')
          .where((game) => game.isNotEmpty)
          .toSet()
          .toList();
      final name = data['shopName']?.toString().trim().isNotEmpty == true
          ? data['shopName'].toString().trim()
          : data['userName']?.toString().trim().isNotEmpty == true
          ? data['userName'].toString().trim()
          : 'Playmate';
      final rawImage = data['profileImage'];
      final avatar = rawImage is Map
          ? rawImage['url']?.toString() ?? ''
          : rawImage?.toString() ?? '';
      final rawCover = data['backgroundImage'];
      final cover = rawCover is Map
          ? rawCover['url']?.toString()
          : rawCover?.toString();
      final average =
          double.tryParse(data['ratingAverage']?.toString() ?? '') ?? 0;
      final reviewCount =
          int.tryParse(data['reviewCount']?.toString() ?? '') ?? 0;
      final firstService = services.isEmpty ? null : services.first.data();
      final rawPrice = firstService?['minPrice'] ?? firstService?['price'];
      final numericPrice = num.tryParse(rawPrice?.toString() ?? '');
      final price = numericPrice == null
          ? 'No service yet'
          : 'RM ${numericPrice == numericPrice.roundToDouble() ? numericPrice.toStringAsFixed(0) : numericPrice.toStringAsFixed(2)}/hr';
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlaymateDetailPage(
            playmateId: playmateId,
            name: name,
            image: avatar,
            game: games.isEmpty ? 'No game added' : games.first,
            games: games,
            rating: '${average.toStringAsFixed(1)} ($reviewCount)',
            price: price,
            about: data['shopDescription']?.toString(),
            coverImageUrl: cover,
            avatarImageUrl: avatar,
            services: services,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open playmate profile: $error')),
      );
    }
  }
}
