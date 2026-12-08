import 'package:flutter_test/flutter_test.dart';
import 'package:letsplay/user/model/booking_store.dart';

void main() {
  group('Customer booking store', () {
    test('creates a pending booking with the selected values', () {
      final originalLength = BookingStore.upcoming.length;
      addTearDown(() => BookingStore.upcoming.clear());

      BookingStore.add(
        playmate: 'Test Playmate',
        game: 'Valorant',
        date: '2026-11-10',
        time: '19:00',
        paymentMethod: 'Card',
        total: 'RM 30.00',
      );

      expect(BookingStore.upcoming, hasLength(originalLength + 1));
      final booking = BookingStore.upcoming.first;
      expect(booking.playmate, 'Test Playmate');
      expect(booking.game, 'Valorant');
      expect(booking.date, '2026-11-10');
      expect(booking.time, '19:00');
      expect(booking.payment, contains('Card'));
      expect(booking.payment, contains('RM 30.00'));
      expect(booking.total, 'RM 30.00');
      expect(booking.status, 'Pending');
      expect(booking.bookingId, matches(RegExp(r'^BK\d{3,}$')));
    });

    test('puts the latest booking first', () {
      addTearDown(() => BookingStore.upcoming.clear());
      BookingStore.add(
        playmate: 'Older',
        game: 'Game A',
        date: '2026-11-10',
        time: '19:00',
        paymentMethod: 'Card',
        total: 'RM 10',
      );
      BookingStore.add(
        playmate: 'Newer',
        game: 'Game B',
        date: '2026-11-11',
        time: '20:00',
        paymentMethod: 'Cash',
        total: 'RM 20',
      );

      expect(BookingStore.upcoming.first.playmate, 'Newer');
      expect(BookingStore.upcoming[1].playmate, 'Older');
    });
  });
}
