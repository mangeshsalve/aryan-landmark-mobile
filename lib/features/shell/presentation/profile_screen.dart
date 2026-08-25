import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../auth/application/auth_controller.dart';

/// Simple authenticated-user area (CLAUDE.md Phase 3 section 8). Shows only
/// what's already available locally from the login response — never the
/// token, password, or any backend internals. Profile editing is out of
/// scope: the backend contract doesn't document an update-profile endpoint.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 32,
                    child: Text(user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?'),
                  ),
                ),
                const SizedBox(height: 24),
                LabeledValue(label: 'Name', value: user?.name ?? '—'),
                LabeledValue(label: 'Username', value: user?.userId ?? '—'),
                LabeledValue(label: 'Email', value: user?.email ?? '—'),
                LabeledValue(label: 'Role', value: user?.role?.label ?? 'Unknown role'),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Sign Out',
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
