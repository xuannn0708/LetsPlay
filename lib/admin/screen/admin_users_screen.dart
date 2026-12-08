import 'package:flutter/material.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_screen_context_mixin.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/admin/model/admin_user_filter.dart';
import 'package:letsplay/admin/screen/admin_applications_screen.dart';
import 'package:letsplay/admin/screen/admin_user_detail_page.dart';

class AdminUsersScreen extends StatelessWidget with AdminScreenContextMixin {
  @override
  final AdminPageStateContract admin;

  const AdminUsersScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) => manageUsers();

  Widget manageUsers() => Column(
    children: [
      AdminSharedWidgets.pageHeader('Manage Users'),
      SizedBox(
        height: 44,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          children: [
            for (final filter in AdminUserFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: userFilterChip(filter, filter.label),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: TextField(
          controller: userSearchController,
          decoration: InputDecoration(
            hintText: 'Search user...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: isDarkMode ? const Color(0xFF202131) : Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDarkMode
                    ? const Color(0xFF3A3B50)
                    : const Color(0xFFE5E7F0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDarkMode
                    ? const Color(0xFF3A3B50)
                    : const Color(0xFFE5E7F0),
              ),
            ),
          ),
        ),
      ),
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: userSearchController,
        builder: (context, _, _) => Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: firestore.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return AdminSharedWidgets.emptyPanel('Could not load users');
              }
              final search = userSearchController.text.trim().toLowerCase();
              final users = (snapshot.data?.docs ?? []).where((document) {
                final data = document.data();
                final roles = List<String>.from(
                  data['roles'] ?? const <String>[],
                );
                final roleMatch = userFilter.matches(roles);
                final searchable = [
                  data['userName'],
                  data['email'],
                  data['phone'],
                ].whereType<Object>().join(' ').toLowerCase();
                return roleMatch &&
                    (search.isEmpty || searchable.contains(search));
              }).toList();
              if (users.isEmpty) {
                return AdminSharedWidgets.emptyPanel('No matching users');
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final doc = users[index];
                  final data = doc.data();
                  final name =
                      data['userName']?.toString().trim().isNotEmpty == true
                      ? data['userName'].toString()
                      : data['email']?.toString() ?? 'User';
                  final roles = List<String>.from(
                    data['roles'] ?? const <String>[],
                  );
                  final roleText = data['isBanned'] == true
                      ? 'Banned'
                      : roles
                            .where((role) => role.isNotEmpty)
                            .map(
                              (role) =>
                                  role[0].toUpperCase() + role.substring(1),
                            )
                            .join(' · ');
                  return Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF202131)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDarkMode
                            ? const Color(0xFF343549)
                            : const Color(0xFFEEF0F5),
                      ),
                      boxShadow: isDarkMode
                          ? const []
                          : const [
                              BoxShadow(
                                color: Color(0x060F1A35),
                                blurRadius: 12,
                                offset: Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Row(
                      children: [
                        AdminApplicationsController(
                          admin: admin,
                        ).applicationAvatar({
                          ...data,
                          'uid': doc.id,
                          'shopName': name,
                        }, radius: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: adminInk,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                data['email']?.toString() ?? 'No email',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: adminMuted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                roleText.isEmpty
                                    ? 'No role assigned'
                                    : roleText,
                                style: TextStyle(
                                  color: data['isBanned'] == true
                                      ? const Color(0xFFE34C5C)
                                      : isDarkMode
                                      ? const Color(0xFFB29AFF)
                                      : const Color(0xFF7040FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AdminUserDetailPage(userId: doc.id),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: isDarkMode
                                ? const Color(0xFFB29AFF)
                                : const Color(0xFF7040FF),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text(
                            'View Detail',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    ],
  );

  Widget userFilterChip(AdminUserFilter filter, String label) {
    final active = userFilter == filter;
    return InkWell(
      onTap: () => updateState(() => userFilter = filter),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFF7040FF), Color(0xFF5148F5)],
                )
              : null,
          color: active
              ? null
              : isDarkMode
              ? const Color(0xFF292A3B)
              : const Color(0xFFF0EFF8),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : adminMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
