import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/router/router.dart';
import '../../auth/data/auth_repository.dart';
import '../data/lost_found_repository.dart';
import '../domain/lost_item.dart';

/// The lost-and-found board: a live Firestore collection.
class LostFoundScreen extends ConsumerWidget {
  const LostFoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(lostFoundItemsProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error is AppException
                  ? error.message
                  : 'Could not load the board: $error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('Nothing posted yet. Tap + to add.'),
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final mine = item.isOwnedBy(user?.uid);
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: item.photoUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item.photoUrl!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            // A remote image can fail: never let that
                            // break the list.
                            errorBuilder: (context, error, stack) =>
                                const Icon(Icons.broken_image_outlined),
                            loadingBuilder: (context, child, progress) =>
                                progress == null
                                ? child
                                : const SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                          ),
                        )
                      : CircleAvatar(
                          backgroundColor: switch (item.status) {
                            ItemStatus.lost => Theme.of(
                              context,
                            ).colorScheme.errorContainer,
                            ItemStatus.found => Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            ItemStatus.returned => Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                          },
                          child: Text(item.status.label[0]),
                        ),
                  title: Text(item.title),
                  subtitle: Text(
                    '${item.status.label} · ${item.authorName} · '
                    '${DateFormat.yMMMd().add_jm().format(item.createdAt)}'
                    '${item.placeLabel != null ? '\n${item.placeLabel}' : ''}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: item.placeLabel != null,
                  trailing: mine
                      ? PopupMenuButton<String>(
                          tooltip: 'Post actions',
                          onSelected: (value) async {
                            final actions = ref.read(
                              lostFoundActionsProvider.notifier,
                            );
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              if (value == 'delete') {
                                await actions.remove(item.id);
                              } else {
                                await actions.setStatus(
                                  item.id,
                                  ItemStatus.values.byName(value),
                                );
                              }
                            } on AppException catch (e) {
                              messenger.showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            for (final s in ItemStatus.values)
                              PopupMenuItem(
                                value: s.name,
                                child: Text('Mark as ${s.label.toLowerCase()}'),
                              ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        // The tabs are built side by side, so each tab's button needs
        // its own hero tag (two equal tags fail when a page opens).
        heroTag: 'new-post',
        tooltip: 'New post',
        onPressed: () => context.push(Routes.newLostItem),
        child: const Icon(Icons.add),
      ),
    );
  }
}
