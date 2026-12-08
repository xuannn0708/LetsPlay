import 'package:letsplay/theme/theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class PlaymateDisplayPage extends StatefulWidget {
  const PlaymateDisplayPage({super.key});

  @override
  State<PlaymateDisplayPage> createState() => _PlaymateDisplayPageState();
}

class _PlaymateDisplayPageState extends State<PlaymateDisplayPage> {
  static const _purple = Color(0xFF7040FF);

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
        foregroundColor: colors.onSurface,
        surfaceTintColor: pageSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,
        systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: colors.onSurface),
        ),
        title: Text(
          'Display Settings',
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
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
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Change Display Mode',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<ThemeMode>(
                    value: context.watch<ThemeProvider>().themeMode,
                    dropdownColor: cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    iconEnabledColor: _purple,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<ThemeProvider>().setThemeMode(mode);
                      }
                    },
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light Mode'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark Mode'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
