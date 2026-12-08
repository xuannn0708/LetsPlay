part of 'user_post_page.dart';

class _CreatePostPage extends StatefulWidget {
  const _CreatePostPage({required this.authorName, this.authorImageUrl});

  final String authorName;
  final String? authorImageUrl;

  @override
  State<_CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<_CreatePostPage> {
  final _captionController = TextEditingController();
  final List<Uint8List> _images = [];
  bool _publishing = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final pickedImages = await ImagePicker().pickMultiImage();
        if (pickedImages.isEmpty) return;
        final bytes = await Future.wait<Uint8List>(
          pickedImages.map((image) => image.readAsBytes()),
        );
        if (mounted) setState(() => _images.addAll(bytes));
      } else {
        final image = await ImagePicker().pickImage(source: source);
        if (image == null) return;
        final bytes = await image.readAsBytes();
        if (mounted) setState(() => _images.add(bytes));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the camera or gallery.')),
      );
    }
  }

  Future<void> _publish() async {
    final caption = _captionController.text.trim();
    if (caption.isEmpty && _images.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _publishing = true);
    try {
      final firestore = FirebaseFirestore.instance;
      final postReference = firestore.collection('posts').doc();
      final imageUrls = <String>[];
      for (var index = 0; index < _images.length; index++) {
        final imageReference = FirebaseStorage.instance.ref().child(
          'posts/${user.uid}/${postReference.id}/image_$index.jpg',
        );
        await imageReference.putData(
          _images[index],
          SettableMetadata(contentType: 'image/jpeg'),
        );
        imageUrls.add(await imageReference.getDownloadURL());
      }
      await postReference.set({
        'authorId': user.uid,
        'authorName': widget.authorName,
        'authorImageUrl': widget.authorImageUrl,
        'caption': caption,
        'imageUrls': imageUrls,
        'likes': 0,
        'comments': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _publishing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not publish post: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: _postInk),
        ),
        title: const Text(
          'Create Post',
          style: TextStyle(
            color: _postInk,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _publishing ? null : _publish,
            child: _publishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Post',
                    style: TextStyle(
                      color: _postPurple,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 21,
                        backgroundColor: const Color(0xFFEDEEF4),
                        backgroundImage: widget.authorImageUrl == null
                            ? null
                            : CachedNetworkImageProvider(
                                widget.authorImageUrl!,
                              ),
                        child: widget.authorImageUrl == null
                            ? Text(
                                widget.authorName.isEmpty
                                    ? 'P'
                                    : widget.authorName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: _postInk,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.authorName,
                        style: const TextStyle(
                          color: _postInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _captionController,
                    autofocus: true,
                    minLines: 5,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: 'What would you like to share?',
                      hintStyle: TextStyle(color: _postMuted),
                      border: InputBorder.none,
                    ),
                  ),
                  if (_images.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Photos (${_images.length})',
                        style: const TextStyle(
                          color: _postMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 104,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _images.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) => ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 104,
                            height: 104,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(_images[index], fit: BoxFit.cover),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: IconButton.filledTonal(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () =>
                                        setState(() => _images.removeAt(index)),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 17,
                                    ),
                                    tooltip: 'Remove photo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Gallery'),
                    style: TextButton.styleFrom(foregroundColor: _postPurple),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                    style: TextButton.styleFrom(foregroundColor: _postPurple),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
