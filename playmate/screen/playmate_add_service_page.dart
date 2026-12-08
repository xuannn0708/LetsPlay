import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:letsplay/components/playmate_navigation_bar.dart';

const _ink = Color(0xFF171B2D);
const _muted = Color(0xFF858BA3);
const _purple = Color(0xFF7040FF);
const _blue = Color(0xFF218BF3);
const _border = Color(0xFFE0E3EF);
const _games = [
  'Mobile Legends',
  'Honor of Kings',
  'PUBG Mobile',
  'Valorant',
  'Delta Force',
];
const _serviceTypes = ['Rank Boosting', 'Casual Play', 'Coaching', 'Others'];
const _durations = ['30 minutes', '1 hour', '2 hours', '3 hours'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class PlaymateAddServicePage extends StatefulWidget {
  const PlaymateAddServicePage({
    super.key,
    this.onNavigate,
    this.service,
    this.navigationPopCount = 2,
  });

  final ValueChanged<int>? onNavigate;
  final QueryDocumentSnapshot<Map<String, dynamic>>? service;
  final int navigationPopCount;

  @override
  State<PlaymateAddServicePage> createState() => _PlaymateAddServicePageState();
}

class _PlaymateAddServicePageState extends State<PlaymateAddServicePage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _newImages = [];
  final List<String> _existingImages = [];
  final Set<String> _availableDays = {};

  String? _selectedGame;
  String _selectedServiceType = 'Rank Boosting';
  String? _selectedDuration;
  TimeOfDay? _availableFrom;
  TimeOfDay? _availableTo;
  bool _saving = false;

  bool get _isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();
    final data = widget.service?.data();
    if (data == null) return;

    final game = data['brand']?.toString();
    _selectedGame = _games.contains(game) ? game : null;
    final storedType =
        data['serviceType']?.toString() ?? data['subCategoryName']?.toString();
    final normalizedType = storedType == 'Play with Me'
        ? 'Casual Play'
        : storedType;
    if (normalizedType != null && _serviceTypes.contains(normalizedType)) {
      _selectedServiceType = normalizedType;
    }
    _nameController.text = data['name']?.toString() ?? '';
    _descriptionController.text = data['description']?.toString() ?? '';
    final price = data['minPrice'] ?? data['price'];
    if (price is num) _priceController.text = price.toString();

    final duration = data['duration']?.toString();
    if (duration != null && _durations.contains(duration)) {
      _selectedDuration = duration;
    } else if (duration != null && duration.isNotEmpty) {
      _selectedDuration = duration;
    }

    final days = data['availableDays'];
    if (days is List) _availableDays.addAll(days.whereType<String>());
    _availableFrom = _parseStoredTime(data['availableFrom']);
    _availableTo = _parseStoredTime(data['availableTo']);
    final images = data['images'];
    if (images is List) _existingImages.addAll(images.whereType<String>());
    if (_existingImages.isEmpty && data['coverImage'] is String) {
      _existingImages.add(data['coverImage'] as String);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark ? const Color(0xFF15141D) : Colors.white;
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: pageColor,
        foregroundColor: isDark ? const Color(0xFFF4F2FF) : _ink,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Service' : 'Add Service',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        children: [
          _fieldLabel('Select Game', required: true),
          const SizedBox(height: 7),
          _gameDropdown(),
          const SizedBox(height: 17),
          _fieldLabel('Service Title', required: true),
          const SizedBox(height: 7),
          TextField(
            controller: _nameController,
            style: TextStyle(color: isDark ? const Color(0xFFF4F2FF) : _ink),
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              'e.g. Rank Boosting, Casual Play, Coaching',
            ),
          ),
          const SizedBox(height: 4),
          _fieldLabel('Category', required: true),
          const SizedBox(height: 7),
          _categoryChips(),
          const SizedBox(height: 17),
          _fieldLabel('Description', required: true),
          const SizedBox(height: 7),
          TextField(
            controller: _descriptionController,
            style: TextStyle(color: isDark ? const Color(0xFFF4F2FF) : _ink),
            maxLength: 500,
            maxLines: 4,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              'Describe your service, what you will do, and any important details...',
            ),
          ),
          const SizedBox(height: 4),
          _fieldLabel('Images (Optional)'),
          const SizedBox(height: 8),
          _imagePickerRow(),
          const SizedBox(height: 5),
          Text(
            'You can add up to 5 images. JPG, PNG',
            style: TextStyle(
              color: isDark ? const Color(0xFFB8B6CC) : _muted,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Price (RM)', required: true),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _priceController,
                      style: TextStyle(
                        color: isDark ? const Color(0xFFF4F2FF) : _ink,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      decoration: _inputDecoration('RM 0.00'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Service Duration', required: true),
                    const SizedBox(height: 7),
                    _durationDropdown(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          _fieldLabel('Availability', required: true),
          const SizedBox(height: 7),
          _availabilityDays(),
          const SizedBox(height: 15),
          _fieldLabel('Available Time', required: true),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('From'),
                    const SizedBox(height: 6),
                    _timePickerField(
                      value: _availableFrom,
                      hint: 'Start time',
                      onTap: () => _pickAvailabilityTime(isStart: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('To'),
                    const SizedBox(height: 6),
                    _timePickerField(
                      value: _availableTo,
                      hint: 'End time',
                      onTap: () => _pickAvailabilityTime(isStart: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 7, 16, 10),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_purple, _blue]),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: FilledButton(
                    onPressed: _saving ? null : _saveService,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Create Service',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          PlaymateNavigationBarPage(
            currentIndex: 0,
            onDestinationSelected: _selectTab,
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, {bool required = false}) => RichText(
    text: TextSpan(
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFF0EDFF)
            : _ink,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      children: [
        TextSpan(text: label),
        if (required)
          const TextSpan(
            text: ' *',
            style: TextStyle(color: Color(0xFFED3B58)),
          ),
      ],
    ),
  );

  InputDecoration _inputDecoration(String hint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? const Color(0xFF39384E) : _border;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? const Color(0xFF9B99AE) : _muted,
        fontSize: 12,
      ),
      counterStyle: TextStyle(
        color: isDark ? const Color(0xFF9B99AE) : _muted,
        fontSize: 10,
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF202131) : const Color(0xFFFCFCFE),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _purple),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: outline),
      ),
    );
  }

  Widget _gameDropdown() => DropdownButtonFormField<String>(
    initialValue: _selectedGame,
    isExpanded: true,
    icon: Icon(
      Icons.keyboard_arrow_down_rounded,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFCFCDDA)
          : _ink,
    ),
    style: TextStyle(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFF4F2FF)
          : _ink,
    ),
    decoration: _inputDecoration('Choose a game').copyWith(
      prefixIcon: const Icon(Icons.videogame_asset_outlined, color: _purple),
    ),
    items: _games
        .map((game) => DropdownMenuItem(value: game, child: Text(game)))
        .toList(),
    onChanged: (value) => setState(() => _selectedGame = value),
  );

  Widget _categoryChips() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: _serviceTypes.map((type) {
        final selected = type == _selectedServiceType;
        return ChoiceChip(
          label: Text(type),
          selected: selected,
          onSelected: (_) => setState(() => _selectedServiceType = type),
          showCheckmark: false,
          labelStyle: TextStyle(
            color: selected
                ? (isDark ? const Color(0xFFC0AEFF) : _purple)
                : (isDark ? const Color(0xFFE1DFEA) : _ink),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: isDark ? const Color(0xFF202131) : Colors.white,
          selectedColor: isDark
              ? const Color(0xFF322A4D)
              : const Color(0xFFF0EAFF),
          side: BorderSide(
            color: selected
                ? _purple
                : isDark
                ? const Color(0xFF39384E)
                : _border,
          ),
          shape: const StadiumBorder(),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }

  Widget _durationDropdown() => DropdownButtonFormField<String>(
    initialValue: _selectedDuration,
    isExpanded: true,
    icon: Icon(
      Icons.keyboard_arrow_down_rounded,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFB8B6CC)
          : _muted,
    ),
    style: TextStyle(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFF4F2FF)
          : _ink,
    ),
    decoration: _inputDecoration('Select duration'),
    items:
        [
              ..._durations,
              if (_selectedDuration != null &&
                  !_durations.contains(_selectedDuration))
                _selectedDuration!,
            ]
            .map(
              (duration) =>
                  DropdownMenuItem(value: duration, child: Text(duration)),
            )
            .toList(),
    onChanged: (value) => setState(() => _selectedDuration = value),
  );

  Widget _availabilityDays() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: _days.map((day) {
        final selected = _availableDays.contains(day);
        return FilterChip(
          label: Text(day),
          selected: selected,
          onSelected: (value) => setState(() {
            if (value) {
              _availableDays.add(day);
            } else {
              _availableDays.remove(day);
            }
          }),
          showCheckmark: false,
          labelStyle: TextStyle(
            color: selected
                ? Colors.white
                : isDark
                ? const Color(0xFFE1DFEA)
                : _ink,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: isDark ? const Color(0xFF202131) : Colors.white,
          selectedColor: _purple,
          side: BorderSide(
            color: selected
                ? _purple
                : isDark
                ? const Color(0xFF39384E)
                : _border,
          ),
          shape: const StadiumBorder(),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }

  Widget _timePickerField({
    required TimeOfDay? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202131) : const Color(0xFFFCFCFE),
          border: Border.all(color: isDark ? const Color(0xFF39384E) : _border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_rounded, color: _purple, size: 17),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                value?.format(context) ?? hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: value == null
                      ? (isDark ? const Color(0xFF9B99AE) : _muted)
                      : (isDark ? const Color(0xFFF4F2FF) : _ink),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvailabilityTime({required bool isStart}) async {
    final initialTime = isStart
        ? (_availableFrom ?? const TimeOfDay(hour: 9, minute: 0))
        : (_availableTo ?? _defaultEndTime());
    final selected = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isStart) {
        _availableFrom = selected;
      } else {
        _availableTo = selected;
      }
    });
  }

  TimeOfDay _defaultEndTime() {
    final start = _availableFrom;
    if (start == null) return const TimeOfDay(hour: 17, minute: 0);
    if (start.hour == 23) return const TimeOfDay(hour: 23, minute: 59);
    return TimeOfDay(hour: start.hour + 1, minute: start.minute);
  }

  TimeOfDay? _parseStoredTime(Object? value) {
    if (value is! String) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _storeTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  int _minutesSinceMidnight(TimeOfDay time) => time.hour * 60 + time.minute;

  Widget _imagePickerRow() {
    final count = _existingImages.length + _newImages.length;
    final showAdd = count < 5;
    final slotCount = showAdd ? (count > 3 ? count : 3) : 5;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        if (showAdd) _addImageTile(),
        for (var index = 0; index < slotCount; index++)
          if (index < _existingImages.length)
            _imageTile(
              Image.network(
                _existingImages[index],
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _imagePlaceholder(context),
              ),
              onRemove: () => setState(() => _existingImages.removeAt(index)),
            )
          else if (index - _existingImages.length < _newImages.length)
            _imageTile(
              Image.file(
                File(_newImages[index - _existingImages.length].path),
                fit: BoxFit.cover,
              ),
              onRemove: () => setState(
                () => _newImages.removeAt(index - _existingImages.length),
              ),
            )
          else
            _imageTile(_imagePlaceholder(context), onTap: _pickImages),
      ],
    );
  }

  Widget _addImageTile() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: _pickImages,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202131) : const Color(0xFFFCFCFE),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isDark ? const Color(0xFF39384E) : const Color(0xFFD9DDEC),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: _purple, size: 23),
            SizedBox(height: 2),
            Text(
              'Add Image',
              style: const TextStyle(color: _purple, fontSize: 9, height: 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageTile(
    Widget child, {
    VoidCallback? onRemove,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 70,
        height: 70,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202131) : const Color(0xFFF5F6F9),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isDark ? const Color(0xFF39384E) : const Color(0xFFE8EAF0),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (onRemove != null)
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 13,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(BuildContext context) => Center(
    child: Icon(
      Icons.image_outlined,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF9B99AE)
          : const Color(0xFFAAB0C0),
      size: 22,
    ),
  );

  Future<void> _pickImages() async {
    final remaining = 5 - _existingImages.length - _newImages.length;
    if (remaining <= 0) return;
    try {
      final files = await _picker.pickMultiImage(
        imageQuality: 88,
        limit: remaining,
      );
      if (!mounted || files.isEmpty) return;
      setState(() => _newImages.addAll(files.take(remaining)));
    } catch (error) {
      _showMessage('Could not select images: $error');
    }
  }

  Future<void> _saveService() async {
    final user = FirebaseAuth.instance.currentUser;
    final title = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.tryParse(_priceController.text.trim());

    if (user == null) {
      _showMessage('Please sign in before saving a service.');
      return;
    }
    if (_availableFrom == null || _availableTo == null) {
      _showMessage('Choose both a start time and an end time.');
      return;
    }
    if (_minutesSinceMidnight(_availableTo!) <=
        _minutesSinceMidnight(_availableFrom!)) {
      _showMessage('End time must be later than start time.');
      return;
    }
    if (_selectedGame == null ||
        title.isEmpty ||
        description.isEmpty ||
        price == null ||
        price <= 0 ||
        _selectedDuration == null ||
        _availableDays.isEmpty) {
      _showMessage('Complete all required fields and choose available days.');
      return;
    }

    setState(() => _saving = true);
    try {
      final firestore = FirebaseFirestore.instance;
      final storage = FirebaseStorage.instance;
      final ref =
          widget.service?.reference ?? firestore.collection('services').doc();
      final imageUrls = [..._existingImages];

      for (var index = 0; index < _newImages.length; index++) {
        final imagePath = _newImages[index].path;
        final isPng = imagePath.toLowerCase().endsWith('.png');
        final extension = isPng ? 'png' : 'jpg';
        final imageRef = storage.ref().child(
            'services/${user.uid}/${ref.id}/service_${DateTime.now().millisecondsSinceEpoch}_$index.$extension',
        );
        final upload = await imageRef.putFile(
          File(imagePath),
          SettableMetadata(contentType: isPng ? 'image/png' : 'image/jpeg'),
        );
        imageUrls.add(await upload.ref.getDownloadURL());
      }

      final original = widget.service?.data() ?? <String, dynamic>{};
      final attributes = [
        {
          'attributeItem': _selectedDuration,
          'originalPrice': price,
          'offerPrice': null,
          'stock': 1,
        },
      ];
      final data = <String, dynamic>{
        'productId': ref.id,
        'playmateId': user.uid,
        'brand': _selectedGame,
        'name': title,
        'description': description,
        'categoryId': 'services',
        'categoryName': 'Services',
        'subCategoryId': _selectedServiceType.toLowerCase().replaceAll(
          ' ',
          '_',
        ),
        'subCategoryName': _selectedServiceType,
        'serviceType': _selectedServiceType,
        'isService': true,
        'duration': _selectedDuration,
        'availableDays': _days.where(_availableDays.contains).toList(),
        'availableFrom': _storeTime(_availableFrom!),
        'availableTo': _storeTime(_availableTo!),
        'attribute1': 'Service Duration',
        'attribute2': 'Available Days',
        'attributes': attributes,
        'images': imageUrls,
        'coverImage': imageUrls.isEmpty ? null : imageUrls.first,
        'totalStock': 1,
        'minPrice': price,
        'maxPrice': price,
        'isAvailable': original['isAvailable'] is bool
            ? original['isAvailable']
            : true,
        'updatedAt': FieldValue.serverTimestamp(),
        'status': 'approved',
      };

      if (_isEditing) {
        await ref.update(data);
      } else {
        data['sales'] = 0;
        data['createdAt'] = FieldValue.serverTimestamp();
        await ref.set(data);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      _showMessage('Could not save service: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _selectTab(int index) {
    final navigator = Navigator.of(context);
    if (widget.onNavigate == null) {
      navigator.maybePop();
      return;
    }
    for (var popIndex = 0; popIndex < widget.navigationPopCount; popIndex++) {
      if (!navigator.canPop()) break;
      navigator.pop();
    }
    widget.onNavigate!(index);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
