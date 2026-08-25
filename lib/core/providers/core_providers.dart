import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';
import '../../features/auth/application/auth_controller.dart';

/// Wires the core layer together. Feature-specific providers (repositories,
/// controllers) live next to their feature; this file only holds the
/// shared, app-wide singletons every feature depends on.
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return ApiClient(
    secureStorage: secureStorage,
    // Captured lazily: only invoked on an actual 401, by which point the
    // auth controller is already initialized. Avoids a circular provider
    // dependency between the API client and the auth state it can force-log-out.
    onUnauthorized: () => ref.read(authControllerProvider.notifier).forceLogout(),
  );
});
