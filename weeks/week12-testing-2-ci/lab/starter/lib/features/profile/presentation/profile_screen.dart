import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/router.dart';
import '../../auth/data/auth_repository.dart';
import '../data/profile_notifier.dart';

/// Profile screen. Stateless again: the name lives in [profileProvider].
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final name = ref.read(profileProvider).name;
    final uri = Uri(path: Routes.editProfile, queryParameters: {'name': name});
    final result = await context.push<String>(uri.toString());
    if (result == null) return;
    ref.read(profileProvider.notifier).setName(result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final theme = Theme.of(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final header = Column(
      children: [
        const CircleAvatar(
          radius: 48,
          backgroundImage: AssetImage('assets/images/logo.png'),
        ),
        const SizedBox(height: 12),
        Text(profile.name, style: theme.textTheme.headlineSmall),
        // The Firebase account, when signed in, is separate from the
        // local profile name.
        if (ref.watch(authStateProvider).value case final user?)
          Text(user.email, style: theme.textTheme.bodySmall),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: theme.textTheme.bodyMedium,
            children: [
              const TextSpan(text: 'B.Sc. '),
              TextSpan(
                text: profile.programme,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: ' · year ${profile.year}'),
            ],
          ),
        ),
      ],
    );

    const stats = Row(
      children: [
        Expanded(
          child: _StatTile(label: 'Events', value: '12'),
        ),
        Expanded(
          child: _StatTile(label: 'Notes', value: '34'),
        ),
        Expanded(
          child: _StatTile(label: 'Posts', value: '3'),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: () => _edit(context, ref),
          icon: const Icon(Icons.edit),
          label: const Text('Edit profile'),
        ),
        OutlinedButton(onPressed: () {}, child: const Text('Share')),
        if (ref.watch(authStateProvider).value == null)
          TextButton(
            onPressed: () => context.push(Routes.signIn),
            child: const Text('Sign in'),
          )
        else
          TextButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text('Sign out'),
          ),
        IconButton(
          onPressed: () => context.push(Routes.settings),
          icon: const Icon(Icons.settings),
          tooltip: 'Settings',
        ),
      ],
    );

    final orientationBanner = Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Orientation: ${isLandscape ? 'landscape' : 'portrait'}',
        textAlign: TextAlign.center,
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: isLandscape
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      children: [
                        stats,
                        const SizedBox(height: 16),
                        actions,
                        orientationBanner,
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  header,
                  const SizedBox(height: 24),
                  stats,
                  const SizedBox(height: 16),
                  actions,
                  orientationBanner,
                ],
              ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleLarge),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}
