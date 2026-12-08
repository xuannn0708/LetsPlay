import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:letsplay/components/playmate_navigation_bar.dart';
import 'package:letsplay/playmate/screen/playmate_add_service_page.dart';
import 'package:letsplay/playmate/screen/playmate_profile_management_page.dart';

const _ink = Color(0xFF111A3A);
const _muted = Color(0xFF788197);
const _purple = Color(0xFF7040FF);
const _blue = Color(0xFF4A78FF);

class PlaymateServiceManagementPage extends StatelessWidget {
  const PlaymateServiceManagementPage({
    super.key,
    this.onNavigate,
    this.showNavigationBar = false,
  });

  final ValueChanged<int>? onNavigate;
  final bool showNavigationBar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark ? const Color(0xFF15141D) : Colors.white;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to manage your services.')),
      );
    }

    final services = FirebaseFirestore.instance
        .collection('services')
        .where('playmateId', isEqualTo: uid)
        .snapshots();

    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: pageColor,
        foregroundColor: isDark ? const Color(0xFFF4F2FF) : _ink,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Service Management',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'View playmate profile',
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    PlaymateProfileManagementPage(onNavigate: onNavigate),
              ),
            ),
            icon: const Icon(Icons.visibility_outlined),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: services,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your services.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final services = snapshot.data!.docs;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  children: [
                    _addServiceButton(context),
                    const SizedBox(height: 18),
                    if (services.isEmpty)
                      _emptyState(context)
                    else
                      ...services.map(
                        (service) => _serviceCard(context, service),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: showNavigationBar
          ? PlaymateNavigationBarPage(
              currentIndex: 4,
              onDestinationSelected: (index) =>
                  _selectDestination(context, index),
            )
          : null,
    );
  }

  Widget _addServiceButton(BuildContext context) => SizedBox(
    height: 52,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_purple, _blue]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => PlaymateAddServicePage(
                onNavigate: onNavigate,
                navigationPopCount: showNavigationBar ? 2 : 1,
              ),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: Colors.white, size: 23),
              SizedBox(width: 6),
              Text(
                'Add Service',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _emptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202131) : const Color(0xFFF8F8FC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF38384D) : const Color(0xFFEDEDF4),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.videogame_asset_outlined, color: _purple, size: 36),
          SizedBox(height: 10),
          Text(
            'No services yet',
            style: TextStyle(
              color: isDark ? const Color(0xFFF4F2FF) : _ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add a service to start showing your offers to customers.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? const Color(0xFFB8B6CC) : _muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> product,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF202131) : Colors.white;
    final primaryText = isDark ? const Color(0xFFF4F2FF) : _ink;
    final data = product.data();
    final available = data['isAvailable'] == true;
    final title = data['name']?.toString().trim().isNotEmpty == true
        ? data['name'].toString()
        : 'Service';
    final brand = data['brand']?.toString().trim() ?? '';
    final serviceType =
        data['subCategoryName']?.toString().trim().isNotEmpty == true
        ? data['subCategoryName'].toString()
        : data['categoryName']?.toString().trim() ?? 'Service';
    final price = _price(data);
    final image = _imageUrl(data);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF38384D) : const Color(0xFFF0F0F5),
        ),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0A171A2A),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 86,
              height: 86,
              child: image == null
                  ? _serviceImageFallback(context)
                  : Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          _serviceImageFallback(context),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: available,
                      activeTrackColor: _purple,
                      onChanged: (value) =>
                          _setAvailability(context, product, value),
                    ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 150),
                      icon: Icon(Icons.more_horiz_rounded, color: primaryText),
                      onSelected: (value) {
                        if (value == 'edit') _editService(context, product);
                        if (value == 'delete') {
                          _deleteService(context, product, title);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit service'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFD64550),
                                size: 20,
                              ),
                              const SizedBox(width: 9),
                              const Text(
                                'Delete service',
                                style: TextStyle(color: Color(0xFFD64550)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  'RM $price/hr',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF9C80FF) : _purple,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _tag(serviceType, isDark: isDark, purple: true),
                    if (brand.isNotEmpty) _tag(brand, isDark: isDark),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: () => _editService(context, product),
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _purple,
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF63518E)
                            : const Color(0xFFD9CCFF),
                        width: 1.4,
                      ),
                      backgroundColor: isDark
                          ? const Color(0xFF29263A)
                          : const Color(0xFFFAF8FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceImageFallback(BuildContext context) => Container(
    color: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF39324F)
        : const Color(0xFFF1EDFF),
    child: const Icon(Icons.videogame_asset_rounded, color: _purple, size: 36),
  );

  Widget _tag(String label, {bool purple = false, bool isDark = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? (purple ? const Color(0xFF322A4D) : const Color(0xFF303146))
              : (purple ? const Color(0xFFF0EAFF) : const Color(0xFFF0F2F5)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: purple
                ? (isDark ? const Color(0xFFB7A4FF) : _purple)
                : (isDark ? const Color(0xFFCFCDDA) : _muted),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  String? _imageUrl(Map<String, dynamic> data) {
    final cover = data['coverImage'];
    if (cover is String && cover.isNotEmpty) return cover;
    final images = data['images'];
    if (images is List && images.isNotEmpty && images.first is String) {
      return images.first as String;
    }
    return null;
  }

  String _price(Map<String, dynamic> data) {
    final value = data['minPrice'] ?? data['price'];
    if (value is num) return value.toStringAsFixed(0);
    final attributes = data['attributes'];
    if (attributes is List && attributes.isNotEmpty) {
      final first = attributes.first;
      if (first is Map) {
        final price = first['offerPrice'] ?? first['originalPrice'];
        if (price is num) return price.toStringAsFixed(0);
      }
    }
    return '—';
  }

  Future<void> _setAvailability(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> product,
    bool value,
  ) async {
    try {
      await product.reference.update({
        'isAvailable': value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update availability: $error')),
      );
    }
  }

  Future<void> _deleteService(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> product,
    String title,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service?'),
        content: Text(
          '"$title" will be removed from your services and no longer shown to customers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD64550),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    try {
      await product.reference.delete();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Service deleted.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete service: $error')),
      );
    }
  }

  void _editService(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> product,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PlaymateAddServicePage(
          service: product,
          onNavigate: onNavigate,
          navigationPopCount: showNavigationBar ? 2 : 1,
        ),
      ),
    );
  }

  void _selectDestination(BuildContext context, int index) {
    if (showNavigationBar) Navigator.of(context).maybePop();
    onNavigate?.call(index);
  }
}
