part of 'playmate_me_page.dart';

class _PlaymateSettingsPage extends StatelessWidget {
  const _PlaymateSettingsPage();

  static const _destinations = <(String, IconData, Widget)>[
    ('System Settings', Icons.settings_outlined, PlaymateSystemSettingPage()),
    ('Display', Icons.dark_mode_outlined, PlaymateDisplayPage()),
    ('About', Icons.info_outline_rounded, PlaymateAboutPage()),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    appBar: AppBar(
      title: const Text('Settings'),
      centerTitle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
    body: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _destinations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 2),
      itemBuilder: (context, index) {
        final item = _destinations[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 6),
          leading: Icon(item.$2, color: const Color(0xFF6047FF)),
          title: Text(item.$1),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => item.$3),
          ),
        );
      },
    ),
  );
}
