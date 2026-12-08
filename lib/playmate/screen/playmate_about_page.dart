import 'dart:io';

import 'package:letsplay/components/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class PlaymateAboutPage extends StatefulWidget {
  const PlaymateAboutPage({super.key});

  @override
  State<PlaymateAboutPage> createState() => _PlaymateAboutPageState();
}

class _PlaymateAboutPageState extends State<PlaymateAboutPage> {
  bool _isClearingCache = false;

  Future<void> _clearCache() async {
    if (_isClearingCache) return;
    setState(() => _isClearingCache = true);

    try {
      final cacheDirectory = await getTemporaryDirectory();
      final cacheSize = await _getDirectorySize(cacheDirectory);

      if (await cacheDirectory.exists()) {
        await for (final entity in cacheDirectory.list(
          recursive: false,
          followLinks: false,
        )) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {
            // Ignore files that cannot be removed.
          }
        }
      }

      if (!mounted) return;
      final sizeText = _formatFileSize(cacheSize);
      Toast.showSuccess(
        cacheSize > 0
            ? 'Cache cleared successfully\n$sizeText cleared'
            : 'Cache is already empty',
        context,
        const Icon(Icons.done),
      );
    } catch (_) {
      if (!mounted) return;
      Toast.showSuccess(
        'Failed to clear cache',
        context,
        const Icon(Icons.error),
      );
    } finally {
      if (mounted) setState(() => _isClearingCache = false);
    }
  }

  Future<int> _getDirectorySize(Directory directory) async {
    var totalSize = 0;
    if (!await directory.exists()) return 0;

    await for (final entity in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File) {
        try {
          totalSize += await entity.length();
        } catch (_) {
          // Ignore files that cannot be accessed.
        }
      }
    }
    return totalSize;
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF15141D)
        : const Color(0xFFFAFAFE);
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final ink = isDark ? const Color(0xFFF4F2FF) : const Color(0xFF15192B);
    final muted = isDark ? const Color(0xFFB8B6CC) : const Color(0xFF747B96);
    final border = isDark ? const Color(0xFF38384D) : const Color(0xFFE8E7F3);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: ink),
        ),
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: surface,
        toolbarHeight: 62,
        title: Text(
          'About',
          style: TextStyle(
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: isDark ? const Color(0xFF39384E) : const Color(0xFFEDEDF4),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            Column(
              children: [
                Container(
                  width: 160,
                  height: 160,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.16)
                            : const Color(0x0A15192B),
                        blurRadius: 18,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/intro_icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'V1.0.1',
                  style: TextStyle(
                    color: muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 42),
            Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.16)
                        : const Color(0x0A15192B),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: _isClearingCache ? null : _clearCache,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_sweep_outlined,
                          color: isDark
                              ? const Color(0xFFAA8AFF)
                              : const Color(0xFF7040FF),
                          size: 21,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Clear Cache',
                            style: TextStyle(
                              color: ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (_isClearingCache)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark
                                  ? const Color(0xFFAA8AFF)
                                  : const Color(0xFF7040FF),
                            ),
                          )
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: isDark
                                ? const Color(0xFF71AFFF)
                                : const Color(0xFF218BF3),
                            size: 23,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
