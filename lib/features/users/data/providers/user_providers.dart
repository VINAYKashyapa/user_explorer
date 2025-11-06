import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../../core/models/user.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../../core/services/api_service.dart';

// Existing providers...
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(client: http.Client());
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(apiService: ref.read(apiServiceProvider));
});

final usersProvider = FutureProvider<List<User>>((ref) async {
  final repository = ref.read(userRepositoryProvider);
  return await repository.getUsers();
});

final favoriteUsersProvider = StateProvider<List<int>>((ref) => []);

final userListStateProvider = StateNotifierProvider<UserListStateNotifier, AsyncValue<List<User>>>((ref) {
  return UserListStateNotifier(ref);
});

// NEW: Provider for single user
final userProvider = FutureProvider.family<User, int>((ref, userId) async {
  final repository = ref.read(userRepositoryProvider);
  return await repository.getUserById(userId);
});

class UserListStateNotifier extends StateNotifier<AsyncValue<List<User>>> {
  final Ref ref;

  UserListStateNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadUsers();
  }

  Future<void> loadUsers() async {
    state = const AsyncValue.loading();
    try {
      final users = await ref.read(userRepositoryProvider).getUsers();
      state = AsyncValue.data(users);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await loadUsers();
  }
}