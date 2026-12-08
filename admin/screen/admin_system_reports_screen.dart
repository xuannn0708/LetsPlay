import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';

class AdminSystemReportsScreen extends StatelessWidget
    with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminSystemReportsScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => systemReportsPage();

  Widget systemReportsPage() => Column(
    children: [
      AdminSharedWidgets.pageHeader('Report a Problem'),
      Expanded(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore.collection('systemReports').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return AdminSharedWidgets.emptyPanel('Could not load reports');
            }
            final reports = [...?snapshot.data?.docs]
              ..sort((a, b) {
                final aDate = a.data()['createdAt'];
                final bDate = b.data()['createdAt'];
                final aTime = aDate is Timestamp
                    ? aDate.toDate()
                    : DateTime(1970);
                final bTime = bDate is Timestamp
                    ? bDate.toDate()
                    : DateTime(1970);
                return bTime.compareTo(aTime);
              });
            if (reports.isEmpty) {
              return AdminSharedWidgets.emptyPanel('No system reports yet');
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final report = reports[index];
                final data = report.data();
                final done = data['status'] == 'done';
                final isDark = isDarkMode;
                return Material(
                  color: isDark ? const Color(0xFF202131) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () => reviewSystemReport(report),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF343549)
                              : const Color(0xFFEAE5FF),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isDark
                                ? const Color(0xFF302642)
                                : const Color(0xFFF0EAFF),
                            child: Icon(
                              data['category'] == 'Account recovery'
                                  ? Icons.manage_accounts_outlined
                                  : Icons.bug_report_outlined,
                              color: isDark
                                  ? const Color(0xFFB29AFF)
                                  : const Color(0xFF7040FF),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Problem',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFFF6F4FF)
                                        : const Color(0xFF19162E),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  data['reporterEmail']
                                              ?.toString()
                                              .isNotEmpty ==
                                          true
                                      ? data['reporterEmail'].toString()
                                      : 'User: ${data['reporterId'] ?? 'Unknown'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFFB5B3C8)
                                        : const Color(0xFF737B8F),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  data['description']?.toString() ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFFB5B3C8)
                                        : const Color(0xFF85839B),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          systemReportStatus(done, isDark: isDark),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );

  Widget systemReportStatus(bool done, {bool isDark = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: done
          ? (isDark ? const Color(0xFF173A2E) : const Color(0xFFE3F7EE))
          : (isDark ? const Color(0xFF3D3320) : const Color(0xFFFFF3D9)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      done ? 'Done' : 'Open',
      style: TextStyle(
        color: done
            ? (isDark ? const Color(0xFF64D9A4) : const Color(0xFF159866))
            : (isDark ? const Color(0xFFFFC65C) : const Color(0xFFD58A00)),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Future<void> reviewSystemReport(
    QueryDocumentSnapshot<Map<String, dynamic>> report,
  ) async {
    final data = report.data();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final ink = isDark ? const Color(0xFFF4F2FF) : const Color(0xFF19162E);
    final muted = isDark ? const Color(0xFFB8B6CC) : const Color(0xFF737B8F);
    final imageUrls = (data['imageUrls'] as List<dynamic>? ?? const [])
        .map((url) => url.toString())
        .where((url) => url.startsWith('http'))
        .toList();
    final done = data['status'] == 'done';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Problem',
          style: TextStyle(color: ink, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'From: ${data['reporterEmail'] ?? data['reporterId'] ?? 'Unknown'}',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF29283A)
                      : const Color(0xFFF7F6FC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  data['description']?.toString() ?? '',
                  style: TextStyle(color: ink, height: 1.4),
                ),
              ),
              if (imageUrls.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final url in imageUrls)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          url,
                          width: 82,
                          height: 82,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF29283A)
                                  : const Color(0xFFF7F6FC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: muted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              systemReportStatus(done, isDark: isDark),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          if (!done)
            FilledButton(
              onPressed: () async {
                try {
                  await report.reference.update({
                    'status': 'done',
                    'resolvedAt': FieldValue.serverTimestamp(),
                    'resolvedBy': FirebaseAuth.instance.currentUser?.uid,
                  });
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Report marked as done.')),
                    );
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text('Could not update report: $error'),
                      ),
                    );
                  }
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7040FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Mark as done'),
            ),
        ],
      ),
    );
  }
}
