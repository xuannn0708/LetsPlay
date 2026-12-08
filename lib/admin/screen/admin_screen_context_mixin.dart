import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/admin/admin_page_state_contract.dart';
import 'package:letsplay/admin/model/admin_user_filter.dart';
import 'package:letsplay/admin/services/admin_service.dart';
import 'package:letsplay/services/auth_service.dart';

mixin AdminScreenContextMixin {
  AdminPageStateContract get admin;

  BuildContext get context => admin.context;
  bool get mounted => admin.mounted;
  FirebaseFirestore get firestore => admin.firestore;
  AuthService get auth => admin.auth;
  AdminService get adminService => admin.adminService;
  int get selectedTab => admin.selectedTab;
  set selectedTab(int value) => admin.selectedTab = value;
  bool get showReports => admin.showReports;
  set showReports(bool value) => admin.showReports = value;
  bool get showSystemReports => admin.showSystemReports;
  set showSystemReports(bool value) => admin.showSystemReports = value;
  int get chartMonth => admin.chartMonth;
  set chartMonth(int value) => admin.chartMonth = value;
  int get chartYear => admin.chartYear;
  set chartYear(int value) => admin.chartYear = value;
  Map<String, Future<String?>> get applicantImages => admin.applicantImages;
  TextEditingController get userSearchController => admin.userSearchController;
  AdminUserFilter get userFilter => admin.userFilter;
  set userFilter(AdminUserFilter value) => admin.userFilter = value;
  bool get isDarkMode => admin.isDarkMode;
  Color get adminInk => admin.adminInk;
  Color get adminMuted => admin.adminMuted;
  Color metricBackground(Color accent, Color lightBackground) =>
      admin.metricBackground(accent, lightBackground);
  void updateState(VoidCallback callback) => admin.updateState(callback);
}
