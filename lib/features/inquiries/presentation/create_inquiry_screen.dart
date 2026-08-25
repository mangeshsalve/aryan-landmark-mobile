import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/data/models/app_user.dart';
import 'admin_quick_capture_screen.dart';
import 'employee_create_inquiry_screen.dart';

/// Single `/inquiries/create` route, dispatching by the authenticated
/// user's role rather than a second route (CLAUDE.md Phase 13B Part 13):
/// ADMIN gets the lightweight call-capture screen, EMPLOYEE gets the
/// existing full creation form unchanged.
class CreateInquiryScreen extends ConsumerWidget {
  const CreateInquiryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(authControllerProvider).user?.role == AppUserRole.admin;
    return isAdmin ? const AdminQuickCaptureScreen() : const EmployeeCreateInquiryScreen();
  }
}
