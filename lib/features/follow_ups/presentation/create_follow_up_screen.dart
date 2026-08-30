import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_time_format.dart';
import '../../../shared/widgets/app_button.dart';
import '../application/follow_up_create_controller.dart';
import '../application/follow_up_create_state.dart';
import '../data/models/create_follow_up_request.dart';

/// Adds a follow-up via `POST /inquiries/{inquiryId}/follow-ups`
/// (CLAUDE.md Phase 16 Part 4). Works identically for a lightweight
/// inquiry (no customer/property yet) — a follow-up only requires the
/// inquiry to exist. `status` is never shown here: the backend defaults a
/// new follow-up to PENDING, and forcing a choice on create isn't useful
/// UX.
class CreateFollowUpScreen extends ConsumerStatefulWidget {
  const CreateFollowUpScreen({super.key, required this.inquiryId});

  final String inquiryId;

  @override
  ConsumerState<CreateFollowUpScreen> createState() => _CreateFollowUpScreenState();
}

class _CreateFollowUpScreenState extends ConsumerState<CreateFollowUpScreen> {
  final _notes = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  bool _reminderEnabled = false;
  bool _showValidation = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now());
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    final state = ref.read(followUpCreateControllerProvider);
    if (state.status == FollowUpCreateStatus.submitting) return;
    if (_date == null || _time == null) {
      setState(() => _showValidation = true);
      return;
    }

    final scheduledAt = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    final request = CreateFollowUpRequest(
      scheduledAt: scheduledAt,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      reminderEnabled: _reminderEnabled,
    );

    final success = await ref.read(followUpCreateControllerProvider.notifier).submit(widget.inquiryId, request);
    if (!mounted || !success) return;

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Follow-up added')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(followUpCreateControllerProvider);
    final isSubmitting = state.status == FollowUpCreateStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Follow-up')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: isSubmitting ? null : _pickDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Date',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                      errorText: _showValidation && _date == null ? 'Date is required' : null,
                    ),
                    child: Text(_date != null ? formatFriendlyDate(_date!) : 'Select date'),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: isSubmitting ? null : _pickTime,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Time',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.access_time_outlined),
                      errorText: _showValidation && _time == null ? 'Time is required' : null,
                    ),
                    child: Text(_time != null ? _time!.format(context) : 'Select time'),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notes,
                  enabled: !isSubmitting,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set Reminder'),
                  value: _reminderEnabled,
                  onChanged: isSubmitting ? null : (value) => setState(() => _reminderEnabled = value),
                ),
                if (state.status == FollowUpCreateStatus.error && state.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(state.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 24),
                AppButton(label: 'Add Follow-up', isLoading: isSubmitting, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
