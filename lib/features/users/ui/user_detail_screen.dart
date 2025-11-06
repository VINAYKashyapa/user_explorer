import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user.dart';
import '../../../core/models/post.dart';
import '../../../core/services/api_service.dart';
import '../data/providers/user_providers.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/error_view.dart';

class UserDetailScreen extends ConsumerStatefulWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId}); // Correct constructor

  @override
  ConsumerState<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends ConsumerState<UserDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final apiService = ref.read(apiServiceProvider);
      final post = Post(
        title: _titleController.text,
        body: _messageController.text,
      );

      await apiService.createPost(post);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Feedback submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        _titleController.clear();
        _messageController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit feedback: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a message';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitFeedback,
            child: _isSubmitting
                ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider(widget.userId));
    final isFavorite = ref.watch(favoriteUsersProvider).contains(widget.userId);

    return Scaffold(
      appBar: AppBar(
        title: userAsync.when(
          data: (user) => Text(user.name),
          loading: () => const Text('User Details'),
          error: (error, stack) => const Text('User Details'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: () {
              final favoriteUsers = ref.read(favoriteUsersProvider.notifier);
              if (isFavorite) {
                favoriteUsers.state = favoriteUsers.state.where((id) => id != widget.userId).toList();
              } else {
                favoriteUsers.state = [...favoriteUsers.state, widget.userId];
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.feedback),
            onPressed: _showFeedbackDialog,
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const LoadingIndicator(message: 'Loading user details...'),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(userProvider(widget.userId)),
        ),
        data: (user) => _UserDetailContent(user: user),
      ),
    );
  }
}

class _UserDetailContent extends StatelessWidget {
  final User user;

  const _UserDetailContent({required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoCard(
            title: 'Personal Information',
            children: [
              _InfoRow(label: 'Full Name', value: user.name),
              _InfoRow(label: 'Username', value: user.username),
              _InfoRow(label: 'Email', value: user.email),
              _InfoRow(label: 'Phone', value: user.phone),
            ],
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Address',
            children: [
              _InfoRow(label: 'Street', value: user.address.street),
              _InfoRow(label: 'Suite', value: user.address.suite),
              _InfoRow(label: 'City', value: user.address.city),
              _InfoRow(label: 'Zipcode', value: user.address.zipcode),
            ],
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Company',
            children: [
              _InfoRow(label: 'Name', value: user.company.name),
              _InfoRow(label: 'Catch Phrase', value: user.company.catchPhrase),
              _InfoRow(label: 'Business', value: user.company.bs),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}