// The week 14 lecture examples. They are similar to the lab tasks, but
// not the same:
// - `pickPreferredLocale` chooses the app language from the user's whole
//   list of preferred languages (for `localeListResolutionCallback`);
//   the lab's fallback works on one device locale;
// - `RoomCard` is one semantic node for a card about a free study room;
//   the lab's event card is another card with its own label.
// The tests are in test/exercises/lecture_release_test.dart.
import 'package:flutter/material.dart';

/// Chooses the app language from the user's preferred languages, in the
/// order the user put them.
///
/// Android lets a user list several languages, for example French first
/// and Amharic second. `MaterialApp.localeListResolutionCallback` receives
/// that whole list. This function returns the first supported language in
/// it, so the French-and-Amharic user gets Amharic. When nothing in the
/// list is supported, or the list is missing, it returns [fallback].
Locale pickPreferredLocale(
  List<Locale>? preferred,
  Iterable<Locale> supported, {
  Locale fallback = const Locale('en'),
}) {
  for (final wanted in preferred ?? const <Locale>[]) {
    final match = supported
        .where((locale) => locale.languageCode == wanted.languageCode)
        .firstOrNull;
    if (match != null) return match;
  }
  return fallback;
}

/// A card for a free study room.
///
/// A screen reader would read the room, the building, the number of seats
/// and the icon as four separate items. Here the card is one node with one
/// label instead.
class RoomCard extends StatelessWidget {
  const RoomCard({
    super.key,
    required this.room,
    required this.building,
    required this.freeSeats,
    required this.semanticLabel,
    this.onTap,
  });

  final String room;
  final String building;
  final int freeSeats;

  /// What a screen reader says for the whole card. In an app this comes
  /// from an ARB message with placeholders and a plural, so a screen
  /// reader set to Amharic reads Amharic.
  final String semanticLabel;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      // The label replaces the children, so the four parts are not read
      // again. That also removes the tap of the InkWell below, so the
      // node needs its own onTap.
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.meeting_room_outlined),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(building),
                    ],
                  ),
                ),
                Text('$freeSeats'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
