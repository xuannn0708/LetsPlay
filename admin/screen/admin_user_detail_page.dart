import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminUserDetailPage extends StatefulWidget {
  final String userId;

  const AdminUserDetailPage({super.key, required this.userId});

  @override
  State<AdminUserDetailPage> createState() => _AdminUserDetailPageState();
}

class _AdminUserDetailPageState extends State<AdminUserDetailPage> {
  final _firestore = FirebaseFirestore.instance;
  bool _updating = false;

  bool get _isDarkMode => Theme.of(context).brightness == Brightness.dark;

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _firestore.collection('users').doc(widget.userId);

  Future<void> _setBanned(bool banned) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(banned ? 'Ban this account?' : 'Unban this account?'),
        content: Text(
          banned
              ? 'This account will be blocked from signing in to LetsPlay.'
              : 'This account will be allowed to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: banned
                  ? const Color(0xFFE34C5C)
                  : const Color(0xFF7040FF),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(banned ? 'Ban account' : 'Unban'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _updating = true);
    try {
      await _userRef.update({
        'isBanned': banned,
        'bannedAt': banned ? FieldValue.serverTimestamp() : FieldValue.delete(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(banned ? 'Account banned' : 'Account unbanned')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update account: $error')),
      );
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _removePlaymateRole() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Playmate role?'),
        content: const Text(
          'This user will lose access to Playmate tools. Their profile and records will remain saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE34C5C),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove role'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _updating = true);
    try {
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(_userRef);
        final data = snapshot.data() ?? <String, dynamic>{};
        final roles = List<String>.from(data['roles'] ?? const <String>[]);
        roles.remove('playmate');
        if (roles.isEmpty) roles.add('customer');
        final activeRole = data['activeRole']?.toString();
        transaction.update(_userRef, {
          'roles': roles,
          'activeRole': activeRole == 'playmate'
              ? (roles.contains('customer') ? 'customer' : roles.first)
              : activeRole,
        });
        transaction.set(
          _firestore.collection('playmateApplications').doc(widget.userId),
          {
            'uid': widget.userId,
            'status': 'revoked',
            'revokedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.set(
          _firestore.collection('playmates').doc(widget.userId),
          {'status': 'revoked', 'roleRevokedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Playmate access removed. The user must apply again.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not remove role: $error')));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      title: const Text(
        'User Details',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      centerTitle: true,
    ),
    body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Could not load this user.'));
        }
        final data = snapshot.data!.data() ?? <String, dynamic>{};
        final roles = List<String>.from(data['roles'] ?? const <String>[]);
        final isBanned = data['isBanned'] == true;
        final isAdmin = roles.contains('admin');
        final isSelf = FirebaseAuth.instance.currentUser?.uid == widget.userId;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            _profileCard(data, roles, isBanned),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: _panelDecoration,
              child: Column(
                children: [
                  _detailRow('Email', data['email']),
                  _detailRow('Phone', data['phone']),
                  _detailRow('Address', data['address']),
                  _detailRow('Date of birth', data['dateofbirth']),
                  _detailRow('Account ID', widget.userId, last: true),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (!isAdmin && !isSelf)
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _updating ? null : () => _setBanned(!isBanned),
                  icon: Icon(
                    isBanned ? Icons.lock_open_rounded : Icons.block_rounded,
                  ),
                  label: Text(isBanned ? 'Unban Account' : 'Ban Account'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isBanned
                        ? (_isDarkMode
                              ? const Color(0xFF64D9A4)
                              : const Color(0xFF13895F))
                        : (_isDarkMode
                              ? const Color(0xFFFF8290)
                              : const Color(0xFFE34C5C)),
                    side: BorderSide(
                      color: isBanned
                          ? (_isDarkMode
                                ? const Color(0xFF285440)
                                : const Color(0xFFB9E5D3))
                          : (_isDarkMode
                                ? const Color(0xFF6B3541)
                                : const Color(0xFFF0C5CB)),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            if (roles.contains('playmate') && !isAdmin) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _updating ? null : _removePlaymateRole,
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: const Text('Remove Playmate Role'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _isDarkMode
                        ? const Color(0xFFB29AFF)
                        : const Color(0xFF7040FF),
                    side: BorderSide(
                      color: _isDarkMode
                          ? const Color(0xFF514071)
                          : const Color(0xFFD8CCFF),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
            if (isAdmin || isSelf)
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Admin accounts cannot be managed from this page.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isDarkMode
                        ? const Color(0xFFB5B3C8)
                        : const Color(0xFF858B9C),
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _profileCard(
    Map<String, dynamic> data,
    List<String> roles,
    bool isBanned,
  ) {
    final name = data['userName']?.toString().trim().isNotEmpty == true
        ? data['userName'].toString()
        : data['email']?.toString() ?? 'User';
    final photo = data['profileImage'];
    final photoUrl = photo is Map
        ? photo['url']?.toString()
        : photo?.toString();
    final hasPhoto = photoUrl != null && photoUrl.startsWith('http');
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration,
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: _isDarkMode
                ? const Color(0xFF302642)
                : const Color(0xFFF0EAFE),
            backgroundImage: hasPhoto
                ? CachedNetworkImageProvider(photoUrl)
                : null,
            child: hasPhoto
                ? null
                : Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: TextStyle(
                      color: _isDarkMode
                          ? const Color(0xFFB29AFF)
                          : const Color(0xFF7040FF),
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final role in roles) _roleChip(role),
              if (isBanned) _roleChip('Banned', banned: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roleChip(String role, {bool banned = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: banned
          ? (_isDarkMode ? const Color(0xFF482932) : const Color(0xFFFFEEF0))
          : (_isDarkMode ? const Color(0xFF302642) : const Color(0xFFF0EAFE)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      role,
      style: TextStyle(
        color: banned
            ? (_isDarkMode ? const Color(0xFFFF8290) : const Color(0xFFE34C5C))
            : (_isDarkMode ? const Color(0xFFB29AFF) : const Color(0xFF7040FF)),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _detailRow(String label, dynamic value, {bool last = false}) =>
      Container(
        constraints: const BoxConstraints(minHeight: 58),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(
                    color: _isDarkMode
                        ? const Color(0xFF343549)
                        : const Color(0xFFEEF0F5),
                  ),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: _isDarkMode
                      ? const Color(0xFFB5B3C8)
                      : const Color(0xFF7D8497),
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value?.toString().trim().isNotEmpty == true
                    ? value.toString()
                    : '—',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: _isDarkMode
                      ? const Color(0xFFF6F4FF)
                      : const Color(0xFF17192B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  BoxDecoration get _panelDecoration => BoxDecoration(
    color: _isDarkMode ? const Color(0xFF202131) : Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: _isDarkMode ? const Color(0xFF343549) : const Color(0xFFEEF0F5),
    ),
    boxShadow: _isDarkMode
        ? const []
        : const [
            BoxShadow(
              color: Color(0x060F1A35),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
  );
}
