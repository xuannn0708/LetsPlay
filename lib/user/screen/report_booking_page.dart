import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

const _reportPurple = Color(0xFF7040FF);
const _reportBlue = Color(0xFF218BF3);

class ReportBookingPage extends StatefulWidget {
  final String bookingDocumentId;
  final String bookingId;
  final String playmateId;
  final String playmateName;
  final String customerId;
  final String game;
  final double total;

  const ReportBookingPage({
    super.key,
    required this.bookingDocumentId,
    required this.bookingId,
    required this.playmateId,
    required this.playmateName,
    required this.customerId,
    required this.game,
    required this.total,
  });

  @override
  State<ReportBookingPage> createState() => _ReportBookingPageState();
}

class _ReportBookingPageState extends State<ReportBookingPage> {
  final _description = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _images = [];
  bool _submitting = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final selected = await _picker.pickMultiImage(imageQuality: 85);
        if (selected.isNotEmpty && mounted) {
          setState(() => _images.addAll(selected.take(5 - _images.length)));
        }
      } else {
        final selected = await _picker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (selected != null && mounted && _images.length < 5) {
          setState(() => _images.add(selected));
        }
      }
    } catch (error) {
      _message('Could not add image: $error');
    }
  }

  Future<void> _submit() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || currentUser.uid != widget.customerId) {
      _message('Please sign in again to report this booking.');
      return;
    }
    final details = _description.text.trim();
    if (details.isEmpty) {
      _message('Please describe what happened.');
      return;
    }
    if (details.length > 500) {
      _message('Keep your report under 500 characters.');
      return;
    }
    setState(() => _submitting = true);
    final firestore = FirebaseFirestore.instance;
    final bookingRef = firestore
        .collection('bookings')
        .doc(widget.bookingDocumentId);
    final complaintRef = firestore.collection('bookingComplaints').doc();
    final playmateRef = firestore
        .collection('playmates')
        .doc(widget.playmateId);
    final earningRef = playmateRef
        .collection('earnings')
        .doc(widget.bookingDocumentId);
    try {
      final imageUrls = <String>[];
      for (var index = 0; index < _images.length; index++) {
        final image = _images[index];
        final ref = FirebaseStorage.instance.ref().child(
          'booking_complaints/${widget.customerId}/${complaintRef.id}/$index.jpg',
        );
        await ref.putFile(File(image.path));
        imageUrls.add(await ref.getDownloadURL());
      }

      await firestore.runTransaction((transaction) async {
        final bookingSnapshot = await transaction.get(bookingRef);
        final earningSnapshot = await transaction.get(earningRef);
        if (!bookingSnapshot.exists) {
          throw StateError('Booking could not be found.');
        }
        final booking = bookingSnapshot.data()!;
        if (booking['customerId']?.toString() != currentUser.uid) {
          throw StateError('This booking does not belong to your account.');
        }
        if (booking['status']?.toString().toLowerCase() != 'completed') {
          throw StateError('Only completed bookings can be reported.');
        }
        if ((booking['complaintStatus']?.toString().isNotEmpty ?? false)) {
          throw StateError('A report has already been submitted.');
        }
        final amount = _amount(booking['total']);
        transaction.set(complaintRef, {
          'bookingDocumentId': bookingRef.id,
          'bookingId': widget.bookingId,
          'customerId': widget.customerId,
          'customerName': booking['customerName'] ?? '',
          'playmateId': widget.playmateId,
          'playmateName': widget.playmateName,
          'game': widget.game,
          'amount': amount,
          'description': details,
          'imageUrls': imageUrls,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(bookingRef, {
          'complaintStatus': 'pending',
          'complaintId': complaintRef.id,
        });
        if (earningSnapshot.exists) {
          final earning = earningSnapshot.data()!;
          if (earning['status'] != 'held_for_complaint' &&
              earning['status'] != 'refunded') {
            transaction.update(earningRef, {
              'status': 'held_for_complaint',
              'complaintId': complaintRef.id,
            });
            transaction.set(playmateRef, {
              'earningsBalance': FieldValue.increment(-amount),
              'earningsTotal': FieldValue.increment(-amount),
            }, SetOptions(merge: true));
          }
        }
      });
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report sent to the admin for review.')),
      );
    } catch (error) {
      _message('Could not submit report: $error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  double _amount(dynamic value) =>
      double.tryParse(
        (value?.toString() ?? '').replaceAll(RegExp(r'[^0-9.]'), ''),
      ) ??
      widget.total;

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4F2FF) : const Color(0xFF171B2D);
    final muted = dark ? const Color(0xFFB8B6CC) : const Color(0xFF858BA3);
    final panel = dark ? const Color(0xFF202131) : Colors.white;
    final bg = dark ? const Color(0xFF15141D) : const Color(0xFFFAFAFE);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: panel,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Report a Problem',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(17, 16, 17, 20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF242333)
                          : const Color(0xFFF1F0FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.report_gmailerrorred_rounded,
                          color: _reportPurple,
                          size: 38,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tell us what happened',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Booking ${widget.bookingId} with ${widget.playmateName}. The payment will be held while the admin reviews your report.',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Describe your issue *',
                    style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 9),
                  TextField(
                    controller: _description,
                    maxLength: 500,
                    maxLines: 7,
                    decoration: InputDecoration(
                      hintText: 'What happened with this booking?',
                      hintStyle: TextStyle(color: muted),
                      filled: true,
                      fillColor: panel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: muted.withValues(alpha: .3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Add screenshots (optional, up to 5)',
                    style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _imageAction(
                        Icons.add_photo_alternate_outlined,
                        'Add Image',
                        () => _pick(ImageSource.gallery),
                        muted,
                        panel,
                      ),
                      const SizedBox(width: 10),
                      _imageAction(
                        Icons.camera_alt_outlined,
                        'Take Photo',
                        () => _pick(ImageSource.camera),
                        muted,
                        panel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_images.isEmpty)
                    Container(
                      height: 115,
                      decoration: BoxDecoration(
                        color: panel,
                        border: Border.all(color: muted.withValues(alpha: .25)),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image_outlined, color: muted, size: 30),
                            const SizedBox(height: 5),
                            Text(
                              'No images added yet',
                              style: TextStyle(color: muted),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        for (var index = 0; index < _images.length; index++)
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_images[index].path),
                                  width: 86,
                                  height: 86,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                right: 2,
                                top: 2,
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _images.removeAt(index)),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      Icons.close,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_reportPurple, _reportBlue],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Report',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageAction(
    IconData icon,
    String label,
    VoidCallback onTap,
    Color muted,
    Color panel,
  ) => OutlinedButton(
    onPressed: _images.length >= 5 ? null : onTap,
    style: OutlinedButton.styleFrom(
      backgroundColor: panel,
      foregroundColor: _reportPurple,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      side: BorderSide(color: muted.withValues(alpha: .3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 5),
        Text(label, style: TextStyle(color: muted, fontSize: 11)),
      ],
    ),
  );
}
