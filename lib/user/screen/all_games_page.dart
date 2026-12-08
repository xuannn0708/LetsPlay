part of 'user_home_page.dart';

class _AllGamesPage extends StatelessWidget {
  const _AllGamesPage({
    required this.games,
    required this.profiles,
  });

  final List<(String, String, Color)> games;
  final List<_HomePlaymate> profiles;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      foregroundColor: _ink,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'All Games',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    body: SafeArea(
      top: false,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
        itemCount: games.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          final game = games[index];
          return OpenContainer<void>(
            transitionDuration: const Duration(milliseconds: 500),
            closedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            openShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            closedColor: Colors.white,
            openColor: Colors.white,
            closedBuilder: (context, openContainer) => GestureDetector(
              onTap: openContainer,
              child: Container(
                decoration: BoxDecoration(
                  color: game.$3,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x160D1740),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(game.$2, fit: BoxFit.cover),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 7,
                        ),
                        color: Colors.white,
                        child: Text(
                          game.$1,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            openBuilder: (context, closeContainer) => _PlaymateSearchPage(
              profiles: profiles,
              gameFilter: game.$1,
            ),
          );
        },
      ),
    ),
  );
}
