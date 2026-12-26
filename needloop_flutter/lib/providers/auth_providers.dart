import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'room_providers.dart';

/// Tracks whether the user is currently signed in with Serverpod auth.
final isAuthenticatedProvider = Provider<bool>((ref) {
  final apiClient = ref.watch(serverpodClientProvider);
  final listenable = apiClient.auth.authInfoListenable;
  void onChanged() => ref.invalidateSelf();
  listenable.addListener(onChanged);
  ref.onDispose(() => listenable.removeListener(onChanged));
  return apiClient.auth.isAuthenticated;
});

/// Exposes the signed-in user's ID, or `null` when signed out.
final authUserIdProvider = Provider<UuidValue?>((ref) {
  final isAuthed = ref.watch(isAuthenticatedProvider);
  if (!isAuthed) return null;
  return ref.read(serverpodClientProvider).auth.authInfo?.authUserId;
});

/// Loads the signed-in user's profile (email, full name, etc.) from the server.
final userProfileProvider = FutureProvider.autoDispose<UserProfileModel?>((
  ref,
) async {
  final isAuthed = ref.watch(isAuthenticatedProvider);
  if (!isAuthed) return null;
  final apiClient = ref.watch(serverpodClientProvider);
  return apiClient.modules.serverpod_auth_core.userProfileInfo.get();
});

/// Derives a friendly display name from a [UserProfileModel].
String resolveUserDisplayName(UserProfileModel? profile) {
  final fullName = profile?.fullName?.trim();
  if (fullName != null && fullName.isNotEmpty) return fullName;
  final userName = profile?.userName?.trim();
  if (userName != null && userName.isNotEmpty) return userName;
  final email = profile?.email?.trim();
  if (email != null && email.isNotEmpty) {
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }
  return 'Member';
}
