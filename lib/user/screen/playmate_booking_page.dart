import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:letsplay/components/user_navigation_bar.dart';
import 'package:letsplay/user/screen/confirm_booking_page.dart';
import 'package:letsplay/user/screen/user_page.dart';
import 'package:letsplay/widgets/chat_room_page.dart';

const _bookingInk = Color(0xFF15192B);
const _bookingMuted = Color(0xFF858BA0);
const _bookingPurple = Color(0xFF6047FF);

class PlaymateBookingPage extends StatefulWidget {
  final String playmateId;
  final String name;
  final String image;
  final String game;
  final String price;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> services;

  const PlaymateBookingPage({
    super.key,
    required this.playmateId,
    required this.name,
    required this.image,
    required this.game,
    required this.price,
    this.services = const [],
  });

  @override
  State<PlaymateBookingPage> createState() => _PlaymateBookingPageState();
}

class _PlaymateBookingPageState extends State<PlaymateBookingPage> {
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _textColor => _isDark ? const Color(0xFFF4F2FF) : _bookingInk;
  Color get _mutedColor => _isDark ? const Color(0xFFB8B6CC) : _bookingMuted;
  Color get _fieldColor =>
      _isDark ? const Color(0xFF242332) : const Color(0xFFF4F3FB);
  Color get _borderColor =>
      _isDark ? const Color(0xFF39384E) : const Color(0xFFE9E7F0);

  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 14, minute: 0);
  int _hours = 1;
  late String _game = widget.game;
  String? _selectedServiceId;

  @override
  void initState() {
    super.initState();
    final matching = widget.services.where(
      (service) => service.data()['brand']?.toString() == _game,
    );
    if (matching.isNotEmpty) {
      _selectedServiceId = matching.first.id;
    } else if (widget.services.isNotEmpty) {
      _selectedServiceId = widget.services.first.id;
      _game = widget.services.first.data()['brand']?.toString() ?? _game;
    }
  }

  QueryDocumentSnapshot<Map<String, dynamic>>? get _selectedService {
    for (final service in widget.services) {
      if (service.id == _selectedServiceId) return service;
    }
    return widget.services.isEmpty ? null : widget.services.first;
  }

  num get _hourlyRate {
    final rawPrice =
        _selectedService?.data()['minPrice'] ??
        _selectedService?.data()['price'];
    if (rawPrice is num) return rawPrice;
    return num.tryParse(rawPrice?.toString() ?? '') ??
        num.tryParse(widget.price.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        30;
  }

  String get _serviceName =>
      _selectedService?.data()['name']?.toString() ?? 'Service';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: _isDark ? const Color(0xFF15141D) : Colors.white,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _hero(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 15, 22, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _playmateRow(),
                          const SizedBox(height: 18),
                          _label('Game'),
                          const SizedBox(height: 8),
                          _gamePicker(),
                          if (widget.services.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _label('Services'),
                            const SizedBox(height: 8),
                            _serviceList(),
                          ],
                          const SizedBox(height: 16),
                          _label('Unit'),
                          const SizedBox(height: 8),
                          _unitPrice(),
                          const SizedBox(height: 14),
                          _quantityRow(),
                          const SizedBox(height: 18),
                          _label('Select Date', size: 19),
                          const SizedBox(height: 9),
                          _calendar(),
                          const SizedBox(height: 18),
                          _label('Select Time', size: 19),
                          const SizedBox(height: 9),
                          _timePicker(),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(
                                  color: _mutedColor,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'RM ${(_hourlyRate * _hours).toStringAsFixed((_hourlyRate * _hours) % 1 == 0 ? 0 : 2)}',
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _bottomActions(),
              _bottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero() => SizedBox(
    height: 190 + MediaQuery.of(context).padding.top,
    child: Stack(
      fit: StackFit.expand,
      children: [
        _playmateCoverImage(),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x40000000), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 14,
          child: _circleButton(
            Icons.arrow_back_ios_new,
            () => Navigator.pop(context),
          ),
        ),
      ],
    ),
  );

  Widget _playmateRow() => Row(
    children: [
      CircleAvatar(
        radius: 28,
        backgroundColor: const Color(0xFFEDECF4),
        child: ClipOval(child: SizedBox.expand(child: _playmateAvatarImage())),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.name,
              style: TextStyle(
                color: _textColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Great playmate and friendly.',
              style: TextStyle(color: _mutedColor, fontSize: 13),
            ),
          ],
        ),
      ),
      FilledButton.icon(
        onPressed: () {
          if (widget.playmateId.isEmpty) {
            _showInfo('Unable to open this playmate chat.');
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ChatRoomPage(
                otherUserId: widget.playmateId,
                otherUserName: widget.name,
              ),
            ),
          );
        },
        icon: const Icon(Icons.chat_bubble_outline, size: 18),
        label: const Text('Message'),
        style: FilledButton.styleFrom(
          backgroundColor: _bookingPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    ],
  );

  Widget _gamePicker() => InkWell(
    onTap: _chooseGame,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              _bannerAsset(_game),
              width: 70,
              height: 58,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _game,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _textColor,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, color: _mutedColor, size: 25),
        ],
      ),
    ),
  );

  List<QueryDocumentSnapshot<Map<String, dynamic>>> get _servicesForGame =>
      widget.services
          .where((service) => service.data()['brand']?.toString() == _game)
          .toList();

  Widget _serviceList() => Column(
    children: _servicesForGame.map((service) {
      final data = service.data();
      final selected = service.id == _selectedService?.id;
      final name = data['name']?.toString().trim() ?? 'Service';
      final game = data['brand']?.toString().trim() ?? widget.game;
      final priceValue = data['minPrice'] ?? data['price'];
      final price = priceValue is num
          ? priceValue
          : num.tryParse(priceValue?.toString() ?? '') ?? 0;
      final image = data['coverImage']?.toString();
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: selected
              ? (_isDark ? const Color(0xFF30284A) : const Color(0xFFF1EDFF))
              : (_isDark ? const Color(0xFF242332) : const Color(0xFFF8F7FB)),
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => setState(() {
              _selectedServiceId = service.id;
              _game = game;
            }),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: selected ? _bookingPurple : _borderColor,
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: image != null && image.startsWith('http')
                        ? Image.network(
                            image,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            _bannerAsset(game),
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          game,
                          style: TextStyle(color: _mutedColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'RM ${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}/hr',
                    style: const TextStyle(
                      color: _bookingPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.check_circle,
                      color: _bookingPurple,
                      size: 17,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }).toList(),
  );

  Widget _unitPrice() => Container(
    height: 72,
    padding: const EdgeInsets.symmetric(horizontal: 13),
    decoration: BoxDecoration(
      color: _fieldColor,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _isDark ? const Color(0xFF30284A) : const Color(0xFFEAE7FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.account_balance_wallet_rounded,
            color: _isDark ? const Color(0xFFAA8AFF) : _bookingPurple,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'RM $_hourlyRate/hour',
          style: TextStyle(
            color: _textColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _quantityRow() => Row(
    children: [
      Expanded(
        child: Text(
          'Quantity',
          style: TextStyle(
            color: _mutedColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      _stepButton(
        Icons.remove,
        _hours > 1 ? () => setState(() => _hours--) : null,
        active: false,
      ),
      SizedBox(
        width: 48,
        child: Center(
          child: Text(
            '$_hours',
            style: TextStyle(
              color: _textColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      _stepButton(Icons.add, () => setState(() => _hours++), active: true),
    ],
  );

  Widget _stepButton(
    IconData icon,
    VoidCallback? onTap, {
    required bool active,
  }) => SizedBox(
    width: 48,
    height: 48,
    child: IconButton.filled(
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: active
            ? _bookingPurple
            : (_isDark ? const Color(0xFF302E40) : const Color(0xFFF0EFF8)),
        foregroundColor: active
            ? Colors.white
            : (_isDark ? const Color(0xFFB99AFF) : _bookingPurple),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: Icon(icon),
    ),
  );

  Widget _calendar() {
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final cellCount = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;
    final today = DateUtils.dateOnly(DateTime.now());

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF202131) : const Color(0xFFF7F7FB),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
                icon: const Icon(Icons.chevron_left, color: _bookingPurple),
              ),
              Text(
                '${_monthName(_month.month)} ${_month.year}',
                style: TextStyle(
                  color: _textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
                icon: const Icon(Icons.chevron_right, color: _bookingPurple),
              ),
            ],
          ),
          const Row(
            children: [
              _Weekday('S'),
              _Weekday('M'),
              _Weekday('T'),
              _Weekday('W'),
              _Weekday('T'),
              _Weekday('F'),
              _Weekday('S'),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 39,
            ),
            itemBuilder: (context, index) {
              final day = index - firstWeekday + 1;
              if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
              final date = DateTime(_month.year, _month.month, day);
              final isPast = date.isBefore(today);
              final selected = DateUtils.isSameDay(date, _selectedDate);
              return Padding(
                padding: const EdgeInsets.all(2),
                child: Material(
                  color: selected ? _bookingPurple : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: isPast
                        ? null
                        : () => setState(() => _selectedDate = date),
                    child: Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : isPast
                              ? (_isDark
                                    ? const Color(0xFF666477)
                                    : const Color(0xFFC9CBD5))
                              : _textColor,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _timePicker() => InkWell(
    onTap: () async {
      final time = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
      );
      if (time != null) setState(() => _selectedTime = time);
    },
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: _fieldColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isDark
                  ? const Color(0xFF30284A)
                  : const Color(0xFFEAE7FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.access_time_rounded,
              color: _isDark ? const Color(0xFFAA8AFF) : _bookingPurple,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Time',
              style: TextStyle(color: _textColor, fontSize: 15),
            ),
          ),
          Text(
            _selectedTime.format(context),
            style: TextStyle(
              color: _textColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right, color: _mutedColor),
        ],
      ),
    ),
  );

  Widget _bottomActions() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
    child: SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: () {
          final endTime = TimeOfDay(
            hour: (_selectedTime.hour + _hours) % 24,
            minute: _selectedTime.minute,
          );
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ConfirmBookingPage(
                playmateId: widget.playmateId,
                playmate: widget.name,
                playmateImage: widget.image,
                game: _game,
                serviceName: _serviceName,
                serviceId: _selectedService?.id ?? '',
                unitPrice: _hourlyRate,
                gameImage: _bannerAsset(_game),
                date:
                    '${_selectedDate.day} ${_monthName(_selectedDate.month)} ${_selectedDate.year}',
                time:
                    '${_selectedTime.format(context)} – ${endTime.format(context)}',
                total:
                    'RM ${(_hourlyRate * _hours).toStringAsFixed((_hourlyRate * _hours) % 1 == 0 ? 0 : 2)}',
              ),
            ),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: _bookingPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Book Now · RM ${(_hourlyRate * _hours).toStringAsFixed((_hourlyRate * _hours) % 1 == 0 ? 0 : 2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    ),
  );

  Widget _bottomNavigation() => NavigationBarPage(
    currentIndex: 1,
    onDestinationSelected: _openNavigationDestination,
  );

  void _openNavigationDestination(int index) {
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => UserPage(initialIndex: index)),
      (route) => false,
    );
  }

  Widget _label(String title, {double size = 16}) => Text(
    title,
    style: TextStyle(
      color: _textColor,
      fontSize: size,
      fontWeight: FontWeight.w800,
    ),
  );

  Widget _circleButton(IconData icon, VoidCallback onTap) => Material(
    color: Colors.black.withValues(alpha: .55),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: Colors.white, size: 21),
      ),
    ),
  );

  void _chooseGame() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final game
              in widget.services.isEmpty
                  ? [widget.game]
                  : widget.services
                        .map(
                          (service) =>
                              service.data()['brand']?.toString() ?? '',
                        )
                        .where((game) => game.isNotEmpty)
                        .toSet())
            ListTile(
              title: Text(game),
              trailing: game == _game
                  ? const Icon(Icons.check, color: _bookingPurple)
                  : null,
              onTap: () {
                setState(() {
                  _game = game;
                  final matching = widget.services.where(
                    (service) => service.data()['brand']?.toString() == game,
                  );
                  if (matching.isNotEmpty) {
                    _selectedServiceId = matching.first.id;
                  } else {
                    _selectedServiceId = null;
                  }
                });
                Navigator.pop(context);
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );

  String _bannerAsset(String game) => switch (game) {
    'Mobile Legends' => 'assets/games/mobilelegend.png',
    'Honor of Kings' => 'assets/games/honorofkings.png',
    'PUBG Mobile' => 'assets/games/pubg.png',
    'Valorant' => 'assets/games/valorant.png',
    _ => 'assets/games/deltaforce.png',
  };

  Widget _playmateCoverImage() {
    if (widget.image.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: widget.image,
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => _defaultPlaymateImage(),
      );
    }
    return Image.asset(
      widget.image,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _defaultPlaymateImage(),
    );
  }

  Widget _playmateAvatarImage() {
    if (widget.image.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: widget.image,
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => _defaultPlaymateImage(),
      );
    }
    return Image.asset(
      widget.image,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _defaultPlaymateImage(),
    );
  }

  Widget _defaultPlaymateImage() => Container(
    color: _isDark ? const Color(0xFF30284A) : const Color(0xFFEDECF4),
    alignment: Alignment.center,
    child: Icon(
      Icons.person_rounded,
      color: _isDark ? const Color(0xFFB99AFF) : _bookingPurple,
      size: 40,
    ),
  );

  String _monthName(int month) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];

  void _showInfo(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}

class _Weekday extends StatelessWidget {
  final String label;
  const _Weekday(this.label);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFFB8B6CC) : _bookingMuted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
