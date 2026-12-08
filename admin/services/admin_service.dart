import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  AdminService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> approveApplication(Map<String, dynamic> application) async {
    final uid = application['uid'] as String;

    await _firestore.collection('playmates').doc(uid).set({
      'uid': uid,
      'userName': application['userName'] ?? '',
      'email': application['email'] ?? '',
      'phone': application['phone'] ?? '',
      'shopName': application['shopName'] ?? '',
      'discord': application['discord'] ?? application['shopAddress'] ?? '',
      'shopDescription': application['shopDescription'] ?? '',
      'status': 'approved',
      'accountHealth': 'Excellent',
      'ratingAverage': 0.0,
      'followers': 0,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _firestore.collection('playmateApplications').doc(uid).update({
      'status': 'approved',
      'approvedAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('users').doc(uid).set({
      'roles': FieldValue.arrayUnion(['playmate']),
    }, SetOptions(merge: true));

    await _createNotification(
      uid: uid,
      title: 'Playmate Application Approved',
      body:
          'Congratulations! Your playmate application has been approved. You can now start offering your services.',
      type: 'playmate_application_approved',
    );
  }

  Future<void> rejectApplication(Map<String, dynamic> application) async {
    final uid = application['uid'] as String;

    await _firestore.collection('playmateApplications').doc(uid).update({
      'status': 'rejected',
      'rejectedAt': FieldValue.serverTimestamp(),
    });

    await _createNotification(
      uid: uid,
      title: 'Playmate Application Rejected',
      body:
          'Your playmate application has been rejected. Please check your application details and try again.',
      type: 'playmate_application_rejected',
    );
  }

  Future<void> _createNotification({
    required String uid,
    required String title,
    required String body,
    required String type,
  }) async {
    await _firestore
        .collection('notification')
        .doc(uid)
        .collection('items')
        .add({
          'uid': uid,
          'title': title,
          'message': body,
          'type': type,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }
}
