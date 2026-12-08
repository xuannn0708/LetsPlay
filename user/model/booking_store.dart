class BookingRecord {
  final String playmate;
  final String game;
  final String date;
  final String time;
  final String payment;
  final String total;
  final String status;
  final String bookingId;

  const BookingRecord({
    required this.playmate,
    required this.game,
    required this.date,
    required this.time,
    required this.payment,
    required this.total,
    required this.status,
    required this.bookingId,
  });
}

class BookingStore {
  BookingStore._();

  static final List<BookingRecord> upcoming = [];
  static int _nextId = 1;

  static void add({
    required String playmate,
    required String game,
    required String date,
    required String time,
    required String paymentMethod,
    required String total,
  }) {
    upcoming.insert(
      0,
      BookingRecord(
        playmate: playmate,
        game: game,
        date: date,
        time: time,
        payment: '$paymentMethod · $total',
        total: total,
        status: 'Pending',
        bookingId: 'BK${(_nextId++).toString().padLeft(3, '0')}',
      ),
    );
  }
}
