import 'package:flutter_test/flutter_test.dart';
import 'package:letsplay/playmate/model/user_apply_playmate_model.dart';

void main() {
  test('application map preserves applicant and review fields', () {
    final submittedAt = DateTime.utc(2026, 10, 1);
    final result = UserApplyPlaymate(
      uid: 'applicant-1',
      userName: 'Test Applicant',
      email: 'applicant@example.com',
      phone: '0123456789',
      shopName: 'Test Playmates',
      shopDescription: 'Friendly game sessions',
      discord: 'player#0001',
      status: 'pending',
      submittedAt: submittedAt,
    ).toMap();

    expect(result['uid'], 'applicant-1');
    expect(result['userName'], 'Test Applicant');
    expect(result['email'], 'applicant@example.com');
    expect(result['shopName'], 'Test Playmates');
    expect(result['status'], 'pending');
    expect(result['submittedAt'], submittedAt);
  });
}
