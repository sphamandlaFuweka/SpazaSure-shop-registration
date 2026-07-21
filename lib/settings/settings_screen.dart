import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/auth/repository/auth_repo.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Review Display Name',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose what name others see when you leave a review.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.blueGrey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _PrefTile(
                  label: 'Show my name',
                  subtitle: ref.watch(userProvider)?.fullName ?? '',
                  value: 'name',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _PrefTile(
                  label: 'Show my email',
                  subtitle: ref.watch(userProvider)?.email ?? '',
                  value: 'email',
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _PrefTile(
                  label: 'Stay anonymous',
                  subtitle: 'Shown as "Anonymous"',
                  value: 'anonymous',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefTile extends ConsumerWidget {
  final String label;
  final String subtitle;
  final String value;

  const _PrefTile({
    required this.label,
    required this.subtitle,
    required this.value,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(userProvider)?.displayPreference ?? 'name';
    final uid = ref.watch(userProvider)?.uid ?? '';
    final isSelected = current == value;

    return ListTile(
      title: Text(label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Colors.black)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      onTap: () async {
        await ref
            .read(authRepositoryProvider)
            .updateDisplayPreference(uid, value);
        ref.read(userProvider.notifier).update(
              (state) => state?.copyWith(displayPreference: value),
            );
      },
    );
  }
}
