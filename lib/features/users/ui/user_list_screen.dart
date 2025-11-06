import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers/user_providers.dart';
import '../../../core/models/user.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/error_view.dart';
import 'user_detail_screen.dart'; // Make sure this import is correct

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  @override
  Widget build(BuildContext context) {
    final usersState = ref.watch(userListStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Explorer'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: usersState.when(
        loading: () => const LoadingIndicator(message: 'Loading users...'),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(userListStateProvider.notifier).refresh(),
        ),
        data: (users) => _UserListView(users: users),
      ),
    );
  }
}

class _UserListView extends ConsumerWidget {
  final List<User> users;

  const _UserListView({required this.users});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.read(userListStateProvider.notifier).refresh(),
      child: ListView.builder(
        itemCount: users.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final user = users[index];
          return _UserCard(user: user);
        },
      ),
    );
  }
}

class _UserCard extends ConsumerWidget {
  final User user;

  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteUsersProvider).contains(user.id);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    final favoriteUsers = ref.read(favoriteUsersProvider.notifier);
                    if (isFavorite) {
                      favoriteUsers.state = favoriteUsers.state.where((id) => id != user.id).toList();
                    } else {
                      favoriteUsers.state = [...favoriteUsers.state, user.id];
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              user.company.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserDetailScreen(userId: user.id), // Correct parameter
                    ),
                  );
                },
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}