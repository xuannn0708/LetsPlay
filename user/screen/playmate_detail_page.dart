import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/playmate_booking_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/chat_room_page.dart';

const _ink = Color(0xFF15192B);
const _muted = Color(0xFF8389A2);
const _purple = Color(0xFF702EFF);
const _blue = Color(0xFF078DF4);
const playmateDefaultAbout =
    "Professional player with 5+ years experience. Friendly and patient, suitable for all skill levels. Let's rank up together!";

class PlaymateDetailPage extends StatefulWidget {
  final String name;
  final String? playmateId;
  final String image;
  final String game;
  final List<String> games;
  final String rating;
  final String price;
  final bool ownerMode;
  final String? about;
  final String? coverImageUrl;
  final String? avatarImageUrl;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> services;
  final String? currentRank;
  final String? rankStars;
  final String? winRate;
  final String? matches;
  final VoidCallback? onEditName;
  final VoidCallback? onChangeCoverImage;
  final VoidCallback? onChangeAvatarImage;
  final VoidCallback? onEditAbout;
  final VoidCallback? onEditGames;
  final VoidCallback? onEditRank;
  final VoidCallback? onAddService;
  final ValueChanged<QueryDocumentSnapshot<Map<String, dynamic>>>?
  onEditService;

  const PlaymateDetailPage({
    super.key,
    required this.name,
    this.playmateId,
    required this.image,
    required this.game,
    this.games = const [],
    required this.rating,
    required this.price,
    this.ownerMode = false,
    this.about,
    this.coverImageUrl,
    this.avatarImageUrl,
    this.services = const [],
    this.currentRank,
    this.rankStars,
    this.winRate,
    this.matches,
    this.onEditName,
    this.onChangeCoverImage,
    this.onChangeAvatarImage,
    this.onEditAbout,
    this.onEditGames,
    this.onEditRank,
    this.onAddService,
    this.onEditService,
  });

  @override
  State<PlaymateDetailPage> createState() => _PlaymateDetailPageState();
}

class _PlaymateDetailPageState extends State<PlaymateDetailPage> {
  bool _showReviews = false;
  bool _isFavorite = false;
  late String _selectedGame = widget.game;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    final playmateId = widget.playmateId;
    if (user == null || playmateId == null) return;
    final favorite = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(playmateId)
        .get();
    if (mounted) setState(() => _isFavorite = favorite.exists);
  }

  Future<void> _toggleFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    final playmateId = widget.playmateId;
    if (user == null || playmateId == null) return;
    final reference = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(playmateId);
    final nextValue = !_isFavorite;
    setState(() => _isFavorite = nextValue);
    try {
      if (nextValue) {
        await reference.set({
          'userId': playmateId,
          'userName': widget.name,
          'profileImage': widget.avatarImageUrl ?? widget.image,
          'favoritedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await reference.delete();
      }
    } catch (_) {
      if (mounted) setState(() => _isFavorite = !nextValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF15141D) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _profileHeader()),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                    sliver: SliverList.list(
                      children: [
                        _aboutReviewsSwitch(),
                        const SizedBox(height: 18),
                        if (_showReviews) ...[
                          _reviewsContent(),
                        ] else ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.about == null ||
                                          widget.about!.trim().isEmpty
                                      ? playmateDefaultAbout
                                      : widget.about!.trim(),
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFFB8B6CC)
                                        : _muted,
                                    fontSize: 14,
                                    height: 1.48,
                                  ),
                                ),
                              ),
                              if (widget.ownerMode) ...[
                                const SizedBox(width: 8),
                                _editIconButton(widget.onEditAbout),
                              ],
                            ],
                          ),
                          Divider(
                            color: isDark
                                ? const Color(0xFF39384E)
                                : const Color(0xFFEDEDF3),
                            height: 1,
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Games',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFF4F2FF)
                                      : _ink,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (!widget.ownerMode)
                                TextButton(
                                  onPressed: () {},
                                  child: const Row(
                                    children: [
                                      Text('See All'),
                                      Icon(Icons.chevron_right),
                                    ],
                                  ),
                                ),
                              if (widget.ownerMode)
                                _editIconButton(widget.onEditGames),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 44,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: _gameNames.map(_gameChip).toList(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _gameBanner(),
                          const SizedBox(height: 18),
                          _servicesSection(),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Text(
                                'Current Rank',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFF4F2FF)
                                      : _ink,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (widget.ownerMode) ...[
                                const SizedBox(width: 10),
                                _editIconButton(widget.onEditRank),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          _rankCard(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!widget.ownerMode) _bottomActions(),
            if (!widget.ownerMode) _bottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _profileHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 394,
      child: Stack(
        children: [
          Positioned(
            top: 47,
            left: 17,
            right: 17,
            height: 246,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: _coverImage(widget.coverImageUrl),
            ),
          ),
          Positioned(
            top: 2,
            left: 20,
            right: 20,
            child: SizedBox(
              height: 42,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'Playmate Profile',
                    style: TextStyle(
                      color: isDark ? const Color(0xFFF4F2FF) : _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _headerButton(
                      Icons.arrow_back_ios_new_rounded,
                      () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 62,
            right: 31,
            child: _imageButton(
              widget.ownerMode
                  ? Icons.edit_outlined
                  : (_isFavorite ? Icons.favorite : Icons.favorite_border),
              widget.ownerMode
                  ? (widget.onChangeCoverImage ?? () {})
                  : _toggleFavorite,
            ),
          ),
          if (widget.services.isNotEmpty)
            Positioned(
              right: 31,
              top: 255,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .72),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Color(0xFF00D78A), size: 12),
                    SizedBox(width: 7),
                    Text(
                      'Available',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 23,
            top: 262,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 105,
                  height: 105,
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(child: _avatarImage(widget.avatarImageUrl)),
                ),
                Positioned(
                  right: -1,
                  bottom: 3,
                  child: Container(
                    width: 21,
                    height: 21,
                    decoration: BoxDecoration(
                      color: const Color(0xFF14D884),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
                if (widget.ownerMode)
                  Positioned(
                    left: 1,
                    bottom: 2,
                    child: _avatarImageButton(
                      widget.onChangeAvatarImage ?? () {},
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 134,
            top: 314,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? const Color(0xFFF4F2FF) : _ink,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    const Icon(Icons.verified, color: _purple, size: 21),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB91E),
                      size: 19,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        widget.rating.replaceAllMapped(
                          RegExp(r'\(([^)]*)\)'),
                          (match) => '(${match[1]} reviews)',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? const Color(0xFFB8B6CC) : _muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        '|',
                        style: TextStyle(color: Color(0xFFD2D5E0)),
                      ),
                    ),
                    if (widget.ownerMode && widget.price == 'Add a service')
                      TextButton(
                        onPressed: widget.onEditName,
                        style: TextButton.styleFrom(
                          foregroundColor: _purple,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        child: const Text('Edit Name'),
                      )
                    else
                      Text(
                        widget.price,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: _purple,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutReviewsSwitch() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242333) : const Color(0xFFF0F0F7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _switchTab(
            'About',
            !_showReviews,
            () => setState(() => _showReviews = false),
          ),
          _switchTab(
            'Reviews ($_reviewCount)',
            _showReviews,
            () => setState(() => _showReviews = true),
          ),
        ],
      ),
    );
  }

  int get _reviewCount {
    final match = RegExp(r'\((\d+)').firstMatch(widget.rating);
    return match == null ? 0 : int.tryParse(match.group(1)!) ?? 0;
  }

  Widget _reviewsContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reviewInk = isDark ? const Color(0xFFF4F2FF) : _ink;
    final reviewMuted = isDark ? const Color(0xFFB8B6CC) : _muted;
    final playmateId = widget.playmateId;
    if (playmateId == null || playmateId.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text('No reviews yet.', style: TextStyle(color: reviewMuted)),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .where('playmateId', isEqualTo: playmateId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Could not load reviews.',
              style: TextStyle(color: reviewMuted),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final reviews = snapshot.data!.docs.toList()
          ..sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];
            final aMillis = aDate is Timestamp
                ? aDate.millisecondsSinceEpoch
                : 0;
            final bMillis = bDate is Timestamp
                ? bDate.millisecondsSinceEpoch
                : 0;
            return bMillis.compareTo(aMillis);
          });
        if (reviews.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No reviews yet.',
              style: TextStyle(color: reviewMuted),
            ),
          );
        }
        return Column(
          children: reviews.map((document) {
            final review = document.data();
            final stars = (review['rating'] as num?)?.toInt() ?? 0;
            final name = review['customerName']?.toString().trim();
            final comment = review['review']?.toString().trim() ?? '';
            final createdAt = review['createdAt'];
            final date = createdAt is Timestamp
                ? '${createdAt.toDate().day}/${createdAt.toDate().month}/${createdAt.toDate().year}'
                : '';
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF202131)
                    : const Color(0xFFF8F7FC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF39384E)
                      : const Color(0xFFE9E7F2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name == null || name.isEmpty ? 'Customer' : name,
                          style: TextStyle(
                            color: reviewInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        date,
                        style: TextStyle(color: reviewMuted, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        Icons.star_rounded,
                        size: 17,
                        color: index < stars
                            ? const Color(0xFFFFB21A)
                            : (isDark
                                  ? const Color(0xFF555367)
                                  : const Color(0xFFD9D9E2)),
                      ),
                    ),
                  ),
                  if (comment.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      comment,
                      style: TextStyle(color: reviewMuted, height: 1.4),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  List<String> get _gameNames {
    if (widget.games.isNotEmpty) return widget.games;
    final games = widget.services
        .map((service) => service.data()['brand']?.toString().trim() ?? '')
        .where((game) => game.isNotEmpty)
        .toSet()
        .toList();
    return games.isEmpty ? [widget.game] : games;
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>>
  get _servicesForSelectedGame => widget.services
      .where(
        (service) =>
            service.data()['brand']?.toString().trim() == _selectedGame,
      )
      .toList();

  Widget _servicesSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Services',
              style: TextStyle(
                color: isDark ? const Color(0xFFF4F2FF) : _ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (widget.ownerMode)
              TextButton.icon(
                onPressed: widget.onAddService,
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Add Service'),
                style: TextButton.styleFrom(foregroundColor: _purple),
              ),
          ],
        ),
        if (_servicesForSelectedGame.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF202131) : const Color(0xFFF7F7FB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF39384E)
                    : const Color(0xFFEDEDF3),
              ),
            ),
            child: Text(
              widget.services.isEmpty && widget.ownerMode
                  ? 'Turn on a service to show it on your customer profile.'
                  : 'No services available for $_selectedGame yet.',
              style: TextStyle(
                color: isDark ? const Color(0xFFB8B6CC) : _muted,
                fontSize: 13,
              ),
            ),
          )
        else
          ..._servicesForSelectedGame.map(_serviceCard),
      ],
    );
  }

  Widget _serviceCard(QueryDocumentSnapshot<Map<String, dynamic>> service) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = service.data();
    final title = data['name']?.toString() ?? 'Service';
    final game = data['brand']?.toString() ?? widget.game;
    final priceValue = data['minPrice'] ?? data['price'];
    final price = priceValue is num ? priceValue.toStringAsFixed(0) : '?';
    final images = data['images'];
    final imageValue =
        data['coverImage']?.toString() ??
        (images is List && images.isNotEmpty ? images.first.toString() : null);
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202131) : Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: isDark ? const Color(0xFF39384E) : const Color(0xFFEDEDF3),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 54,
              height: 54,
              child: imageValue == null || imageValue.isEmpty
                  ? Container(
                      color: isDark
                          ? const Color(0xFF39324F)
                          : const Color(0xFFF0ECFF),
                      child: const Icon(Icons.videogame_asset, color: _purple),
                    )
                  : CachedNetworkImage(
                      imageUrl: imageValue,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => Container(
                        color: isDark
                            ? const Color(0xFF39324F)
                            : const Color(0xFFF0ECFF),
                        child: const Icon(
                          Icons.videogame_asset,
                          color: _purple,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFF4F2FF) : _ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  game,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB8B6CC) : _muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'RM $price/hr',
            style: const TextStyle(
              color: _purple,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          if (widget.ownerMode)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => widget.onEditService?.call(service),
              icon: const Icon(Icons.edit_outlined, color: _purple, size: 20),
            ),
        ],
      ),
    );
  }

  Widget _editIconButton(VoidCallback? onPressed) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF2A293A) : const Color(0xFFF0F0F7),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            Icons.edit_outlined,
            color: isDark ? const Color(0xFFE1DFEA) : _ink,
            size: 17,
          ),
        ),
      ),
    );
  }

  Widget _coverImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _defaultCover();
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: 1200,
      memCacheHeight: 900,
      errorWidget: (_, _, _) => _defaultCover(),
    );
  }

  Widget _defaultCover() => Container(
    color: const Color(0xFFF0EAFF),
    alignment: Alignment.center,
    child: const Icon(Icons.person_rounded, color: Color(0xFF7040FF), size: 70),
  );

  Widget _avatarImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _avatarFallback();
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: 320,
      memCacheHeight: 320,
      errorWidget: (_, _, _) => _avatarFallback(),
    );
  }

  Widget _avatarFallback() => _defaultAvatar();

  Widget _defaultAvatar() {
    return Container(
      color: const Color(0xFFF0EAFF),
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        color: Color(0xFF7040FF),
        size: 60,
      ),
    );
  }

  Widget _switchTab(String label, bool active, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: active
              ? const LinearGradient(colors: [_purple, _blue])
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? Colors.white
                : Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFB8B6CC)
                : _muted,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    ),
  );

  Widget _gameChip(String game) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = game == _selectedGame;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(game),
        selected: active,
        onSelected: (_) => setState(() => _selectedGame = game),
        selectedColor: _purple,
        backgroundColor: isDark ? const Color(0xFF202131) : Colors.white,
        labelStyle: TextStyle(
          color: active
              ? Colors.white
              : isDark
              ? const Color(0xFFE1DFEA)
              : _ink,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        side: BorderSide(
          color: active
              ? _purple
              : isDark
              ? const Color(0xFF39384E)
              : const Color(0xFFDADDEA),
        ),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
    );
  }

  Widget _gameBanner() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_selectedGame == 'No game added') {
      return Container(
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF29233D) : const Color(0xFFF0EAFF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'No games added yet',
          style: TextStyle(
            color: isDark ? const Color(0xFFB8B6CC) : _muted,
            fontSize: 13,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: double.infinity,
        height: 120,
        child: _selectedGame == 'Mobile Legends'
            ? Container(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  _gameBannerImage(_selectedGame),
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                  alignment: const Alignment(-0.25, 0),
                ),
              )
            : Image.asset(_gameBannerImage(_selectedGame), fit: BoxFit.cover),
      ),
    );
  }

  String _gameBannerImage(String game) => switch (game) {
    'Mobile Legends' => 'assets/games/mobilelegends_horizon.png',
    'Honor of Kings' => 'assets/games/honorofkings_horizon.png',
    'PUBG Mobile' => 'assets/games/pubg_horizon.png',
    'Valorant' => 'assets/games/valorant_horizon.png',
    _ => 'assets/games/deltaforce_horizon.png',
  };

  Widget _rankCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202131) : const Color(0xFFF3F2FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF39324F) : const Color(0xFFE8DFFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.workspace_premium,
              color: _purple,
              size: 34,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.currentRank ??
                      (widget.ownerMode
                          ? 'Add your current rank'
                          : 'Rank not added'),
                  style: TextStyle(
                    color: isDark ? const Color(0xFFF4F2FF) : _ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '* ${widget.rankStars ?? '0'} Stars',
                  style: TextStyle(
                    color: isDark ? const Color(0xFFB8B6CC) : _muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _RankMetric(title: 'Win Rate', value: widget.winRate ?? '--'),
          const SizedBox(width: 15),
          _RankMetric(title: 'Matches', value: widget.matches ?? '--'),
        ],
      ),
    );
  }

  Widget _bottomActions() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
    child: Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlaymateBookingPage(
                  playmateId: widget.playmateId ?? '',
                  name: widget.name,
                  image: widget.avatarImageUrl ?? widget.image,
                  game: widget.game,
                  price: widget.price,
                  services: widget.services,
                ),
              ),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text(
              'Book Now',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 9),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _purple,
              side: const BorderSide(color: _purple, width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: _openChat,
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: const Text(
              'Message',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bottomNavigation() =>
      NavigationBarPage(currentIndex: 0, onDestinationSelected: _selectTab);

  Widget _headerButton(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(
      icon,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFF4F2FF)
          : _ink,
      size: 22,
    ),
  );

  Widget _imageButton(IconData icon, VoidCallback onTap) => Material(
    color: Colors.black.withValues(alpha: .5),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, color: Colors.white, size: 25),
      ),
    ),
  );

  Widget _avatarImageButton(VoidCallback onTap) => Material(
    color: Colors.black.withValues(alpha: .58),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: const SizedBox(
        width: 25,
        height: 25,
        child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
      ),
    ),
  );

  void _showMessage(String action) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$action feature coming soon')));

  void _openChat() {
    final playmateId = widget.playmateId;
    if (playmateId == null || playmateId.isEmpty) {
      _showMessage('Chat');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ChatRoomPage(otherUserId: playmateId, otherUserName: widget.name),
      ),
    );
  }

  void _selectTab(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => UserPage(initialIndex: index)),
      (route) => route.isFirst,
    );
  }
}

class _RankMetric extends StatelessWidget {
  final String title;
  final String value;
  const _RankMetric({required this.title, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFB8B6CC)
              : _muted,
          fontSize: 10,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFFF4F2FF)
              : _ink,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
