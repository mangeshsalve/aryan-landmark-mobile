import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/master_user_repository.dart';
import '../data/models/update_application_user_request.dart';
import 'master_user_update_state.dart';
import 'master_users_controller.dart';

/// Owns the update-user submission state — role/status/detail edits from
/// the Edit User form, and the quick activate/deactivate action on the
/// user list (CLAUDE.md Phase 15B Parts 7, 8, 9 share one `PATCH
/// /master/users/{id}` operation). On success, refreshes the list so the
/// change is reflected immediately; there is no `GET /master/users/{id}`
/// to re-fetch a single record from.
class MasterUserUpdateController extends Notifier<MasterUserUpdateState> {
  @override
  MasterUserUpdateState build() => const MasterUserUpdateState();

  Future<bool> submit(String id, UpdateApplicationUserRequest request) async {
    state = MasterUserUpdateState(status: MasterUserUpdateStatus.submitting, targetUserId: id);
    try {
      final repository = ref.read(masterUserRepositoryProvider);
      final user = await repository.update(id, request);
      state = MasterUserUpdateState(status: MasterUserUpdateStatus.success, targetUserId: id, updatedUser: user);
      ref.read(masterUsersControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = MasterUserUpdateState(status: MasterUserUpdateStatus.error, targetUserId: id, errorMessage: e.message);
      return false;
    } catch (_) {
      state = MasterUserUpdateState(
        status: MasterUserUpdateStatus.error,
        targetUserId: id,
        errorMessage: const UnknownException().message,
      );
      return false;
    }
  }
}

final masterUserUpdateControllerProvider = NotifierProvider<MasterUserUpdateController, MasterUserUpdateState>(
  MasterUserUpdateController.new,
);
