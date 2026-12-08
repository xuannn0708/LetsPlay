class UserApplyPlaymate {
  final String uid;
  final String userName;
  final String email;
  final String phone;
  final String shopName;
  final String shopDescription;
  final String discord;
  final String status;
  final DateTime submittedAt;

  UserApplyPlaymate({
    required this.uid,
    required this.userName,
    required this.email,
    required this.phone,
    required this.shopName,
    required this.shopDescription,
    required this.discord,
    required this.status,
    required this.submittedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userName': userName,
      'email': email,
      'phone': phone,
      'shopName': shopName,
      'shopDescription': shopDescription,
      'discord': discord,
      'status': status,
      'submittedAt': submittedAt,
    };
  }
}
