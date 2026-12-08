import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/user/screen/playmate_detail_page.dart';

part 'all_games_page.dart';
part 'playmate_search_page.dart';

const _ink = Color(0xFF111936);
const _muted = Color(0xFF858BA9);
const _purple = Color(0xFF6827FF);

class UhomePage extends StatefulWidget {
  const UhomePage({super.key});

  @override
  State<UhomePage> createState() => _UhomePageState();
}

class _UhomePageState extends State<UhomePage> {
  final _liked = <String>{};
  final _billboardController = PageController(viewportFraction: 0.97);
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _playmatesStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _servicesStream;
  int _billboardPage = 0;

  @override
  void initState() {
    super.initState();
    final firestore = FirebaseFirestore.instance;
    _playmatesStream = firestore
        .collection('playmates')
        .where('status', isEqualTo: 'approved')
        .snapshots();
    _servicesStream = firestore.collection('services').snapshots();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final docs = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .get();
    if (!mounted) return;
    setState(() => _liked.addAll(docs.docs.map((doc) => doc.id)));
  }

  Future<void> _toggleFavorite(_HomePlaymate profile) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final reference = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(profile.id);
    final wasLiked = _liked.contains(profile.id);
    setState(
      () => wasLiked ? _liked.remove(profile.id) : _liked.add(profile.id),
    );
    try {
      if (wasLiked) {
        await reference.delete();
      } else {
        await reference.set({
          'userId': profile.id,
          'userName': profile.name,
          'profileImage': profile.avatarImageUrl,
          'favoritedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => wasLiked ? _liked.add(profile.id) : _liked.remove(profile.id),
        );
      }
    }
  }

  final _games = const [
    ('Mobile Legends', 'assets/games/mobilelegend.png', Color(0xFFFFD7B8)),
    ('Valorant', 'assets/games/valorant.png', Color(0xFF171D2A)),
    ('PUBG Mobile', 'assets/games/pubg.png', Color(0xFF9BC9E5)),
    ('Honor of Kings', 'assets/games/honorofkings.png', Color(0xFFEAD5B6)),
    ('Delta Force', 'assets/games/deltaforce.png', Color(0xFFDAB4E8)),
  ];

  @override
  void dispose() {
    _billboardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? const Color(0xFFF5F3FF) : _ink;
    final searchFill = isDark
        ? const Color(0xFF20202B)
        : const Color(0xFFF1F0FA);
    final searchBorder = isDark ? const Color(0xFF38384A) : Colors.transparent;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _playmatesStream,
      builder: (context, playmatesSnapshot) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _servicesStream,
          builder: (context, servicesSnapshot) {
            final profiles = _buildPlaymateProfiles(
              playmatesSnapshot.data?.docs ?? const [],
              servicesSnapshot.data?.docs ?? const [],
            );
            return _homeContent(
              isDark: isDark,
              headingColor: headingColor,
              searchFill: searchFill,
              searchBorder: searchBorder,
              profiles: profiles,
              isLoading:
                  playmatesSnapshot.connectionState == ConnectionState.waiting,
              hasError: playmatesSnapshot.hasError,
            );
          },
        );
      },
    );
  }

  Widget _homeContent({
    required bool isDark,
    required Color headingColor,
    required Color searchFill,
    required Color searchBorder,
    required List<_HomePlaymate> profiles,
    required bool isLoading,
    required bool hasError,
  }) {
    final visibleProfiles = profiles;

    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
          children: [
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 32,
                  height: 1.06,
                  fontWeight: FontWeight.w800,
                  color: headingColor,
                  letterSpacing: -1.0,
                ),
                children: [
                  const TextSpan(text: 'Find '),
                  TextSpan(
                    text: 'Playmates.',
                    style: TextStyle(
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [_purple, Color(0xFF218BF3)],
                        ).createShader(const Rect.fromLTWH(0, 0, 200, 40)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            OpenContainer<void>(
              transitionDuration: const Duration(milliseconds: 500),
              closedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              openShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              closedColor: searchFill,
              openColor: Theme.of(context).colorScheme.surface,
              closedBuilder: (context, openContainer) => Material(
                color: Colors.transparent,
                child: TextField(
                  readOnly: true,
                  onTap: openContainer,
                  decoration: InputDecoration(
                    hintText: 'Search playmates',
                    hintStyle: TextStyle(
                      color: isDark ? const Color(0xFFAAA8BE) : _muted,
                      fontSize: 15,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? const Color(0xFFAAA8BE) : _muted,
                      size: 26,
                    ),
                    filled: true,
                    fillColor: searchFill,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: searchBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: searchBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF8A62FF)
                            : const Color(0xFF218BF3),
                      ),
                    ),
                  ),
                  style: TextStyle(color: headingColor, fontSize: 15),
                ),
              ),
              openBuilder: (context, closeContainer) => _PlaymateSearchPage(
                profiles: profiles,
              ),
            ),
            const SizedBox(height: 26),
            _recommendedPlaymates(
              visibleProfiles,
              isLoading: isLoading,
              isSearching: false,
              hasError: hasError,
            ),
            const SizedBox(height: 17),
            _sectionTitle(
              'Popular Games',
              onSeeAll: () => _openAllGames(profiles),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _games.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final game = _games[index];
                  return OpenContainer<void>(
                    transitionDuration: const Duration(milliseconds: 500),
                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    openShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    closedColor: Theme.of(context).colorScheme.surface,
                    openColor: Theme.of(context).colorScheme.surface,
                    closedBuilder: (context, openContainer) => GestureDetector(
                      onTap: openContainer,
                      child: SizedBox(
                        width: 91,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: SizedBox(
                                width: 88,
                                height: 78,
                                child: Image.asset(game.$2, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              game.$1,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    openBuilder: (context, closeContainer) =>
                        _PlaymateSearchPage(
                          profiles: profiles,
                          gameFilter: game.$1,
                        ),
                  );
                },
              ),
            ),
            const SizedBox(height: 17),
            _playmateGrid(
              visibleProfiles,
              isLoading: isLoading,
              isSearching: false,
              hasError: hasError,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {required VoidCallback onSeeAll}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -.4,
        ),
      ),
      TextButton(
        onPressed: onSeeAll,
        style: TextButton.styleFrom(
          foregroundColor: _purple,
          padding: EdgeInsets.zero,
        ),
        child: const Row(
          children: [
            Text('See All', style: TextStyle(fontSize: 14)),
            Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    ],
  );

  Widget _recommendedPlaymates(
    List<_HomePlaymate> profiles, {
    required bool isLoading,
    required bool isSearching,
    required bool hasError,
  }) {
    final recommendedProfiles = profiles.take(4).toList();
    final currentPage = recommendedProfiles.isEmpty
        ? 0
        : _billboardPage.clamp(0, recommendedProfiles.length - 1).toInt();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended Playmates',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFF5F3FF)
                : _ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 11),
        if (recommendedProfiles.isEmpty)
          Container(
            height: 210,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EAFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasError
                  ? 'Could not load playmates. Try again later.'
                  : isLoading
                  ? 'Loading approved playmates...'
                  : isSearching
                  ? 'No playmates match your search.'
                  : 'No approved playmates yet. Check back soon!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
          )
        else
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: _billboardController,
              itemCount: recommendedProfiles.length,
              onPageChanged: (page) => setState(() => _billboardPage = page),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _playmateBillboard(recommendedProfiles[index], index),
              ),
            ),
          ),
        if (recommendedProfiles.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              recommendedProfiles.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: currentPage == index ? 9 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: currentPage == index
                      ? Colors.black
                      : const Color(0xFFD2D2D2),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _playmateBillboard(_HomePlaymate profile, int index) {
    final copy = [
      (
        'Find your next duo',
        'Play together with someone who shares your favorite game.',
      ),
      (
        'Meet your new team',
        'Good games get even better with the right teammates.',
      ),
      (
        'Ready for one more?',
        'Find a playmate and make your next match count.',
      ),
    ][index % 3];
    return _animatedPlaymateCard(
      profile,
      (context, openContainer) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: openContainer,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _coverPhoto(profile.coverImageUrl ?? profile.avatarImageUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 15, 15, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'RECOMMENDED FOR YOU',
                            style: TextStyle(
                              color: _purple,
                              fontWeight: FontWeight.w800,
                              fontSize: 9,
                              letterSpacing: .6,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          copy.$1,
                          maxLines: 2,
                          style: const TextStyle(
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 8),
                            ],
                            fontWeight: FontWeight.w800,
                            fontSize: 21,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          copy.$2,
                          maxLines: 2,
                          style: const TextStyle(
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 6),
                            ],
                            fontSize: 11,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            const Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                              shadows: [
                                Shadow(color: Colors.black54, blurRadius: 5),
                              ],
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              profile.game,
                              style: const TextStyle(
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 5),
                                ],
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipOval(
                            child: _playmatePhoto(profile.avatarImageUrl, 20),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            profile.name,
                            style: const TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _playmateGrid(
    List<_HomePlaymate> profiles, {
    required bool isLoading,
    required bool isSearching,
    required bool hasError,
  }) {
    if (profiles.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            hasError
                ? 'Could not load playmate profiles. Try again later.'
                : isLoading
                ? 'Loading playmate profiles...'
                : isSearching
                ? 'No playmates match your search.'
                : 'No approved playmate profiles to show yet.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: profiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 242,
      ),
      itemBuilder: (context, index) => _profileCard(profiles[index]),
    );
  }

  Widget _avatar(String? imageUrl, double size, {bool available = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF292A3B) : Colors.white,
            border: Border.all(
              color: isDark ? const Color(0xFF48465E) : const Color(0xFFE3DDFF),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x1A4E3BBF), blurRadius: 8),
            ],
          ),
          child: ClipOval(child: _playmatePhoto(imageUrl, size - 6)),
        ),
        if (available)
          Positioned(
            right: 0,
            bottom: 1,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF18CF6A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _playmatePhoto(String? imageUrl, double size) {
    if (imageUrl == null || imageUrl.trim().isEmpty) {
      return _defaultAvatar(size);
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      memCacheWidth: (size * 3).round(),
      memCacheHeight: (size * 3).round(),
      placeholder: (_, _) => _defaultAvatar(size),
      errorWidget: (_, _, _) => _defaultAvatar(size),
    );
  }

  Widget _coverPhoto(String? imageUrl) {
    if (imageUrl == null || imageUrl.trim().isEmpty) {
      return _defaultCoverPhoto();
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: 1200,
      memCacheHeight: 800,
      placeholder: (_, _) => _defaultCoverPhoto(),
      errorWidget: (_, _, _) => _defaultCoverPhoto(),
    );
  }

  Widget _defaultAvatar(double size) => Container(
    width: size,
    height: size,
    color: const Color(0xFFF0EAFF),
    alignment: Alignment.center,
    child: Icon(
      Icons.person_rounded,
      color: const Color(0xFF7040FF),
      size: size * 0.58,
    ),
  );

  Widget _defaultCoverPhoto() => Container(
    color: const Color(0xFFF0EAFF),
    alignment: Alignment.center,
    child: const Icon(Icons.person_rounded, color: Color(0xFF7040FF), size: 72),
  );

  List<_HomePlaymate> _buildPlaymateProfiles(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> playmateDocuments,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> productDocuments,
  ) {
    final availableProducts = productDocuments.where((product) {
      final data = product.data();
      return data['isAvailable'] == true;
    }).toList();

    final profiles = playmateDocuments.map((document) {
      final data = document.data();
      final uid = data['uid']?.toString() ?? document.id;
      final ownProducts = productDocuments
          .where((product) => product.data()['playmateId']?.toString() == uid)
          .toList();
      final games = ownProducts
          .map((product) => product.data()['brand']?.toString().trim() ?? '')
          .where((game) => game.isNotEmpty)
          .toSet()
          .toList();
      final services = availableProducts
          .where((product) => product.data()['playmateId']?.toString() == uid)
          .toList();
      services.sort(
        (first, second) =>
            _servicePrice(first).compareTo(_servicePrice(second)),
      );

      final rawName = data['shopName']?.toString().trim();
      final userName = data['userName']?.toString().trim();
      final name = rawName != null && rawName.isNotEmpty
          ? rawName
          : userName != null && userName.isNotEmpty
          ? userName
          : 'Playmate';
      final game = games.isNotEmpty
          ? games.first
          : services.isNotEmpty
          ? services.first.data()['brand']?.toString().trim()
          : null;
      final average =
          double.tryParse(data['ratingAverage']?.toString() ?? '') ?? 0;
      final reviewCount =
          int.tryParse(data['reviewCount']?.toString() ?? '') ?? 0;
      final price = services.isEmpty
          ? 'No service yet'
          : _formatPrice(_servicePrice(services.first));
      final description = data['shopDescription']?.toString().trim();

      return _HomePlaymate(
        id: uid,
        name: name,
        game: game != null && game.isNotEmpty ? game : 'No game added',
        games: games,
        rating: '${average.toStringAsFixed(1)} ($reviewCount)',
        price: price,
        avatarImageUrl: _imageUrl(data['profileImage']),
        coverImageUrl: _imageUrl(data['backgroundImage']),
        about: description == null || description.isEmpty
            ? playmateDefaultAbout
            : description,
        services: services,
        currentRank: data['currentRank']?.toString(),
        rankStars: data['rankStars']?.toString(),
        winRate: data['winRate']?.toString(),
        matches: data['matches']?.toString(),
      );
    }).toList();

    profiles.sort(
      (first, second) =>
          first.name.toLowerCase().compareTo(second.name.toLowerCase()),
    );
    return profiles;
  }

  num _servicePrice(QueryDocumentSnapshot<Map<String, dynamic>> service) {
    final data = service.data();
    final price = data['minPrice'] ?? data['price'];
    if (price is num) return price;
    return num.tryParse(price?.toString() ?? '') ?? double.maxFinite;
  }

  String _formatPrice(num price) {
    if (price == double.maxFinite) return 'See services';
    final amount = price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
    return 'RM $amount/hr';
  }

  String? _imageUrl(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value;
    if (value is Map) {
      final url = value['url']?.toString().trim();
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }

  Widget _profileCard(_HomePlaymate profile) {
    final liked = _liked.contains(profile.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF202131) : Colors.white;
    final textColor = isDark ? const Color(0xFFF4F2FF) : _ink;
    final mutedColor = isDark ? const Color(0xFFAAA8BE) : _muted;
    return _animatedPlaymateCard(
      profile,
      (context, openContainer) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: openContainer,
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: isDark
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x100D1740),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _coverPhoto(
                      profile.coverImageUrl ?? profile.avatarImageUrl,
                    ),
                  ),
                  if (profile.services.isNotEmpty)
                    Positioned(
                      left: 9,
                      bottom: 9,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD9008055),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.circle, size: 9, color: Colors.white),
                            SizedBox(width: 5),
                            Text(
                              'Available',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.black26,
                      shape: const CircleBorder(
                        side: BorderSide(color: Colors.white, width: 1.5),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _toggleFavorite(profile),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 9, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _avatar(
                        profile.avatarImageUrl,
                        39,
                        available: profile.services.isNotEmpty,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFFBE18),
                                  size: 17,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    profile.rating,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        profile.price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _purple,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const SizedBox(width: 47),
                      Icon(
                        Icons.sports_esports_rounded,
                        color: mutedColor,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          profile.game,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: mutedColor, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _openAllGames(List<_HomePlaymate> profiles) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AllGamesPage(
          games: _games,
          profiles: profiles,
        ),
      ),
    );
  }

  Widget _animatedPlaymateCard(
    _HomePlaymate profile,
    Widget Function(BuildContext, VoidCallback) cardBuilder,
  ) => _playmateProfileContainer(context, profile, cardBuilder);
}

Widget _playmateProfileContainer(
  BuildContext context,
  _HomePlaymate profile,
  Widget Function(BuildContext, VoidCallback) closedBuilder,
) {
  final surface = Theme.of(context).colorScheme.surface;
  return OpenContainer<void>(
    transitionDuration: const Duration(milliseconds: 500),
    closedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    openShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
    closedColor: surface,
    openColor: surface,
    closedBuilder: closedBuilder,
    openBuilder: (context, closeContainer) => _playmateDetailPage(profile),
  );
}

Widget _playmateDetailPage(_HomePlaymate profile) => PlaymateDetailPage(
  playmateId: profile.id,
  name: profile.name,
  image: 'assets/pm1.png',
  game: profile.game,
  games: profile.games,
  rating: profile.rating,
  price: profile.price,
  about: profile.about,
  coverImageUrl: profile.coverImageUrl,
  avatarImageUrl: profile.avatarImageUrl,
  services: profile.services,
  currentRank: profile.currentRank,
  rankStars: profile.rankStars,
  winRate: profile.winRate,
  matches: profile.matches,
);

class _HomePlaymate {
  const _HomePlaymate({
    required this.id,
    required this.name,
    required this.game,
    required this.games,
    required this.rating,
    required this.price,
    required this.avatarImageUrl,
    required this.coverImageUrl,
    required this.about,
    required this.services,
    required this.currentRank,
    required this.rankStars,
    required this.winRate,
    required this.matches,
  });

  final String id;
  final String name;
  final String game;
  final List<String> games;
  final String rating;
  final String price;
  final String? avatarImageUrl;
  final String? coverImageUrl;
  final String about;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> services;
  final String? currentRank;
  final String? rankStars;
  final String? winRate;
  final String? matches;
}
