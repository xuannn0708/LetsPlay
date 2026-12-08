import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/admin/model/admin_user_filter.dart';
import 'package:letsplay/admin/services/admin_service.dart';
import 'package:letsplay/services/auth_service.dart';

abstract class AdminPageStateContract {
  BuildContext get context;
  bool get mounted;

  FirebaseFirestore get firestore;
  AdminService get adminService;
  AuthService get auth;
  int get selectedTab;
  set selectedTab(int value);
  bool get showReports;
  set showReports(bool value);
  bool get showSystemReports;
  set showSystemReports(bool value);
  int get chartMonth;
  set chartMonth(int value);
  int get chartYear;
  set chartYear(int value);
  Map<String, Future<String?>> get applicantImages;
  TextEditingController get userSearchController;
  AdminUserFilter get userFilter;
  set userFilter(AdminUserFilter value);

  bool get isDarkMode;
  Color get adminInk;
  Color get adminMuted;
  Color metricBackground(Color accent, Color lightBackground);
  void updateState(VoidCallback callback);
}
