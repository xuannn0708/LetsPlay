import 'package:flutter_test/flutter_test.dart';
import 'package:letsplay/admin/model/admin_user_filter.dart';
import 'package:letsplay/admin/screen/admin_complaints_screen.dart';

void main() {
  group('Admin user role filters', () {
    test('customer filter excludes playmates', () {
      expect(AdminUserFilter.customers.matches(['customer']), isTrue);
      expect(
        AdminUserFilter.customers.matches(['customer', 'playmate']),
        isFalse,
      );
      expect(AdminUserFilter.customers.matches(['playmate']), isFalse);
    });

    test('playmate and administrator filters match assigned roles', () {
      expect(AdminUserFilter.playmates.matches(['playmate']), isTrue);
      expect(AdminUserFilter.playmates.matches(['customer']), isFalse);
      expect(AdminUserFilter.administrators.matches(['admin']), isTrue);
      expect(AdminUserFilter.administrators.matches(['customer']), isFalse);
    });

    test('all filter accepts every role list', () {
      expect(AdminUserFilter.all.matches([]), isTrue);
      expect(AdminUserFilter.all.matches(['customer']), isTrue);
    });
  });

  group('Admin complaint amount parsing', () {
    test('parses numeric and currency-formatted amounts', () {
      expect(AdminComplaintsScreen.complaintAmount(25.5), 25.5);
      expect(AdminComplaintsScreen.complaintAmount('RM 1,250.75'), 1250.75);
    });

    test('returns zero for missing or invalid values', () {
      expect(AdminComplaintsScreen.complaintAmount(null), 0);
      expect(AdminComplaintsScreen.complaintAmount('unknown'), 0);
    });
  });
}
