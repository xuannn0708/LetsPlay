// ignore_for_file: avoid_print, use_build_context_synchronously, avoid_unnecessary_containers

import 'dart:io';
import 'dart:ui';
import 'package:letsplay/components/toast.dart';
import 'package:letsplay/user/screen/change_password_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UProfile2Page extends StatefulWidget {
  const UProfile2Page({super.key});

  @override
  State<UProfile2Page> createState() => _UProfile2PageState();
}

class _UProfile2PageState extends State<UProfile2Page> {
  final User? user = FirebaseAuth.instance.currentUser;

  final _firestore = FirebaseFirestore.instance;

  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController nController = TextEditingController();
  final TextEditingController eController = TextEditingController();
  final TextEditingController pController = TextEditingController();
  final TextEditingController dController = TextEditingController();
  final TextEditingController aController = TextEditingController();

  bool _initialized = false;
  bool _isPickingProfileImage = false;
  static const _pendingPhotoFieldKey = 'pending_profile_photo_field';

  String _originalName = '';
  String _originalEmail = '';
  String _originalPhone = '';
  String _originalDate = '';
  String _originalBio = '';

  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _userDocumentStream;
  // late final Stream<QuerySnapshot<Map<String, dynamic>>> _userQueryStream;

  // deleteImage
  Future<void> _deleteProfilePicture(
    Map<String, dynamic> data, {
    required String imageField,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    final storedImage = data[imageField];
    final isLegacyCover = imageField == 'coverImage' && storedImage == null;
    final imageValue = isLegacyCover ? data['profileImage'] : storedImage;
    final imageUrl = _getImageUrl(imageValue);
    if (imageUrl == null && !isLegacyCover) return;

    final cancel = Toast.showLoadingToast(context);

    try {
      if (!isLegacyCover && imageUrl != null && imageUrl.isNotEmpty) {
        try {
          await FirebaseStorage.instance.refFromURL(imageUrl).delete();
        } catch (e) {
          debugPrint("Storage delete failed: $e");
        }
      }

      await _firestore.collection('users').doc(currentUser.uid).update({
        imageField: FieldValue.delete(),
        if (imageField == 'coverImage') 'coverImageRemoved': true,
      });
      if (imageField == 'profileImage') {
        await currentUser.updatePhotoURL(null);
      }

      if (mounted) {
        Toast.showSuccess("Photo removed", context, const Icon(Icons.done));
      }
    } catch (e) {
      debugPrint("Delete profile error: $e");
    } finally {
      cancel();
    }
  }

  // open camera
  Future<void> _changeProfileCamera(String imageField) =>
      _pickAndUploadProfileImage(ImageSource.camera, imageField);

  // open image picker
  Future<void> _changeProfileImage(String imageField) =>
      _pickAndUploadProfileImage(ImageSource.gallery, imageField);

  Future<void> _pickAndUploadProfileImage(
    ImageSource source,
    String imageField,
  ) async {
    if (_isPickingProfileImage) return;
    _isPickingProfileImage = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pendingPhotoFieldKey, imageField);
      final pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (pickedImage == null || !mounted) return;

      await _cropAndUploadProfileImage(pickedImage, imageField);
    } catch (e) {
      debugPrint('Profile photo selection failed: $e');
      if (mounted) {
        Toast.showError(
          'Could not select or upload photo. Please try again.',
          context,
          const Icon(Icons.error_outline),
        );
      }
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingPhotoFieldKey);
      _isPickingProfileImage = false;
    }
  }

  Future<void> _cropAndUploadProfileImage(
    XFile pickedImage,
    String imageField,
  ) async {
    // Cover photos can be wide or square, so keep their original proportions.
    if (imageField == 'coverImage') {
      final imageFile = File(pickedImage.path);
      if (!await imageFile.exists()) {
        throw Exception('The selected photo could not be opened.');
      }
      await _uploadProfileImage(imageFile, imageField);
      return;
    }

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedImage.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Profile Photo',
          toolbarColor: const Color(0xFF7040FF),
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          cropStyle: CropStyle.circle,
        ),
        IOSUiSettings(
          title: 'Crop Profile Photo',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          cropStyle: CropStyle.circle,
        ),
      ],
    );
    if (croppedFile == null || !mounted) return;

    final imageFile = File(croppedFile.path);
    if (!await imageFile.exists()) {
      throw Exception('The selected photo could not be opened.');
    }
    await _uploadProfileImage(imageFile, imageField);
  }

  // Android may destroy MainActivity while the camera/gallery is open. Recover
  // its result when this screen is opened again instead of losing the selection.
  Future<void> _retrieveLostProfileImage() async {
    if (_isPickingProfileImage) return;
    _isPickingProfileImage = true;
    try {
      final response = await _imagePicker.retrieveLostData();
      if (response.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_pendingPhotoFieldKey);
        return;
      }

      final recoveredImage =
          response.file ??
          (response.files?.isNotEmpty == true ? response.files!.first : null);
      if (recoveredImage == null) {
        debugPrint(
          'Image picker could not recover its result: ${response.exception}',
        );
        return;
      }
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final imageField =
          prefs.getString(_pendingPhotoFieldKey) ?? 'profileImage';
      await _cropAndUploadProfileImage(recoveredImage, imageField);
    } catch (e) {
      debugPrint('Could not recover selected profile photo: $e');
      if (mounted) {
        Toast.showError(
          'Could not recover the selected photo. Please choose it again.',
          context,
          const Icon(Icons.error_outline),
        );
      }
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingPhotoFieldKey);
      _isPickingProfileImage = false;
    }
  }

  // upload to firestore and firebase storage
  Future<void> _uploadProfileImage(File imageFile, String imageField) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final cancel = Toast.showLoadingToast(context);

    try {
      final uid = currentUser.uid;

      final fileName = imageField == 'coverImage' ? 'cover.jpg' : 'profile.jpg';

      // storage path
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profileImage')
          .child(uid)
          .child(fileName);

      // then upload storage
      await storageRef.putFile(imageFile);

      // get dowloadurl
      final downloadUrl = await storageRef.getDownloadURL();

      //update to firestore
      await _firestore.collection("users").doc(uid).update({
        imageField: {'url': downloadUrl, 'path': 'profileImage/$uid/$fileName'},
        if (imageField == 'coverImage')
          'coverImageRemoved': FieldValue.delete(),
      });
      if (imageField == 'profileImage') {
        await currentUser.updatePhotoURL(downloadUrl);
      }

      if (!mounted) return;
      Toast.showSuccess(
        'Profile photo updated',
        context,
        const Icon(Icons.done),
      );
    } catch (e) {
      debugPrint('Profile photo upload failed: $e');
      if (mounted) {
        Toast.showError(
          'Could not upload photo. Please try again.',
          context,
          const Icon(Icons.error_outline),
        );
      }
    } finally {
      cancel();
    }
  }

  //show bottom sheet
  String? _getImageUrl(Object? imageValue) {
    if (imageValue is Map) return imageValue['url']?.toString();
    if (imageValue is String && imageValue.isNotEmpty) return imageValue;
    return null;
  }

  Object? _imageForField(Map<String, dynamic> data, String imageField) {
    if (imageField == 'coverImage') {
      if (data['coverImageRemoved'] == true) return null;
      return data['coverImage'] ?? data['profileImage'];
    }
    return data[imageField];
  }

  Future<void> _showBottomSheet(
    Map<String, dynamic> data, {
    required String imageField,
  }) async {
    final imageUrl = _getImageUrl(_imageForField(data, imageField));
    final hasImage = imageUrl != null;

    await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final theme = Theme.of(context).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: theme.surface.withValues(alpha: 0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: theme.outline.withValues(alpha: 0.12)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 2,
                    decoration: BoxDecoration(
                      color: theme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    imageField == 'coverImage'
                        ? 'Cover Photo'
                        : 'Profile Photo',
                    style: TextStyle(
                      fontSize: 18,
                      color: theme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // choose gallery
                  _profieImageOtionTitle(
                    icon: Icons.photo_library_outlined,
                    title: 'Choose from Gallery',
                    onTap: () {
                      Navigator.pop(context);
                      _changeProfileImage(imageField);
                    },
                  ),

                  // choose camera
                  _profieImageOtionTitle(
                    icon: Icons.camera_alt_outlined,
                    title: 'Take a Photo',
                    onTap: () {
                      Navigator.pop(context);
                      _changeProfileCamera(imageField);
                    },
                  ),

                  // choose delete
                  if (hasImage)
                    _profieImageOtionTitle(
                      icon: Icons.delete_outline_rounded,
                      title: "Remove Picture",
                      onTap: () async {
                        Navigator.pop(context);
                        await _deleteProfilePicture(
                          data,
                          imageField: imageField,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // update information
  Future<void> _update() async {
    final currenctuser = FirebaseAuth.instance.currentUser;

    final currentName = nController.text.trim();
    final currentEmail = eController.text.trim();
    final currentPhone = pController.text.trim();
    final currentDate = dController.text.trim();
    final currentBio = aController.text.trim();

    if (currentName.isEmpty ||
        currentEmail.isEmpty ||
        currentPhone.isEmpty ||
        currentDate.isEmpty) {
      Toast.showError(
        "Please enter all information",
        context,
        Icon(Icons.error),
      );
      return;
    }

    if (currentName == _originalName &&
        currentEmail == _originalEmail &&
        currentPhone == _originalPhone &&
        currentDate == _originalDate &&
        currentBio == _originalBio) {
      Toast.showError("Nothing changed", context, Icon(Icons.error));
      return;
    }
    final cancel = Toast.showLoadingToast(context);
    try {
      if (currentPhone == 'Please set' || currentDate == 'Please set') {
        Toast.showError(
          "Please set miss information",
          context,
          Icon(Icons.error),
        );
        return;
      } else {
        await _firestore.collection("users").doc(currenctuser!.uid).update({
          'userName': currentName,
          'email': currentEmail,
          'phone': currentPhone,
          'dateofbirth': currentDate,
          'discord': currentBio,
        });
        Toast.showSuccess("Update Success", context, Icon(Icons.done));

        // Update our original values
        _originalName = currentName;
        _originalEmail = currentEmail;
        _originalPhone = currentPhone;
        _originalDate = currentDate;
        _originalBio = currentBio;
      }
    } catch (e) {
      if (!mounted) return;

      Toast.showError("Update Failed: $e", context, Icon(Icons.error));
    } finally {
      cancel();
    }
  }

  // create profileImage option title Widget
  Widget _profieImageOtionTitle({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      splashColor: theme.primary,
      highlightColor: theme.primary,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Row(
          children: [
            Container(child: Icon(icon, color: theme.primary, size: 25)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: theme.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 3),
                ],
              ),
            ),

            Icon(Icons.chevron_right_rounded, color: theme.primary),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retrieveLostProfileImage();
    });

    //init one user document
    _userDocumentStream = _firestore
        .collection("users")
        .doc(user!.uid)
        .snapshots();

    //init all user document
    // _userQueryStream = _firestore.collection("users").snapshots();
  }

  @override
  void dispose() {
    super.dispose();
    nController.dispose();
    eController.dispose();
    pController.dispose();
    dController.dispose();
    aController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context);
    final theme = appTheme.colorScheme;
    final isDark = appTheme.brightness == Brightness.dark;
    final coverPlaceholder = isDark
        ? theme.surfaceContainerHigh
        : const Color(0xFFF0EAFF);
    final avatarPlaceholder = isDark
        ? theme.primaryFixed
        : const Color(0xFFF0EAFF);
    // final screenWidth = MediaQuery.of(context).size.width;
    // final itemWidth = (screenWidth - 16 * 2 - 4 * 8) / 4;

    return Scaffold(
      backgroundColor: appTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        // backgroundColor: theme.surface,
        backgroundColor: const Color.fromARGB(0, 0, 0, 0),
        foregroundColor: theme.primary,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 75,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),
        title: Text(
          "Edit Profile",
          style: TextStyle(color: theme.primary, fontWeight: FontWeight.bold),
        ),
        systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
            child: Container(
              decoration: BoxDecoration(
                color: theme.surface.withValues(alpha: 0),
                border: Border(
                  bottom: BorderSide(
                    color: theme.outlineVariant.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: StreamBuilder(
            stream: _userDocumentStream,
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (userSnapshot.hasError) {
                return Center(child: Text("${userSnapshot.error}"));
              }

              if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                return const Center(child: Text("User not found"));
              }

              final data = userSnapshot.data?.data() ?? {};

              final profileImageUrl = _getImageUrl(data['profileImage']);
              final coverImageUrl = _getImageUrl(
                _imageForField(data, 'coverImage'),
              );
              final hasProfileImage = profileImageUrl != null;
              final hasCoverImage = coverImageUrl != null;

              //initialized information data
              if (!_initialized) {
                // save original values
                _originalName = data['userName'] ?? '';
                _originalEmail = data['email'] ?? '';
                _originalPhone = data['phone'] ?? '';
                _originalDate = data['dateofbirth'] ?? '';
                _originalBio = data['discord'] ?? data['bio'] ?? '';

                pController.text = _originalPhone.isEmpty
                    ? 'Please set'
                    : _originalPhone;

                dController.text = _originalDate.isEmpty
                    ? 'Please set'
                    : _originalDate;

                aController.text = _originalBio;

                nController.text = _originalName;
                eController.text = _originalEmail;

                _initialized = true;
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: SizedBox(
                        height: 260,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: 205,
                              child: GestureDetector(
                                onTap: () => _showBottomSheet(
                                  data,
                                  imageField: 'coverImage',
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: hasCoverImage
                                      ? Container(
                                          color: coverPlaceholder,
                                          alignment: Alignment.center,
                                          child: CachedNetworkImage(
                                            imageUrl: coverImageUrl,
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.cover,
                                            memCacheWidth: 900,
                                            placeholder: (context, url) =>
                                                const SizedBox.shrink(),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(
                                                      Icons
                                                          .image_not_supported_outlined,
                                                      color: Color(0xFF858BA9),
                                                    ),
                                          ),
                                        )
                                      : Container(
                                          color: coverPlaceholder,
                                          child: Icon(
                                            Icons.person_rounded,
                                            size: 70,
                                            color: theme.primary,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 14,
                              right: 14,
                              child: Material(
                                color: Colors.black.withValues(alpha: .48),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _showBottomSheet(
                                    data,
                                    imageField: 'coverImage',
                                  ),
                                  child: const SizedBox(
                                    width: 42,
                                    height: 42,
                                    child: Icon(
                                      Icons.camera_alt_outlined,
                                      color: Colors.white,
                                      size: 21,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              top: 162,
                              child: GestureDetector(
                                onTap: () => _showBottomSheet(
                                  data,
                                  imageField: 'profileImage',
                                ),
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: appTheme.scaffoldBackgroundColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: ClipOval(
                                    child: hasProfileImage
                                        ? CachedNetworkImage(
                                            imageUrl: profileImageUrl,
                                            fit: BoxFit.cover,
                                            memCacheWidth: 300,
                                            memCacheHeight: 300,
                                          )
                                        : Container(
                                            color: avatarPlaceholder,
                                            child: Icon(
                                              Icons.person_rounded,
                                              size: 60,
                                              color: theme.primary,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 122,
                              right: 6,
                              top: 210,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (data['userName'] as String?)?.isNotEmpty ==
                                            true
                                        ? data['userName'] as String
                                        : 'Your Profile',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: theme.primary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // first container--------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.onPrimary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.outlineVariant.withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withValues(alpha: 0.12),
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 10,
                          ),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                //update information details---------------------------------------------

                                // name textField--------------------------------------------------
                                TextField(
                                  controller: nController,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                      size: 25,
                                    ),
                                    prefix: SizedBox(
                                      width: 120,
                                      child: Text(
                                        "Full Name",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    label: Text(
                                      "Full Name",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                // email textField--------------------------------------------------
                                TextField(
                                  controller: eController,
                                  readOnly: true,

                                  decoration: InputDecoration(
                                    fillColor: isDark
                                        ? theme.surfaceContainerHigh
                                        : Colors.grey.withValues(alpha: 0.12),
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                      size: 25,
                                    ),
                                    prefix: SizedBox(
                                      width: 120,
                                      child: Text(
                                        "Email Address",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    label: Text(
                                      "Email Address",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                  ),
                                ),

                                const SizedBox(height: 5),
                                // phone textField--------------------------------------------------
                                TextField(
                                  controller: pController,
                                  onTap: () {
                                    if (pController.text == 'Please set') {
                                      pController.clear();
                                    }
                                  },
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.phone_android_outlined,
                                      size: 25,
                                    ),
                                    prefix: SizedBox(
                                      width: 120,
                                      child: Text(
                                        "Phone Number",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    label: Text(
                                      "Phone Number",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                  ),
                                ),

                                const SizedBox(height: 5),
                                // date of birth textField--------------------------------------------------
                                TextField(
                                  controller: dController,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.cake_outlined,
                                      size: 25,
                                    ),
                                    prefix: SizedBox(
                                      width: 120,
                                      child: Text(
                                        "Date of Birth",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    label: Text(
                                      "Date of Birth",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () async {
                                        final DateTime? pickedDate =
                                            await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime.now(),
                                            );

                                        if (pickedDate != null) {
                                          setState(() {
                                            dController.text =
                                                "${pickedDate.day.toString().padLeft(2, '0')}/"
                                                "${pickedDate.month.toString().padLeft(2, '0')}/"
                                                "${pickedDate.year}";
                                          });
                                        }
                                      },
                                      icon: Icon(Icons.date_range_outlined),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                // Discord textField--------------------------------------------------
                                TextField(
                                  controller: aController,
                                  minLines: 1,
                                  maxLines: 1,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.edit_note_rounded,
                                      size: 25,
                                    ),
                                    prefix: SizedBox(
                                      width: 120,
                                      child: Text(
                                        "Discord",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    label: Text(
                                      "Discord",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.never,
                                  ),
                                ),

                                const SizedBox(height: 5),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Second Text--------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        "Password Setting",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.primary,
                        ),
                      ),
                    ),

                    // third container--------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.onPrimary,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.outlineVariant.withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withValues(alpha: 0.12),
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 10,
                          ),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                        builder: (_) =>
                                            ChangePasswordPage(data: data),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.lock_outlined,
                                        size: 25,
                                        color: theme.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          "Change Password",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            color: theme.primary,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 25,
                                        color: theme.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // fourth Button--------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        width: double.infinity,
                        height: 55,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7040FF), Color(0xFF218BF3)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          onPressed: _update,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            "Save Change",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
