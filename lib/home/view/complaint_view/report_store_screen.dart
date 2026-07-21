import 'dart:io';
import 'package:spazasure/home/view/complaint_view/submission_success_sheet.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:routemaster/routemaster.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _categories = [
  'Selling fake / counterfeit products',
  'Incorrect product information',
  'Suspicious or illegal activity',
  'Misleading pricing',
  'Poor hygiene / safety concerns',
  'Other',
];

class ReportStoreScreen extends ConsumerStatefulWidget {
  final String storeUid;
  final String storeName;

  const ReportStoreScreen({
    super.key,
    required this.storeUid,
    required this.storeName,
  });

  @override
  ConsumerState<ReportStoreScreen> createState() => _ReportStoreScreenState();
}

class _ReportStoreScreenState extends ConsumerState<ReportStoreScreen> {
  String? _selectedCategory;
  final _commentController = TextEditingController();
  File? _pickedImage;
  bool _submitting = false;

  final _picker = ImagePicker();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _uploadImage(File file, String reportId) async {
    try {
      final ext = file.path.split('.').last;
      final path = 'reports/$reportId.$ext';
      await Supabase.instance.client.storage
          .from('report-evidence')
          .upload(path, file);
      return Supabase.instance.client.storage
          .from('report-evidence')
          .getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a reason')));
      return;
    }

    setState(() => _submitting = true);

    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;

      // Insert the report first to get an ID
      final inserted = await supabase
          .from('store_reports')
          .insert({
            'store_uid': widget.storeUid,
            'user_uid': userId,
            'category': _selectedCategory,
            'comment': _commentController.text.trim(),
            'image_url': null,
          })
          .select('id')
          .single();

      final reportId = inserted['id'] as String;

      // Upload image if selected and patch the url back
      if (_pickedImage != null) {
        final imageUrl = await _uploadImage(_pickedImage!, reportId);
        if (imageUrl != null) {
          await supabase
              .from('store_reports')
              .update({'image_url': imageUrl}).eq('id', reportId);
        }
      }

      if (mounted) {
        showModalBottomSheet(
          context: context,
          isDismissible: false,
          enableDrag: false,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => SubmissionSuccessSheet(
            title: 'Store report received',
            message:
                'Thank you for helping keep spaza stores safe. '
                'Our team will review your report and take appropriate action.',
            onTrack: () {
              Navigator.pop(context);
              Routemaster.of(context).replace('/my-queries');
            },
            onHome: () {
              Navigator.pop(context);
              Routemaster.of(context).replace('/');
            },
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Failed to submit report. Please try again.')));
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Report Store',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Store name banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.shade100),
            ),
            child: Row(
              children: [
                Icon(Icons.store_outlined, color: Colors.red.shade400, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.storeName,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('Reason for report',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),

          // Category list
          ...List.generate(_categories.length, (i) {
            final cat = _categories[i];
            final selected = _selectedCategory == cat;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? Colors.red.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? Colors.red : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 18,
                      color: selected ? Colors.red : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(cat,
                            style: const TextStyle(fontSize: 14))),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),
          const Text('Additional details (optional)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          TextField(
            controller: _commentController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Describe the issueâ€¦',
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Text('Attach evidence (optional)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),

          // Image picker area
          GestureDetector(
            onTap: _showImageOptions,
            child: _pickedImage != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          _pickedImage!,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => setState(() => _pickedImage = null),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(
                    width: double.infinity,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.grey.shade300,
                          style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                            size: 30, color: Colors.grey.shade500),
                        const SizedBox(height: 6),
                        Text('Tap to add a photo',
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 28),
          MaterialButton(
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: Colors.red,
            minWidth: double.infinity,
            onPressed: _submitting ? null : _submit,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: _submitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Text('Submit Report',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
