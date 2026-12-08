part of 'user_home_page.dart';

class _PlaymateSearchPage extends StatefulWidget {
  const _PlaymateSearchPage({
    required this.profiles,
    this.gameFilter,
  });

  final List<_HomePlaymate> profiles;
  final String? gameFilter;

  @override
  State<_PlaymateSearchPage> createState() => _PlaymateSearchPageState();
}

class _PlaymateSearchPageState extends State<_PlaymateSearchPage> {
  final _controller = TextEditingController();
  final _liked = <String>{};
  String _query = '';

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _query.trim().toLowerCase();
    final results = widget.profiles.where((profile) {
      final matchesGame =
          widget.gameFilter == null ||
          profile.services.any(
            (service) =>
                service.data()['brand']?.toString().toLowerCase() ==
                widget.gameFilter!.toLowerCase(),
          );
      final matchesQuery =
          query.isEmpty ||
          profile.name.toLowerCase().contains(query) ||
          profile.game.toLowerCase().contains(query) ||
          profile.services.any(
            (service) =>
                service.data()['name']?.toString().toLowerCase().contains(
                  query,
                ) ==
                true,
          );
      return matchesGame && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF15141D) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF202131) : Colors.white,
        foregroundColor: isDark ? const Color(0xFFF4F2FF) : _ink,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.gameFilter == null
              ? 'Search Playmates'
              : '${widget.gameFilter} Playmates',
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F2FF) : _ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: widget.gameFilter == null
                      ? 'Search playmates'
                      : 'Search ${widget.gameFilter} playmates',
                  hintStyle: TextStyle(
                    color: isDark ? const Color(0xFFAAA8BE) : _muted,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: isDark ? const Color(0xFFAAA8BE) : _muted,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF242332)
                      : const Color(0xFFF1F0FA),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: _purple),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: _purple),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: _purple, width: 1.5),
                  ),
                ),
                style: TextStyle(
                  color: isDark ? const Color(0xFFF4F2FF) : _ink,
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'No playmates found.',
                        style: TextStyle(
                          color: isDark ? const Color(0xFFB8B6CC) : _muted,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 18),
                      itemCount: results.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 242,
                          ),
                      itemBuilder: (context, index) =>
                          _playmateCard(results[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playmateCard(_HomePlaymate profile) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPhoto = profile.avatarImageUrl?.isNotEmpty == true;
    final cover = profile.coverImageUrl?.isNotEmpty == true
        ? profile.coverImageUrl!
        : profile.avatarImageUrl;
    final hasServices = profile.services.isNotEmpty;

    return _playmateProfileContainer(
      context,
      profile,
      (context, openContainer) => GestureDetector(
      onTap: openContainer,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202131) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF39384E) : Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.18)
                  : const Color(0x100D1740),
              blurRadius: 14,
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
                    child: cover == null
                        ? Container(
                            color: isDark
                                ? const Color(0xFF30284A)
                                : const Color(0xFFF0EAFF),
                            child: const Icon(
                              Icons.person_rounded,
                              color: _purple,
                              size: 60,
                            ),
                          )
                        : CachedNetworkImage(
                            imageUrl: cover,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => Container(
                              color: isDark
                                  ? const Color(0xFF30284A)
                                  : const Color(0xFFF0EAFF),
                              child: const Icon(
                                Icons.person_rounded,
                                color: _purple,
                                size: 60,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _toggleFavorite(profile),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black38,
                          child: Icon(
                            _liked.contains(profile.id)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: _liked.contains(profile.id)
                                ? Colors.pinkAccent
                                : Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: hasServices
                            ? const Color(0xFF05845E)
                            : const Color(0xFF8A8FA3),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        hasServices ? '● Available' : '● No service',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: isDark
                        ? const Color(0xFF30284A)
                        : const Color(0xFFF0EAFF),
                    backgroundImage: hasPhoto
                        ? CachedNetworkImageProvider(profile.avatarImageUrl!)
                        : null,
                    child: hasPhoto
                        ? null
                        : const Icon(Icons.person, color: _purple, size: 18),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFF4F2FF) : _ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '⭐ ${profile.rating}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFB8B6CC) : _muted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '🎮 ${profile.game}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFFB8B6CC) : _muted,
                            fontSize: 10,
                          ),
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
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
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
}
