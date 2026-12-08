import 'package:flutter/material.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/admin/screen/admin_applications_screen.dart';

class AdminApplicationListScreen extends StatelessWidget
    with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminApplicationListScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => applicationsList();

  Widget applicationsList() {
    final applicationController = AdminApplicationsController(admin: admin);
    return Column(
      children: [
        AdminSharedWidgets.pageHeader('Become Playmate'),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: firestore
                .collection('playmateApplications')
                .orderBy('submittedAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return AdminSharedWidgets.emptyPanel(
                  'Could not load applications',
                );
              }
              final applications = snapshot.data?.docs ?? [];
              if (applications.isEmpty) {
                return AdminSharedWidgets.emptyPanel(
                  'No playmate applications yet',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                itemCount: applications.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final data = applications[index].data();
                  final shopName = data['shopName']?.toString().trim() ?? '';
                  final name = shopName.isEmpty
                      ? 'New shop application'
                      : shopName;
                  final status = data['status']?.toString() ?? 'pending';
                  final date = applicationController.applicationDate(
                    data['submittedAt'],
                  );
                  return Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () =>
                          applicationController.showApplicationDetails(data),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? const Color(0xFF202131)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDarkMode
                                ? const Color(0xFF343549)
                                : const Color(0xFFEAE5FF),
                          ),
                          boxShadow: isDarkMode
                              ? const []
                              : const [
                                  BoxShadow(
                                    color: Color(0x0D6545FF),
                                    blurRadius: 16,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                        ),
                        child: Row(
                          children: [
                            applicationController.applicationAvatar(
                              data,
                              radius: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: adminInk,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      applicationController.applicationStatus(
                                        status,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data['userName']?.toString() ?? 'Applicant',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: adminMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    [
                                      data['email']?.toString(),
                                      if (date != null)
                                        applicationController
                                            .formatApplicationDate(date),
                                    ].whereType<String>().join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: adminMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: isDarkMode
                                  ? const Color(0xFFB29AFF)
                                  : const Color(0xFF7657E8),
                            ),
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
  }
}
