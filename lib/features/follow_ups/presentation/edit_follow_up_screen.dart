import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_time_format.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../application/follow_up_update_controller.dart';
import '../application/follow_up_update_state.dart';
import '../data/models/follow_up.dart';
import '../data/models/update_follow_up_request.dart';

/// Edits a follow-up via `PATCH /inquiries/{inquiryId}/follow-ups/{id}`
/// (CLAUDE.md Phase 16 Part 5) — the same operation used to mark it
/// complete (status: COMPLETED). [followUp] is required, not an
/// optimistic preview: the backend contract has no
/// `GET /inquiries/{inquiryId}/follow-ups/{id}`, so the list's item is the
/// only source of the record to edit.
class EditFollowUpScreen extends ConsumerStatefulWidget {
  const EditFollowUpScreen({super.key, required this.inquiryId, required this.followUp});

  final String inquiryId;
  final FollowUp? followUp;

  @override
  ConsumerState<EditFollowUpScreen> createState() => _EditFollowUpScreenState();
}

class _EditFollowUpScreenState extends ConsumerState<EditFollowUpScreen> {
  late final _notes = TextEditingController(text: widget.followUp?.notes);
  DateTime? _date;
  TimeOfDay? _time;
  bool _reminderEnabled = false;
  FollowUpStatus? _status;
  bool _showValidation = false;

  @override
  void initState() {
    super.initState();
    final scheduledAt = widget.followUp?.scheduledAt.toLocal();
    if (scheduledAt != null) {
      _date = DateTime(scheduledAt.year, scheduledAt.month, scheduledAt.day);
      _time = TimeOfDay(hour: scheduledAt.hour, minute: scheduledAt.minute);
    }
    _reminderEnabled = widget.followUp?.reminderEnabled ?? false;
    _status = widget.followUp?.status;
  }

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
    final followUp = widget.followUp;
    if (followUp == null) return;
    final updateState = ref.read(followUpUpdateControllerProvider);
    if (updateState.status == FollowUpUpdateStatus.submitting) return;
    if (_date == null || _time == null || _status == null) {
      setState(() => _showValidation = true);
      return;
    }

    final scheduledAt = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    final request = UpdateFollowUpRequest(
      scheduledAt: scheduledAt,
      status: _status,
      notes: _notes.text.trim(),
      reminderEnabled: _reminderEnabled,
    );

    final success = await ref.read(followUpUpdateControllerProvider.notifier).submit(
          widget.inquiryId,
          followUp.id,
          request,
        );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Follow-up updated')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final followUp = widget.followUp;

    if (followUp == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Follow-up')),
        body: const SafeArea(
          child: ErrorView(message: 'No follow-up was selected to edit. Go back and select one from the list.'),
        ),
      );
    }

    final updateState = ref.watch(followUpUpdateControllerProvider);
    final isSubmitting =
        updateState.status == FollowUpUpdateStatus.submitting && updateState.targetFollowUpId == followUp.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Follow-up')),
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
                const SizedBox(height: 16),
                DropdownButtonFormField<FollowUpStatus>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: const OutlineInputBorder(),
                    errorText: _showValidation && _status == null ? 'Status is required' : null,
                  ),
                  items: const [
                    DropdownMenuItem(value: FollowUpStatus.pending, child: Text('Pending')),
                    DropdownMenuItem(value: FollowUpStatus.completed, child: Text('Completed')),
                  ],
                  onChanged: isSubmitting ? null : (value) => setState(() => _status = value),
                ),
                if (updateState.status == FollowUpUpdateStatus.error &&
                    updateState.targetFollowUpId == followUp.id &&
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
    );
  }
}
