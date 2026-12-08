import 'package:letsplay/services/auth_service.dart';
import 'package:letsplay/admin/model/admin_user_filter.dart';
import 'package:letsplay/admin/services/admin_service.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/screen/admin_shared_widgets.dart';
import 'package:letsplay/user/screen/user_profile2_page.dart';
import 'package:letsplay/admin/screen/admin_application_list_screen.dart';
import 'package:letsplay/admin/screen/admin_complaints_screen.dart';
import 'package:letsplay/admin/screen/admin_dashboard_screen.dart';
import 'package:letsplay/admin/screen/admin_profile_screen.dart';
import 'package:letsplay/admin/screen/admin_system_reports_screen.dart';
import 'package:letsplay/admin/screen/admin_users_screen.dart';
import 'package:letsplay/admin/screen/admin_withdrawals_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

abstract class AdminPageStateBase extends State<AdminPage>
    implements AdminPageStateContract {}

class _AdminPageState extends AdminPageStateBase {
  @override
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  final AuthService auth = AuthService();
  @override
  final AdminService adminService = AdminService();

  @override
  int selectedTab = 0;
  @override
  bool showReports = false;
  @override
  bool showSystemReports = false;
  @override
  int chartMonth = DateTime.now().month;
  @override
  int chartYear = DateTime.now().year;
  @override
  final Map<String, Future<String?>> applicantImages = {};
  @override
  final TextEditingController userSearchController = TextEditingController();
  @override
  AdminUserFilter userFilter = AdminUserFilter.all;

  @override
  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  @override
  Color get adminInk =>
      isDarkMode ? const Color(0xFFF6F4FF) : const Color(0xFF17192B);

  @override
  Color get adminMuted =>
      isDarkMode ? const Color(0xFFB5B3C8) : const Color(0xFF737B8F);

  @override
  Color metricBackground(Color accent, Color lightBackground) => isDarkMode
      ? Color.alphaBlend(accent.withValues(alpha: .18), const Color(0xFF202131))
      : lightBackground;

  @override
  void updateState(VoidCallback callback) {
    if (!mounted) return;
    setState(callback);
  }

  @override
  void dispose() {
    userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardScreen = AdminDashboardScreen(admin: this);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AdminSharedWidgets.brandHeader(
              iconColor: adminInk,
              avatar: dashboardScreen.adminAvatar(),
              onNotificationsTap: () => setState(() {
                selectedTab = 4;
                showReports = false;
              }),
              onProfileTap: () => Navigator.push(
                context,
                CupertinoPageRoute<void>(builder: (_) => const UProfile2Page()),
              ),
            ),
            Expanded(
              child: switch (selectedTab) {
                0 => dashboardScreen,
                1 => AdminUsersScreen(admin: this),
                2 => AdminApplicationListScreen(admin: this),
                3 => AdminWithdrawalsScreen(admin: this),
                _ =>
                  showSystemReports
                      ? AdminSystemReportsScreen(admin: this)
                      : showReports
                      ? AdminComplaintsScreen(admin: this)
                      : AdminProfileScreen(admin: this),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdminSharedWidgets.bottomBar(
        isDarkMode: isDarkMode,
        mutedColor: adminMuted,
        selectedTab: selectedTab,
        showReports: showReports,
        showSystemReports: showSystemReports,
        onTabSelected: (index) => setState(() {
          selectedTab = index;
          showReports = false;
          showSystemReports = false;
        }),
      ),
    );
  }
}
