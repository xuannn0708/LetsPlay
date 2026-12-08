import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

const _reportInk = Color(0xFF15192B);
const _reportMuted = Color(0xFF747B96);
const _reportPurple = Color(0xFF7040FF);
const _reportBlue = Color(0xFF08A5F8);

class ReportProblemPage extends StatefulWidget {
  const ReportProblemPage({super.key});

  @override
  State<ReportProblemPage> createState() => _ReportProblemPageState();
}

class _ReportProblemPageState extends State<ReportProblemPage> {
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _images = [];
  bool _submitting = false;
  static const _category = 'System error / bug';

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _isDark
        ? const Color(0xFF15141D)
        : const Color(0xFFFAFAFE),
    appBar: AppBar(
      backgroundColor: _isDark ? const Color(0xFF15141D) : Colors.white,
      foregroundColor: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
      surfaceTintColor: _isDark ? const Color(0xFF15141D) : Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.maybePop(context),
        icon: Icon(
          Icons.arrow_back_ios_new,
          color: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
        ),
      ),
      title: Text(
        'Report a Problem',
        style: TextStyle(
          color: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      centerTitle: true,
    ),
    body: SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: [
                _introCard(),
                const SizedBox(height: 18),
                const SizedBox(height: 18),
                Text(
                  'Describe your issue  *',
                  style: TextStyle(
                    color: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _descriptionField(),
                const SizedBox(height: 22),
                Text(
                  'Add screenshots (optional)',
                  style: TextStyle(
                    color: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _imageAction(
                      icon: Icons.add_photo_alternate_outlined,
                      label: 'Add Image',
                      onPressed: _pickImages,
                    ),
                    const SizedBox(width: 12),
                    _imageAction(
                      icon: Icons.camera_alt_outlined,
                      label: 'Take Photo',
                      onPressed: _takePhoto,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _imagePreview(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_reportPurple, _reportBlue],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextButton(
                  onPressed: _submitting ? null : _submitReport,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Report',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _introCard() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: _isDark
            ? const [Color(0xFF29233D), Color(0xFF202B3C)]
            : const [Color(0xFFF2F0FF), Color(0xFFF1F4FF)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: _isDark ? const Color(0xFF39364F) : const Color(0xFFE9E7F7),
      ),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.report_gmailerrorred_rounded,
          size: 58,
          color: _reportPurple,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell us what happened',
                style: TextStyle(
                  color: _isDark ? const Color(0xFFF4F2FF) : _reportInk,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "Describe the issue you're facing and we'll look into it as soon as possible.",
                style: TextStyle(
                  color: _isDark ? const Color(0xFFB8B6CC) : _reportMuted,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _descriptionField() => TextField(
    controller: _descriptionController,
    style: TextStyle(color: _isDark ? const Color(0xFFF4F2FF) : _reportInk),
    maxLength: 500,
    maxLines: 6,
    minLines: 6,
    textAlignVertical: TextAlignVertical.top,
    decoration: InputDecoration(
      hintText: 'What on your mind?',
      hintStyle: TextStyle(
        color: _isDark ? const Color(0xFF9B99AE) : _reportMuted,
        fontSize: 16,
      ),
      counterStyle: TextStyle(
        color: _isDark ? const Color(0xFF9B99AE) : _reportMuted,
        fontSize: 13,
      ),
      filled: true,
      fillColor: _isDark ? const Color(0xFF202131) : Colors.white,
      contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: _isDark ? const Color(0xFF39384E) : const Color(0xFFE2E5F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _reportPurple, width: 1.5),
      ),
    ),
  );

  Widget _imageAction({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => SizedBox(
    width: 112,
    height: 92,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: _reportPurple,
        backgroundColor: _isDark ? const Color(0xFF202131) : Colors.white,
        side: BorderSide(
          color: _isDark ? const Color(0xFF47465B) : const Color(0xFFCFD3E5),
          width: 1.3,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: _isDark ? const Color(0xFFB8B6CC) : _reportMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _imagePreview() => Container(
    height: 176,
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: _isDark ? const Color(0xFF202131) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: _isDark ? const Color(0xFF39384E) : const Color(0xFFE2E5F0),
      ),
    ),
    child: _images.isEmpty
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_outlined, color: Color(0xFFB9BED2), size: 48),
              SizedBox(height: 8),
              Text(
                'No images added yet',
                style: TextStyle(
                  color: _isDark ? const Color(0xFFB8B6CC) : _reportMuted,
                  fontSize: 14,
                ),
              ),
            ],
          )
        : GridView.builder(
            itemCount: _images.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) => Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_images[index].path),
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 3,
                  right: 3,
                  child: GestureDetector(
                    onTap: () => setState(() => _images.removeAt(index)),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
  );

  Future<void> _pickImages() async {
    try {
      final images = await _picker.pickMultiImage(imageQuality: 85);
      if (!mounted || images.isEmpty) return;
      setState(() {
        _images.addAll(images.take(5 - _images.length));
      });
    } catch (error) {
      _showPickerError(error);
    }
  }

  Future<void> _takePhoto() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (!mounted || image == null || _images.length >= 5) return;
      setState(() => _images.add(image));
    } catch (error) {
      _showPickerError(error);
    }
  }

  void _showPickerError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not add image: $error')));
  }

  Future<void> _submitReport() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to submit a report.')),
      );
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe the issue first.')),
      );
      return;
    }
    setState(() => _submitting = true);
    final report = FirebaseFirestore.instance.collection('systemReports').doc();
    try {
      final imageUrls = <String>[];
      for (var index = 0; index < _images.length; index++) {
        final image = _images[index];
        final extension = image.path.split('.').last.toLowerCase();
        final contentType = switch (extension) {
          'png' => 'image/png',
          'webp' => 'image/webp',
          'gif' => 'image/gif',
          'heic' || 'heif' => 'image/heic',
          _ => 'image/jpeg',
        };
        final reference = FirebaseStorage.instance.ref().child(
          'system_reports/${currentUser.uid}/${report.id}/$index.$extension',
        );
        await reference.putFile(
          File(image.path),
          SettableMetadata(contentType: contentType),
        );
        imageUrls.add(await reference.getDownloadURL());
      }
      await report.set({
        'reporterId': currentUser.uid,
        'reporterName': currentUser.displayName ?? '',
        'reporterEmail': currentUser.email ?? '',
        'category': _category,
        'description': _descriptionController.text.trim(),
        'imageUrls': imageUrls,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your report was sent to the admin.')),
      );
      Navigator.of(context).maybePop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit report: $error')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
