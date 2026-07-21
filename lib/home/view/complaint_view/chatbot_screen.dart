import 'dart:io';

import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/home/controller/chatbot_notifier.dart';
import 'package:spazasure/home/view/complaint_view/pinpoint_screen.dart';
import 'package:spazasure/home/view/complaint_view/submission_success_sheet.dart';
import 'package:spazasure/home/widgets/styled_place_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mapbox_autocomplete_place_search/mapbox_autocomplete_place_search.dart';
import 'package:routemaster/routemaster.dart';

String get _mapboxToken =>
    dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

const _complaintTypes = [
  'Fake / counterfeit products',
  'Wrong / misleading pricing',
  'Expired products on shelf',
  'Unhygienic conditions',
  'Rude or abusive behaviour',
  'Other',
];

class ChatbotScreen extends ConsumerStatefulWidget {
  // initialMessage kept for router compatibility but no longer used
  final String? initialMessage;
  const ChatbotScreen({super.key, this.initialMessage});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _descController = TextEditingController();
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Sync controller with any value restored from SharedPreferences
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _descController.text = ref.read(complaintFormProvider).description;
      }
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
        source: source, imageQuality: 80, maxWidth: 1200);
    if (picked != null) {
      ref.read(complaintFormProvider).setImage(File(picked.path));
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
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

  Future<void> _submit() async {
    final notifier = ref.read(complaintFormProvider);
    final uid = ref.read(userProvider)?.uid ?? '';

    final ok = await notifier.submit(context: context, uid: uid);
    if (ok && mounted) {
      notifier.reset();
      _showSuccess(context);
    }
  }

  void _showSuccess(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SubmissionSuccessSheet(
        title: 'Complaint received',
        message:
            'We\'ve logged your complaint and our team will investigate. '
            'You\'ll be able to track progress from your queries screen.',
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

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(complaintFormProvider);
    const totalSteps = 6;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Lodge Complaint',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (notifier.currentStep + 1) / totalSteps,
            backgroundColor: Colors.grey[200],
            color: Colors.black,
            minHeight: 4,
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _buildStep(notifier),
      ),
    );
  }

  Widget _buildStep(ComplaintFormNotifier notifier) {
    switch (notifier.currentStep) {
      case 0:
        return _StepShell(
          key: const ValueKey(0),
          step: '1 of 6',
          title: "What's the issue?",
          subtitle: 'Select the category that best describes your complaint.',
          onBack: null,
          onNext: notifier.typeOfQuery.isEmpty
              ? null
              : () => notifier.nextStep(),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _complaintTypes.map((type) {
              final selected = notifier.typeOfQuery == type;
              return ChoiceChip(
                label: Text(type),
                selected: selected,
                onSelected: (_) => notifier.setType(type),
                selectedColor: Colors.black,
                labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w500),
                backgroundColor: Colors.grey[100],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                side: BorderSide(
                    color: selected ? Colors.black : Colors.grey.shade300),
              );
            }).toList(),
          ),
        );

      case 1:
        return _StepShell(
          key: const ValueKey(1),
          step: '2 of 6',
          title: 'Add evidence',
          subtitle: 'Attach a photo to support your complaint (optional).',
          onBack: () => notifier.prevStep(),
          onNext: () => notifier.nextStep(),
          nextLabel: notifier.imageFile == null ? 'Skip' : 'Continue',
          child: notifier.imageFile != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        notifier.imageFile!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => notifier.setImage(null),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                )
              : GestureDetector(
                  onTap: _showImageOptions,
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                            size: 36, color: Colors.grey[500]),
                        const SizedBox(height: 8),
                        Text('Tap to add a photo',
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                ),
        );

      case 2:
        return _StepShell(
          key: const ValueKey(2),
          step: '3 of 6',
          title: 'Describe the issue',
          subtitle: 'Give as much detail as you can.',
          onBack: () => notifier.prevStep(),
          onNext: notifier.description.trim().isEmpty
              ? null
              : () => notifier.nextStep(),
          child: TextField(
            controller: _descController,
            maxLines: 5,
            autofocus: true,
            onChanged: notifier.setDescription,
            decoration: InputDecoration(
              hintText: 'What did you experience?',
              filled: true,
              fillColor: const Color(0xFFF0F0F0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        );

      case 3:
        return _StepShell(
          key: const ValueKey(3),
          step: '4 of 6',
          title: 'Where did this happen?',
          subtitle: 'Enter the store address or pick it on the map.',
          onBack: () => notifier.prevStep(),
          onNext: notifier.locationOfProblem.trim().isEmpty
              ? null
              : () => notifier.nextStep(),
          child: Column(
            children: [
              StyledPlaceSearchField(
                accessToken: _mapboxToken,
                hintText: 'Search for a place or address',
                onPlaceSelected: (Place place) {
                  notifier.setLocation(place.placeName);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PinPointStoreLocationScreen(),
                  ),
                ),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Pick store on map'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (notifier.locationOfProblem.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 16, color: Colors.green),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(notifier.locationOfProblem,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.black87)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );

      case 4:
        return _StepShell(
          key: const ValueKey(4),
          step: '5 of 6',
          title: 'Would you like a follow-up?',
          subtitle:
              'We can contact you with an update on your complaint.',
          onBack: () => notifier.prevStep(),
          onNext:
              notifier.followUp.isEmpty ? null : () => notifier.nextStep(),
          child: _YesNoSelector(
            selected: notifier.followUp,
            onSelect: notifier.setFollowUp,
          ),
        );

      case 5:
        return _StepShell(
          key: const ValueKey(5),
          step: '6 of 6',
          title: 'Are you requesting a refund?',
          subtitle: 'Let us know if you would like a refund considered.',
          onBack: () => notifier.prevStep(),
          onNext: notifier.refund.isEmpty || notifier.isSubmitting
              ? null
              : _submit,
          nextLabel: notifier.isSubmitting ? 'SubmittingÃ¢â‚¬Â¦' : 'Submit',
          child: _YesNoSelector(
            selected: notifier.refund,
            onSelect: notifier.setRefund,
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

// Ã¢â€â‚¬Ã¢â€â‚¬ Step shell Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬
class _StepShell extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String nextLabel;

  const _StepShell({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.onBack,
    required this.onNext,
    this.nextLabel = 'Continue',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              Text(step,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1)),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(subtitle,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              const SizedBox(height: 28),
              child,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Row(
            children: [
              if (onBack != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(nextLabel,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Ã¢â€â‚¬Ã¢â€â‚¬ Yes / No selector Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬
class _YesNoSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _YesNoSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: ['Yes', 'No'].map((opt) {
        final isSelected = selected == opt;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(opt),
            child: Container(
              margin: EdgeInsets.only(right: opt == 'Yes' ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color:
                        isSelected ? Colors.black : Colors.grey.shade300),
              ),
              child: Center(
                child: Text(
                  opt,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.black),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
