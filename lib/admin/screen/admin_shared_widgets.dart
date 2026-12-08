import 'package:flutter/material.dart';

class AdminSharedWidgets {
  static Widget brandHeader({
    double horizontalPadding = 16,
    required Color iconColor,
    required Widget avatar,
    required VoidCallback onNotificationsTap,
    required VoidCallback onProfileTap,
  }) => Padding(
    padding: EdgeInsets.fromLTRB(horizontalPadding, 2, horizontalPadding, 4),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 130,
                height: 40,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/logo_horizontal.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNotificationsTap,
            icon: const Icon(Icons.notifications_none_rounded),
            color: iconColor,
            iconSize: 21,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: onProfileTap,
            child: SizedBox(width: 40, height: 40, child: avatar),
          ),
        ],
      ),
    ),
  );

  static Widget pageHeader(String title) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 5, 16, 8),
        child: SizedBox(
          height: 42,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  static Widget emptyPanel(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, style: const TextStyle(color: Color(0xFF7D8497))),
    ),
  );

  static BoxDecoration panelDecoration({required bool isDarkMode}) =>
      BoxDecoration(
        color: isDarkMode ? const Color(0xFF202131) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF343549) : const Color(0xFFEEF0F5),
        ),
        boxShadow: isDarkMode
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x080F1A35),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
      );

  static Widget bottomBar({
    required bool isDarkMode,
    required Color mutedColor,
    required int selectedTab,
    required bool showReports,
    required bool showSystemReports,
    required ValueChanged<int> onTabSelected,
  }) {
    const tabs = [
      (Icons.home_rounded, 'Dashboard'),
      (Icons.groups_rounded, 'Users'),
      (Icons.workspace_premium_rounded, 'Apply'),
      (Icons.account_balance_wallet_rounded, 'Withdraw'),
      (Icons.person_rounded, 'Profile'),
    ];

    bool isSelected(int index) {
      if (showReports || showSystemReports) return index == 0;
      return selectedTab == index;
    }

    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF191A28) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDarkMode
                  ? const Color(0xFF343549)
                  : const Color(0xFFEEF0F5),
            ),
          ),
        ),
        child: Row(
          children: [
            for (var index = 0; index < tabs.length; index++)
              Expanded(
                child: InkWell(
                  onTap: () => onTabSelected(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected(index)
                          ? const LinearGradient(
                              colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          tabs[index].$1,
                          size: 20,
                          color: isSelected(index) ? Colors.white : mutedColor,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tabs[index].$2,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            height: 1.1,
                            fontSize: 9,
                            fontWeight: isSelected(index)
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected(index)
                                ? Colors.white
                                : mutedColor,
                          ),
                        ),
                      ],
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
