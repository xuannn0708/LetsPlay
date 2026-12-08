import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:letsplay/playmate/screen/playmate_add_service_page.dart';
import 'package:letsplay/user/screen/playmate_detail_page.dart';

class PlaymateProfileManagementPage extends StatelessWidget {
  const PlaymateProfileManagementPage({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to manage your playmate profile.')),
      );
    }

    final firestore = FirebaseFirestore.instance;
    final profileStream = firestore
        .collection('playmates')
        .doc(uid)
        .snapshots();
    final servicesStream = firestore
        .collection('services')
        .where('playmateId', isEqualTo: uid)
        .snapshots();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: profileStream,
      builder: (context, profileSnapshot) {
        if (profileSnapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Could not load your playmate profile.')),
          );
        }
        if (!profileSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!profileSnapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('Playmate profile not found.')),
          );
        }

        final profile = profileSnapshot.data!.data() ?? {};
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: servicesStream,
          builder: (context, servicesSnapshot) {
            if (servicesSnapshot.hasError) {
              return const Scaffold(
                body: Center(child: Text('Could not load your services.')),
              );
            }
            if (!servicesSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final allServices = servicesSnapshot.data!.docs;
            final services = allServices
                .where((service) => service.data()['isAvailable'] == true)
                .toList();
            final game = services.isEmpty
                ? 'Mobile Legends'
                : (services.first.data()['brand']?.toString() ??
                      'Mobile Legends');
            final price = _startingPrice(services);
            final name = profile['shopName']?.toString().trim();
            final about = profile['shopDescription']?.toString().trim();

            return PlaymateDetailPage(
              playmateId: uid,
              ownerMode: true,
              name: name == null || name.isEmpty ? 'Playmate' : name,
              image: 'assets/pm1.png',
              game: game,
              rating:
                  '${profile['ratingAverage'] ?? '0.0'} (${profile['reviewCount'] ?? 0})',
              price: price,
              about: about == null || about.isEmpty
                  ? playmateDefaultAbout
                  : about,
              coverImageUrl: _imageUrl(profile['backgroundImage']),
              avatarImageUrl: _imageUrl(profile['profileImage']),
              services: services,
              currentRank: profile['currentRank']?.toString(),
              rankStars: profile['rankStars']?.toString(),
              winRate: profile['winRate']?.toString(),
              matches: profile['matches']?.toString(),
              onEditName: () => _editName(context, uid, profile),
              onChangeCoverImage: () => _pickAndPublishImage(
                context,
                uid,
                profile,
                'backgroundImage',
              ),
              onChangeAvatarImage: () =>
                  _pickAndPublishImage(context, uid, profile, 'profileImage'),
              onEditAbout: () => _editAbout(context, uid, profile),
              onEditGames: () {
                if (allServices.isEmpty) {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PlaymateAddServicePage(onNavigate: onNavigate),
                    ),
                  );
                } else {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => PlaymateAddServicePage(
                        service: allServices.first,
                        onNavigate: onNavigate,
                      ),
                    ),
                  );
                }
              },
              onEditRank: () => _editRank(context, uid, profile),
              onAddService: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PlaymateAddServicePage(onNavigate: onNavigate),
                ),
              ),
              onEditService: (service) => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => PlaymateAddServicePage(
                    service: service,
                    onNavigate: onNavigate,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String? _imageUrl(dynamic value) {
    if (value is Map) return value['url']?.toString();
    if (value is String && value.startsWith('http')) return value;
    return null;
  }

  Future<void> _editName(
    BuildContext context,
    String uid,
    Map<String, dynamic> profile,
  ) async {
    var draftName = profile['shopName']?.toString() ?? '';
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Playmate Name'),
        content: TextFormField(
          initialValue: draftName,
          onChanged: (value) => draftName = value,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Playmate name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = draftName.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Enter a playmate name.')),
                );
                return;
              }
              Navigator.pop(dialogContext, name);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value == null) return;

    try {
      await FirebaseFirestore.instance.collection('playmates').doc(uid).update({
        'shopName': value,
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Playmate name updated.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update playmate name: $error')),
      );
    }
  }

  Future<void> _pickAndPublishImage(
    BuildContext context,
    String uid,
    Map<String, dynamic> profile,
    String field,
  ) async {
    ScaffoldMessengerState? messenger;
    Reference? newImageRef;
    try {
      final pickedImage = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
        requestFullMetadata: false,
      );
      if (pickedImage == null || !context.mounted) return;

      // Preserve the original proportions. The profile cover uses BoxFit.cover,
      // like the customer profile, so square and landscape images fill the
      // banner without being stretched.
      final imageFile = File(pickedImage.path);
      final imageExtension = pickedImage.name.split('.').last.toLowerCase();

      final uploadMessenger = ScaffoldMessenger.of(context);
      messenger = uploadMessenger;
      uploadMessenger.showSnackBar(
        SnackBar(
          content: Text(
            field == 'profileImage'
                ? 'Uploading profile photo...'
                : 'Uploading cover photo...',
          ),
          duration: const Duration(minutes: 1),
        ),
      );

      final safeExtension = {'jpg', 'jpeg', 'png', 'webp'}.contains(
            imageExtension,
          )
          ? imageExtension
          : 'jpg';
      final fileName = field == 'profileImage'
          ? 'playmateProfile_${DateTime.now().microsecondsSinceEpoch}.$safeExtension'
          : 'playmateBackground_${DateTime.now().microsecondsSinceEpoch}.$safeExtension';
      final storagePath = 'profileImage/$uid/$fileName';

      final storage = FirebaseStorage.instance;
      final imageRef = storage.ref().child(storagePath);
      newImageRef = imageRef;
      await imageRef.putFile(imageFile);
      final downloadUrl = await imageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('playmates').doc(uid).update({
        field: {'url': downloadUrl, 'path': storagePath},
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final previousImage = profile[field];
      final previousPath = previousImage is Map
          ? previousImage['path']?.toString()
          : null;
      if (previousPath != null && previousPath.isNotEmpty) {
        try {
          await storage.ref().child(previousPath).delete();
        } catch (_) {
          // The new image is already published; an old storage file may be absent.
        }
      }

      if (!context.mounted) return;
      final currentMessenger = messenger;
      currentMessenger.hideCurrentSnackBar();
      currentMessenger.showSnackBar(
        SnackBar(
          content: Text(
            field == 'profileImage'
                ? 'Profile photo is now visible to customers.'
                : 'Cover photo is now visible to customers.',
          ),
        ),
      );
    } catch (error) {
      if (newImageRef != null) {
        try {
          await newImageRef.delete();
        } catch (_) {
          // Keep the original profile image if the new upload could not publish.
        }
      }
      if (!context.mounted) return;
      final currentMessenger = messenger ?? ScaffoldMessenger.of(context);
      currentMessenger.hideCurrentSnackBar();
      currentMessenger.showSnackBar(
        SnackBar(content: Text('Could not upload photo: $error')),
      );
    }
  }

  static String _startingPrice(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> services,
  ) {
    final prices = services
        .where((service) => service.data()['isAvailable'] == true)
        .map((service) => service.data()['minPrice'])
        .whereType<num>()
        .toList();
    if (prices.isEmpty) return 'Add a service';
    prices.sort();
    return 'RM ${prices.first.toStringAsFixed(0)}/hr';
  }

  Future<void> _editAbout(
    BuildContext context,
    String uid,
    Map<String, dynamic> profile,
  ) async {
    final currentAbout = profile['shopDescription']?.toString().trim();
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _EditAboutDialog(
        initialText: currentAbout == null || currentAbout.isEmpty
            ? playmateDefaultAbout
            : currentAbout,
      ),
    );
    if (value == null) return;
    await FirebaseFirestore.instance.collection('playmates').doc(uid).update({
      'shopDescription': value,
    });
  }

  Future<void> _editRank(
    BuildContext context,
    String uid,
    Map<String, dynamic> profile,
  ) async {
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => _EditRankDialog(
        initialRank: profile['currentRank']?.toString() ?? '',
        initialStars: profile['rankStars']?.toString() ?? '',
        initialWinRate: profile['winRate']?.toString() ?? '',
        initialMatches: profile['matches']?.toString() ?? '',
      ),
    );
    if (values == null) return;
    await FirebaseFirestore.instance.collection('playmates').doc(uid).update({
      'currentRank': values[0],
      'rankStars': values[1],
      'winRate': values[2],
      'matches': values[3],
    });
  }
}

class _EditAboutDialog extends StatefulWidget {
  const _EditAboutDialog({required this.initialText});

  final String initialText;

  @override
  State<_EditAboutDialog> createState() => _EditAboutDialogState();
}

class _EditAboutDialogState extends State<_EditAboutDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit About'),
    content: TextField(
      controller: _controller,
      maxLines: 5,
      decoration: const InputDecoration(
        hintText: 'Tell customers about your play style and experience.',
        border: OutlineInputBorder(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}

class _EditRankDialog extends StatefulWidget {
  const _EditRankDialog({
    required this.initialRank,
    required this.initialStars,
    required this.initialWinRate,
    required this.initialMatches,
  });

  final String initialRank;
  final String initialStars;
  final String initialWinRate;
  final String initialMatches;

  @override
  State<_EditRankDialog> createState() => _EditRankDialogState();
}

class _EditRankDialogState extends State<_EditRankDialog> {
  late final TextEditingController _rankController;
  late final TextEditingController _starsController;
  late final TextEditingController _winRateController;
  late final TextEditingController _matchesController;

  @override
  void initState() {
    super.initState();
    _rankController = TextEditingController(text: widget.initialRank);
    _starsController = TextEditingController(text: widget.initialStars);
    _winRateController = TextEditingController(text: widget.initialWinRate);
    _matchesController = TextEditingController(text: widget.initialMatches);
  }

  @override
  void dispose() {
    _rankController.dispose();
    _starsController.dispose();
    _winRateController.dispose();
    _matchesController.dispose();
    super.dispose();
  }

  Widget _input(TextEditingController controller, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Current Rank'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _input(_rankController, 'Rank'),
          _input(_starsController, 'Stars'),
          _input(_winRateController, 'Win rate (e.g. 68%)'),
          _input(_matchesController, 'Matches'),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, [
          _rankController.text.trim(),
          _starsController.text.trim(),
          _winRateController.text.trim(),
          _matchesController.text.trim(),
        ]),
        child: const Text('Save'),
      ),
    ],
  );
}
