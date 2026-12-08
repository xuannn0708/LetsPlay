import 'package:letsplay/services/location.service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlaymateLocalNotification extends StatefulWidget {
  const PlaymateLocalNotification({super.key});

  @override
  State<PlaymateLocalNotification> createState() =>
      _PlaymateLocalNotificationState();
}

class _PlaymateLocalNotificationState extends State<PlaymateLocalNotification> {
  static const _ink = Color(0xFF15192B);
  static const _muted = Color(0xFF747B96);
  static const _purple = Color(0xFF7040FF);

  final LocationService _locationService = LocationService();
  bool _locationEnabled = false;
  bool _locationLoading = false;

  @override
  void initState() {
    super.initState();
    _restoreLocation();
  }

  Future<void> _restoreLocation() async {
    final enabled = await _locationService.getSavedLocationEnabled();
    if (!mounted) return;

    if (!enabled) {
      setState(() => _locationEnabled = false);
      return;
    }

    final started = await _locationService.restoreLocation();
    if (!mounted) return;
    setState(() => _locationEnabled = started);
  }

  Future<void> _toggleLocation(bool value) async {
    setState(() => _locationLoading = true);
    try {
      if (value) {
        final started = await _locationService.startLocationUpdates();
        if (!mounted) return;
        setState(() => _locationEnabled = started);
      } else {
        await _locationService.stopLocationUpdates();
        if (!mounted) return;
        setState(() => _locationEnabled = false);
      }
    } catch (error) {
      debugPrint('Location toggle error: $error');
      if (mounted) setState(() => _locationEnabled = false);
    } finally {
      if (mounted) setState(() => _locationLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF15141D)
        : const Color(0xFFFAFAFE);
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final ink = isDark ? const Color(0xFFF4F2FF) : _ink;
    final muted = isDark ? const Color(0xFFB8B6CC) : _muted;
    final divider = isDark ? const Color(0xFF39384E) : const Color(0xFFEDEDF4);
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
          'Notifications',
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
          child: Divider(height: 1, color: divider),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF38384D)
                      : const Color(0xFFE8E7F3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.16)
                        : const Color(0x0A15192B),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location Updates',
                          style: TextStyle(
                            color: ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _locationEnabled
                              ? 'Location updates are running.'
                              : 'Location updates are turned off.',
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoSwitch(
                    value: _locationEnabled,
                    activeTrackColor: _purple,
                  inactiveTrackColor: isDark
                      ? const Color(0xFF454257)
                      : const Color(0xFFD4D4D8),
                    onChanged: _locationLoading ? null : _toggleLocation,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
