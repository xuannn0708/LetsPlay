import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminApplicationsController with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminApplicationsController({required this.admin});
  Future<void> approveApplication(Map<String, dynamic> application) async {
    try {
      await adminService.approveApplication(application);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playmate application approved')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $error')));
    }
  }

  Future<void> rejectApplication(Map<String, dynamic> application) async {
    try {
      await adminService.rejectApplication(application);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playmate application rejected')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $error')));
    }
  }

  void showApplicationDetails(Map<String, dynamic> application) {
    final isDark = isDarkMode;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .88,
          ),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF202131) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? const Color(0xFF343549)
                    : const Color(0xFFEAE5FF),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDADCE4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Playmate application',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFF6F4FF)
                            : const Color(0xFF17192B),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  applicationAvatar(application, radius: 25),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          application['shopName']?.toString() ?? 'New shop',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFF6F4FF)
                                : const Color(0xFF17192B),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          application['userName']?.toString() ?? 'Applicant',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFB5B3C8)
                                : const Color(0xFF7D8497),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  applicationStatus(application['status']),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 5),
                  child: Column(
                    children: [
                      applicationDetailRow('Email', application['email']),
                      applicationDetailRow('Phone', application['phone']),
                      applicationDetailRow(
                        'Discord',
                        application['discord'] ?? application['shopAddress'],
                      ),
                      applicationDetailRow(
                        'Submitted',
                        formatApplicationDate(application['submittedAt']),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF292A3B)
                              : const Color(0xFFF7F6FB),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Description',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFB5B3C8)
                                    : const Color(0xFF747B8E),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              application['shopDescription']
                                          ?.toString()
                                          .trim()
                                          .isNotEmpty ==
                                      true
                                  ? application['shopDescription'].toString()
                                  : 'No description provided.',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFF6F4FF)
                                    : const Color(0xFF17192B),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (application['status']?.toString().toLowerCase() == 'pending')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          await rejectApplication(application);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE3455C),
                          side: const BorderSide(color: Color(0xFFF1C8CF)),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          await approveApplication(application);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7040FF),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Close'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String firstLetter(dynamic name) {
    final value = name?.toString().trim() ?? '';
    return value.isEmpty ? '?' : value[0].toUpperCase();
  }

  Widget applicationAvatar(
    Map<String, dynamic> application, {
    required double radius,
  }) => FutureBuilder<String?>(
    future: applicationImageUrl(application),
    builder: (context, snapshot) {
      final size = radius * 2;
      final imageUrl = snapshot.data;
      final fallback = Container(
        color: isDarkMode ? const Color(0xFF302642) : const Color(0xFFF0EAFE),
        alignment: Alignment.center,
        child: Text(
          firstLetter(application['shopName']),
          style: TextStyle(
            color: isDarkMode
                ? const Color(0xFFB29AFF)
                : const Color(0xFF7040FF),
            fontSize: radius * .78,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: imageUrl == null
              ? fallback
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => fallback,
                ),
        ),
      );
    },
  );

  Future<String?> applicationImageUrl(Map<String, dynamic> application) {
    String? parseUrl(dynamic raw) {
      final value = raw is Map ? raw['url']?.toString() : raw?.toString();
      return value != null && value.startsWith('http') ? value : null;
    }

    final embeddedUrl = parseUrl(application['profileImage']);
    if (embeddedUrl != null) return Future.value(embeddedUrl);

    final uid = application['uid']?.toString() ?? '';
    if (uid.isEmpty) return Future.value(null);
    return applicantImages.putIfAbsent(uid, () async {
      for (final collection in ['users', 'playmates']) {
        try {
          final profile = await firestore.collection(collection).doc(uid).get();
          final url = parseUrl(profile.data()?['profileImage']);
          if (url != null) return url;
        } catch (_) {
          // Try the other profile collection when one is not readable.
        }
      }
      return null;
    });
  }

  Widget applicationStatus(dynamic rawStatus) {
    final status = rawStatus?.toString() ?? 'pending';
    final pending = status.toLowerCase() == 'pending';
    final color = pending
        ? (isDarkMode ? const Color(0xFFFFC65C) : const Color(0xFFD58A00))
        : (isDarkMode ? const Color(0xFF64D9A4) : const Color(0xFF159866));
    final background = pending
        ? (isDarkMode ? const Color(0xFF3D3320) : const Color(0xFFFFF3D9))
        : (isDarkMode ? const Color(0xFF173A2E) : const Color(0xFFE3F7EE));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.isEmpty
            ? 'Unknown'
            : '${status[0].toUpperCase()}${status.substring(1)}',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget applicationDetailRow(String label, dynamic value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: adminMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value?.toString().trim().isNotEmpty == true
                ? value.toString()
                : '—',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: adminInk,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  DateTime? applicationDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  String formatApplicationDate(dynamic value) {
    final date = applicationDate(value);
    if (date == null) return '—';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
