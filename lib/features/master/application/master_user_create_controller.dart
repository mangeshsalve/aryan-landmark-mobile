import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/master_user_repository.dart';
import '../data/models/create_application_user_request.dart';
import 'master_user_create_state.dart';
import 'master_users_controller.dart';

/// Owns the create-user submission state (CLAUDE.md Phase 15B Part 6). On
/// success, the newly created user is the authoritative backend response —
/// never fabricated locally — and the user list is refreshed so it becomes
/// visible there immediately.
class MasterUserCreateController extends Notifier<MasterUserCreateState> {
  @override
  MasterUserCreateState build() => const MasterUserCreateState();

  Future<bool> submit(CreateApplicationUserRequest request) async {
    state = const MasterUserCreateState(status: MasterUserCreateStatus.submitting);
    try {
      final repository = ref.read(masterUserRepositoryProvider);
      final user = await repository.create(request);
      state = MasterUserCreateState(status: MasterUserCreateStatus.success, createdUser: user);
      ref.read(masterUsersControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = MasterUserCreateState(status: MasterUserCreateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = MasterUserCreateState(status: MasterUserCreateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final masterUserCreateControllerProvider = NotifierProvider<MasterUserCreateController, MasterUserCreateState>(
  MasterUserCreateController.new,
);
