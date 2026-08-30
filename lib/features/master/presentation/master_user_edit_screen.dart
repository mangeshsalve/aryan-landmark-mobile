import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../auth/data/models/app_user.dart';
import '../application/master_user_update_controller.dart';
import '../application/master_user_update_state.dart';
import '../data/models/managed_user.dart';
import '../data/models/update_application_user_request.dart';

/// Edits an ADMIN/EMPLOYEE via `PATCH /master/users/{id}` (CLAUDE.md Phase
/// 15B Parts 7, 8, 9). [user] is required, not an optimistic preview — the
/// backend contract has no `GET /master/users/{id}`, so the list's row is
/// the only source of the record to edit. `userId` is shown read-only
/// (never editable) and password never appears here.
class MasterUserEditScreen extends ConsumerStatefulWidget {
  const MasterUserEditScreen({super.key, required this.user});

  final ManagedUser? user;

  @override
  ConsumerState<MasterUserEditScreen> createState() => _MasterUserEditScreenState();
}

class _MasterUserEditScreenState extends ConsumerState<MasterUserEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  late final _email = TextEditingController(text: widget.user?.email);
  late final _mobile = TextEditingController(text: widget.user?.mobile);

  // The `User` schema (openapi.yaml) never returns alternateMobile/
  // address/city/state/pincode — only CreateApplicationUserRequest and
  // UpdateApplicationUserRequest carry them. There is no current value to
  // prefill, so these start blank and are only sent if the master types
  // something; leaving them untouched omits them from the PATCH body
  // rather than risk overwriting an unknown existing value with blank.
  final _alternateMobile = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  AppUserRole? _role;
  ApplicationUserStatus? _status;

  @override
  void initState() {
    super.initState();
    _role = widget.user?.role;
    _status = widget.user?.status;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _alternateMobile.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(value.trim()) ? null : 'Enter a valid email address';
  }

  Future<void> _submit() async {
    final user = widget.user;
    if (user == null) return;
    final updateState = ref.read(masterUserUpdateControllerProvider);
    if (updateState.status == MasterUserUpdateStatus.submitting) return;
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || _role == null || _status == null) {
      setState(() {});
      return;
    }

    final request = UpdateApplicationUserRequest(
      name: _name.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      mobile: _mobile.text.trim(),
      alternateMobile: _alternateMobile.text.trim().isEmpty ? null : _alternateMobile.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      city: _city.text.trim().isEmpty ? null : _city.text.trim(),
      state: _state.text.trim().isEmpty ? null : _state.text.trim(),
      pincode: _pincode.text.trim().isEmpty ? null : _pincode.text.trim(),
      role: _role,
      status: _status,
    );

    final success = await ref.read(masterUserUpdateControllerProvider.notifier).submit(user.id, request);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User updated')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit User')),
        body: const SafeArea(
          child: ErrorView(message: 'No user was selected to edit. Go back and select a user from the list.'),
        ),
      );
    }

    final updateState = ref.watch(masterUserUpdateControllerProvider);
    final isSubmitting =
        updateState.status == MasterUserUpdateStatus.submitting && updateState.targetUserId == user.id;

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LabeledValue(label: 'User ID', value: user.userId ?? '—'),
                  const SizedBox(height: 8),
                  AppTextField(
                    label: 'Name',
                    controller: _name,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                    validator: (value) => Validators.required(value, fieldName: 'Name'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Mobile',
                    controller: _mobile,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (value) => Validators.required(value, fieldName: 'Mobile'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Alternate Mobile',
                    controller: _alternateMobile,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Address',
                    controller: _address,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'City',
                    controller: _city,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'State',
                    controller: _state,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Pincode',
                    controller: _pincode,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<AppUserRole>(
                    initialValue: _role,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Role', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: AppUserRole.admin, child: Text('Admin')),
                      DropdownMenuItem(value: AppUserRole.employee, child: Text('Employee')),
                    ],
                    onChanged: isSubmitting ? null : (value) => setState(() => _role = value),
                    validator: (value) => value == null ? 'Role is required' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ApplicationUserStatus>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: ApplicationUserStatus.active, child: Text('Active')),
                      DropdownMenuItem(value: ApplicationUserStatus.inactive, child: Text('Inactive')),
                      DropdownMenuItem(value: ApplicationUserStatus.blocked, child: Text('Blocked')),
                    ],
                    onChanged: isSubmitting ? null : (value) => setState(() => _status = value),
                    validator: (value) => value == null ? 'Status is required' : null,
                  ),
                  // Role/status changes take effect on the user's next
                  // login only — an already-issued JWT keeps its original
                  // claims until it expires (openapi.yaml
                  // UpdateApplicationUserRequest description).
                  const SizedBox(height: 8),
                  Text(
                    'Role and status changes take effect the next time this user signs in.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  if (updateState.status == MasterUserUpdateStatus.error &&
                      updateState.targetUserId == user.id &&
                      updateState.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(updateState.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  AppButton(label: 'Save Changes', isLoading: isSubmitting, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
