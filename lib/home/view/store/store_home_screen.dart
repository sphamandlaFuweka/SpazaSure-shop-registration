import 'dart:io';

import 'package:spazasure/home/controller/addProductNotifier.dart';
import 'package:spazasure/home/controller/review_notifier.dart';
import 'package:spazasure/home/controller/store_notifier.dart';
import 'package:spazasure/home/repository/store_repo.dart';
import 'package:spazasure/home/view/addProduct/widgets/productCard.dart';
import 'package:spazasure/home/widgets/styled_place_search_field.dart';
import 'package:spazasure/models/review.dart';
import 'package:spazasure/models/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:routemaster/routemaster.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// â”€â”€ Shared field styling â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const _fieldFill = Color(0xFFF0F0F0);
const _fieldRadius = 12.0;

InputDecoration _dec({String? hint}) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: _fieldFill,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

// â”€â”€ Main screen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class StoreHomeScreen extends ConsumerWidget {
  const StoreHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          title: const Text(
            'My Store',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.black,
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.store_outlined), text: 'Store'),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Products'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _StoreTab(),
            _ProductsTab(),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Store tab â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreTab extends ConsumerWidget {
  const _StoreTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(currentStoreProvider);

    return storeAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (store) => store == null
          ? const _StoreCreateForm()
          : _StoreProfileView(store: store),
    );
  }
}

// â”€â”€ Create form (no store yet) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreCreateForm extends ConsumerWidget {
  const _StoreCreateForm();

  static String get _mapboxToken =>
      dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

  Future<void> _pickBanner(StoreNotifier model) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) model.setBanner(File(picked.path));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(storeNotifierProvider);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(15, 20, 15, 24),
            children: [
              // â”€â”€ Store Banner â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              const Text('Store Banner',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _pickBanner(model),
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: _fieldFill,
                    borderRadius: BorderRadius.circular(_fieldRadius),
                    image: model.bannerFile != null
                        ? DecorationImage(
                            image: FileImage(model.bannerFile!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: model.bannerFile == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_photo_alternate_outlined,
                                size: 36, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Tap to add store banner',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 13)),
                          ],
                        )
                      : Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black54,
                              child: const Icon(Icons.edit,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // â”€â”€ Store Location â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              const Text('Store Location',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              StyledPlaceSearchField(
                accessToken: _mapboxToken,
                hintText: 'Search your store address',
                maxResults: 5,
                onPlaceSelected: (place) {
                  final coords = place.center;
                  if (coords.length >= 2) {
                    model.setLocation(
                      place.placeName,
                      coords[0].toDouble(),
                      coords[1].toDouble(),
                    );
                  }
                },
              ),
              if (model.selectedPlaceName.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 16, color: Colors.green),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        model.selectedPlaceName,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              const Text('Business Name',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                decoration: _dec(hint: 'Enter business name'),
                textInputAction: TextInputAction.next,
                onChanged: (v) => model.businessName = v,
              ),
              const SizedBox(height: 20),
              const Text('Owner Name',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                decoration: _dec(hint: 'Enter owner name'),
                textInputAction: TextInputAction.next,
                onChanged: (v) => model.ownerName = v,
              ),
              const SizedBox(height: 20),
              const Text('Business Email',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                decoration: _dec(hint: 'Enter business email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (v) => model.businessEmail = v,
              ),
              const SizedBox(height: 20),
              const Text('Phone Number',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                decoration: _dec(hint: 'Enter business phone number'),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                onChanged: (v) => model.businessPhoneNo = v,
              ),
              const SizedBox(height: 20),
              const Text('Registration Number',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                decoration: _dec(hint: 'Enter business reg. number'),
                textInputAction: TextInputAction.done,
                onChanged: (v) => model.businessRegNo = v,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 24),
          child: MaterialButton(
            padding: const EdgeInsets.all(16),
            color: Colors.black,
            minWidth: double.infinity,
            onPressed: () => model.saveStore(context: context),
            child: const Text(
              'Save Store',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }
}

// â”€â”€ Profile view (store exists) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreProfileView extends StatelessWidget {
  final Store store;
  const _StoreProfileView({required this.store});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 24),
      children: [
        _StoreProfileCard(store: store),
        const SizedBox(height: 24),
        const Text(
          'Reviews',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _StoreReviewsSection(storeUid: store.uid),
      ],
    );
  }
}

// â”€â”€ Store profile card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreProfileCard extends StatelessWidget {
  final Store store;
  const _StoreProfileCard({required this.store});

  void _openEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _StoreEditSheet(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner image
          if (store.bannerUrl.isNotEmpty)
            Image.network(
              store.bannerUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          else
            Container(
              height: 150,
              color: const Color(0xFFF0F0F0),
              child: const Center(
                child: Icon(Icons.storefront_outlined,
                    size: 48, color: Colors.grey),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Store Profile',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    TextButton.icon(
                      onPressed: () => _openEditSheet(context),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.black),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _InfoRow(
                    icon: Icons.store_outlined, text: store.business_name),
                _InfoRow(
                    icon: Icons.person_outline, text: store.owner_name),
                _InfoRow(
                    icon: Icons.email_outlined, text: store.business_email),
                _InfoRow(
                    icon: Icons.phone_outlined,
                    text: store.business_phone_no),
                _InfoRow(
                    icon: Icons.badge_outlined, text: store.business_reg_no),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Store edit sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreEditSheet extends ConsumerStatefulWidget {
  final Store store;
  const _StoreEditSheet({required this.store});

  @override
  ConsumerState<_StoreEditSheet> createState() => _StoreEditSheetState();
}

class _StoreEditSheetState extends ConsumerState<_StoreEditSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _regCtrl;
  File? _bannerFile;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.store.business_name);
    _ownerCtrl = TextEditingController(text: widget.store.owner_name);
    _emailCtrl = TextEditingController(text: widget.store.business_email);
    _phoneCtrl = TextEditingController(text: widget.store.business_phone_no);
    _regCtrl = TextEditingController(text: widget.store.business_reg_no);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _regCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBanner() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _bannerFile = File(picked.path));
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business name is required')));
      return;
    }
    setState(() => _saving = true);

    // Upload new banner if changed
    String bannerUrl = widget.store.bannerUrl;
    if (_bannerFile != null) {
      try {
        bannerUrl = await ref
            .read(storeRepositoryProvider)
            .uploadBanner(widget.store.uid, _bannerFile!.path);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Could not upload banner. Other changes saved.')));
        }
      }
    }

    final updated = widget.store.copyWith(
      business_name: _nameCtrl.text.trim(),
      owner_name: _ownerCtrl.text.trim(),
      business_email: _emailCtrl.text.trim(),
      business_phone_no: _phoneCtrl.text.trim(),
      business_reg_no: _regCtrl.text.trim(),
      bannerUrl: bannerUrl,
    );

    final result =
        await ref.read(storeRepositoryProvider).writeStore(updated);
    result.fold(
      (l) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l.message)));
          setState(() => _saving = false);
        }
      },
      (r) {
        ref.invalidate(currentStoreProvider);
        if (mounted) Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text('Edit Store Profile',
                style:
                    TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),

            // Banner picker
            const Text('Store Banner',
                style:
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _pickBanner,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: _fieldFill,
                  borderRadius: BorderRadius.circular(_fieldRadius),
                  image: _bannerFile != null
                      ? DecorationImage(
                          image: FileImage(_bannerFile!),
                          fit: BoxFit.cover)
                      : (widget.store.bannerUrl.isNotEmpty
                          ? DecorationImage(
                              image:
                                  NetworkImage(widget.store.bannerUrl),
                              fit: BoxFit.cover)
                          : null),
                ),
                child: (_bannerFile == null &&
                        widget.store.bannerUrl.isEmpty)
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 30, color: Colors.grey),
                          SizedBox(height: 6),
                          Text('Tap to add banner',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      )
                    : Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black54,
                            child: const Icon(Icons.edit,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),

            _editField('Business Name', _nameCtrl),
            _editField('Owner Name', _ownerCtrl),
            _editField('Business Email', _emailCtrl,
                keyboardType: TextInputType.emailAddress),
            _editField('Phone Number', _phoneCtrl,
                keyboardType: TextInputType.phone),
            _editField('Registration Number', _regCtrl),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: MaterialButton(
                color: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Save Changes',
                        style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _editField(String label, TextEditingController ctrl,
      {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          decoration: _dec(),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

// â”€â”€ Store reviews section (read-only for store owner) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StoreReviewsSection extends ConsumerWidget {
  final String storeUid;
  const _StoreReviewsSection({required this.storeUid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(reviewsProvider(storeUid));

    return reviewsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (reviews) => reviews.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No reviews yet.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) => _ReviewCard(review: reviews[i]),
            ),
    );
  }
}

// â”€â”€ Review card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: Text(
              review.userName.isNotEmpty
                  ? review.userName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(review.userName,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < review.rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(review.comment,
                    style: const TextStyle(
                        fontSize: 14, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(
                  '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Products tab â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ProductsTab extends ConsumerWidget {
  const _ProductsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Routemaster.of(context).push('/add-product'),
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: userId == null
          ? const Center(child: Text('No products yet.'))
          : ref.watch(getProductsProvider(userId)).when(
                data: (products) => products.isEmpty
                    ? const Center(
                        child: Text(
                          'No products yet.\nTap + to add your first product.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: products.length,
                        itemBuilder: (ctx, i) => ProductCard(e: products[i]),
                      ),
                error: (e, _) => Center(child: Text('Error: $e')),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
              ),
    );
  }
}
