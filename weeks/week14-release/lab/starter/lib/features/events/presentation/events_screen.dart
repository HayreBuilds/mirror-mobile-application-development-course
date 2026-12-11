import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/shake_detector.dart';
import '../../../core/network/app_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/router/router.dart';
import '../../settings/data/settings_notifier.dart';
import '../data/events_providers.dart';
import '../domain/event.dart';
import 'event_card.dart';

/// The events feed.
///
/// A ConsumerStatefulWidget since week 11: it owns a sensor subscription
/// (shake to refresh), which must be cancelled in dispose.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  static const wideBreakpoint = 600.0;

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  ShakeDetector? _shake;

  @override
  void initState() {
    super.initState();
    _shake = ShakeDetector(onShake: _refreshFromShake)..start();
  }

  @override
  void dispose() {
    // A sensor subscription keeps the sensor awake; always cancel it.
    _shake?.stop();
    super.dispose();
  }

  void _refreshFromShake() {
    if (!mounted) return;
    ref.read(eventsProvider.notifier).refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Shaken — refreshing the feed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsProvider);
    final now = ref.watch(nowProvider);
    final showPast = ref.watch(settingsProvider).value?.showPastEvents ?? true;

    // AsyncValue.when forces you to handle all three states.
    return eventsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                // AppException carries a message meant for people; anything
                // else is a programming error and shown as such.
                error is AppException
                    ? error.message
                    : 'Something went wrong: $error',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              // invalidate drops the cached value; the next watch refetches.
              onPressed: () => ref.invalidate(eventsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (events) {
        // Sorting a list of dates: soonest first for upcoming, most recent
        // first for past. DateTime implements compareTo.
        final upcoming = events.where((e) => e.isUpcoming(now: now)).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
        final past = events.where((e) => !e.isUpcoming(now: now)).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
        if (!showPast) {
          return _withFab(
            context,
            _EventList(events: upcoming, emptyText: 'No upcoming events'),
          );
        }
        return _withFab(
          context,
          DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(text: AppLocalizations.of(context).eventsUpcoming),
                    Tab(text: AppLocalizations.of(context).eventsPast),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _EventList(
                        events: upcoming,
                        emptyText: 'No upcoming events',
                      ),
                      _EventList(events: past, emptyText: 'No past events'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _withFab(BuildContext context, Widget body) {
    return Scaffold(
      body: body,
      floatingActionButton: FloatingActionButton(
        // The tabs are built side by side, so each tab's button needs
        // its own hero tag (two equal tags fail when a page opens).
        heroTag: 'new-event',
        tooltip: 'New event',
        onPressed: () => context.push(Routes.newEvent),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EventList extends ConsumerWidget {
  const _EventList({required this.events, required this.emptyText});

  final List<Event> events;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // RefreshIndicator needs a scrollable child, so the empty state is a
    // ListView too — otherwise pull-to-refresh would not work on it.
    if (events.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(eventsProvider.notifier).refresh(),
        child: ListView(
          children: [
            SizedBox(height: 300, child: Center(child: Text(emptyText))),
          ],
        ),
      );
    }

    Widget item(BuildContext context, int index) {
      final event = events[index];
      return EventCard(
        event: event,
        onTap: () => context.push(Routes.eventDetailFor(event.id)),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(eventsProvider.notifier).refresh(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= EventsScreen.wideBreakpoint) {
            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 480,
                mainAxisExtent: 220,
              ),
              itemCount: events.length,
              itemBuilder: item,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: events.length,
            itemBuilder: item,
          );
        },
      ),
    );
  }
}
