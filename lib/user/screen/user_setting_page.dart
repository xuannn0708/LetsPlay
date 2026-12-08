import 'package:letsplay/playmate/screen/playmate_about_page.dart';
import 'package:letsplay/playmate/screen/playmate_display_page.dart';
import 'package:letsplay/playmate/screen/playmate_system_setting_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _settingsPurple = Color(0xFF7040FF);

class UserSettingPage extends StatefulWidget {
  const UserSettingPage({super.key});

  @override
  State<UserSettingPage> createState() => _UserSettingPageState();
}

class _UserSettingPageState extends State<UserSettingPage> {
  final itemss = const [
    {
      'icon': Icons.settings_rounded,
      'title': 'System Settings',
      'pages': PlaymateSystemSettingPage(),
    },
    {
      'icon': Icons.dark_mode_outlined,
      'title': 'Display',
      'pages': PlaymateDisplayPage(),
    },
    {
      'icon': Icons.info_outline_rounded,
      'title': 'About',
      'pages': PlaymateAboutPage(),
    },
  ];

  void goTo(Map<String, Object> data) {
    final page = data['pages'];
    Navigator.push(context, CupertinoPageRoute(builder: (_) => page as Widget));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageSurface = isDark ? colors.surface : Colors.white;
    final cardSurface = isDark ? colors.surfaceContainerLow : Colors.white;
    return Scaffold(
      backgroundColor: pageSurface,
      appBar: AppBar(
        backgroundColor: pageSurface,
        surfaceTintColor: pageSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: colors.onSurface),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 15, 12, 10),
              decoration: BoxDecoration(
                color: cardSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 3, bottom: 8),
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  for (final item in itemss) _settingRow(item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingRow(Map<String, Object> data) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => goTo(data),
        borderRadius: BorderRadius.circular(12),
        splashColor: _settingsPurple.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          child: Row(
            children: [
              Icon(data['icon'] as IconData, color: _settingsPurple, size: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  data['title'] as String,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.secondary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
