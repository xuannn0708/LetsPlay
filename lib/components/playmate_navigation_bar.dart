import 'package:flutter/material.dart';

class PlaymateNavigationBarPage extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const PlaymateNavigationBarPage({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  static const _activeGradient = LinearGradient(
    colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const destinations = [
      (Icons.home_rounded, Icons.home_outlined, 'Home'),
      (Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'Bookings'),
      (Icons.add_box_rounded, Icons.add_box_outlined, 'Post'),
      (Icons.message_rounded, Icons.message_outlined, 'Messages'),
      (Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: [
            for (var index = 0; index < destinations.length; index++)
              Expanded(
                child: InkWell(
                  onTap: () => onDestinationSelected(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: currentIndex == index ? _activeGradient : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentIndex == index
                              ? destinations[index].$1
                              : destinations[index].$2,
                          size: 20,
                          color: currentIndex == index
                              ? Colors.white
                              : colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          destinations[index].$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: currentIndex == index
                                ? Colors.white
                                : colors.onSurfaceVariant,
                            fontSize: 9,
                            height: 1.1,
                            fontWeight: currentIndex == index
                                ? FontWeight.w600
                                : FontWeight.w400,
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
