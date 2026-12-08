import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class PlaymateSystemSettingPage extends StatefulWidget {
  const PlaymateSystemSettingPage({super.key});

  @override
  State<PlaymateSystemSettingPage> createState() =>
      _PlaymateSystemSettingPageState();
}

class _PlaymateSystemSettingPageState extends State<PlaymateSystemSettingPage> {
  static const _ink = Color(0xFF15192B);
  static const _purple = Color(0xFF7040FF);
  static const _blue = Color(0xFF218BF3);

  PermissionStatus locationStatus = PermissionStatus.denied;

  PermissionStatus microphoneStatus = PermissionStatus.denied;

  PermissionStatus photoStatus = PermissionStatus.denied;

  PermissionStatus cameraStatus = PermissionStatus.denied;

  PermissionStatus notificationStatus = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final location = await Permission.location.status;

    final microphone = await Permission.microphone.status;

    final photos = await Permission.photos.status;

    final camera = await Permission.camera.status;

    final notifications = await Permission.notification.status;

    if (!mounted) return;

    setState(() {
      locationStatus = location;
      microphoneStatus = microphone;
      photoStatus = photos;
      cameraStatus = camera;
      notificationStatus = notifications;
    });
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();

    if (!mounted) return;

    setState(() {
      if (permission == Permission.location) {
        locationStatus = status;
      } else if (permission == Permission.microphone) {
        microphoneStatus = status;
      } else if (permission == Permission.photos) {
        photoStatus = status;
      } else if (permission == Permission.camera) {
        cameraStatus = status;
      } else if (permission == Permission.notification) {
        notificationStatus = status;
      }
    });
  }

  String _permissionText(PermissionStatus status) {
    if (status.isGranted) {
      return 'Allow';
    }

    if (status.isLimited) {
      return 'Limited';
    }

    if (status.isPermanentlyDenied) {
      return 'Go to Settings';
    }

    if (status.isDenied) {
      return "Don't Allow";
    }

    return 'Not Set';
  }

  Color _permissionColor(PermissionStatus status) {
    if (status.isGranted) {
      return Colors.green;
    }

    if (status.isLimited) {
      return Colors.orange;
    }

    return _purple;
  }

  Future<void> _handlePermission(
    Permission permission,
    PermissionStatus status,
  ) async {
    // permanent denied go to open setting
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    await _requestPermission(permission);

    PermissionStatus newStatus = status;

    if (permission == Permission.location) {
      newStatus = await Permission.location.status;
    } else if (permission == Permission.microphone) {
      newStatus = await Permission.microphone.status;
    } else if (permission == Permission.photos) {
      newStatus = await Permission.photos.status;
    } else if (permission == Permission.camera) {
      newStatus = await Permission.camera.status;
    } else if (permission == Permission.notification) {
      newStatus = await Permission.notification.status;
    }

    if (newStatus.isPermanentlyDenied && mounted) {
      await openAppSettings();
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
    final dividerColor = isDark
        ? const Color(0xFF39384E)
        : const Color(0xFFEDEDF4);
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
          'System Settings',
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
          child: Divider(height: 1, color: dividerColor),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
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
              child: Column(
                children: [
                  _permissionTile(
                    icon: Icons.location_on_outlined,
                    title: 'Location',
                    status: locationStatus,
                    permission: Permission.location,
                  ),
                  _divider(isDark),
                  _permissionTile(
                    icon: Icons.mic_none_outlined,
                    title: 'Microphone',
                    status: microphoneStatus,
                    permission: Permission.microphone,
                  ),
                  _divider(isDark),
                  _permissionTile(
                    icon: Icons.photo_outlined,
                    title: 'Photos',
                    status: photoStatus,
                    permission: Permission.photos,
                  ),
                  _divider(isDark),
                  _permissionTile(
                    icon: Icons.camera_alt_outlined,
                    title: 'Camera',
                    status: cameraStatus,
                    permission: Permission.camera,
                  ),
                  _divider(isDark),
                  _permissionTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    status: notificationStatus,
                    permission: Permission.notification,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required PermissionStatus status,
    required Permission permission,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handlePermission(permission, status),
        splashColor: _purple.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isDark ? const Color(0xFFAA8AFF) : _purple,
                  size: 21,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isDark ? const Color(0xFFF4F2FF) : _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  _permissionText(status),
                  style: TextStyle(
                    color: status.isGranted
                        ? const Color(0xFF10B981)
                        : (isDark
                              ? const Color(0xFFB99AFF)
                              : _permissionColor(status)),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? const Color(0xFF71AFFF) : _blue,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _divider(bool isDark) => Divider(
    height: 1,
    indent: 48,
    endIndent: 14,
    color: isDark ? const Color(0xFF39384E) : const Color(0xFFF0F0F6),
  );
}
