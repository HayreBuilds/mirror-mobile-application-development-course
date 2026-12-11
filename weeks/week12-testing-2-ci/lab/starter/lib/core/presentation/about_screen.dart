import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';

/// Loads a bundled JSON file and shows it with a FutureBuilder.
///
/// FutureBuilder is Flutter's own way to render a Future: it rebuilds
/// with a snapshot as the future progresses. Compare with Riverpod's
/// AsyncValue (week 5) — same three states, but the future here is
/// created once in initState so it is not restarted on every rebuild.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<Map<String, dynamic>> _about;

  @override
  void initState() {
    super.initState();
    // Create the future ONCE. Creating it inside build would start a new
    // load on every rebuild and the screen would flicker.
    _about = _load();
  }

  static Future<Map<String, dynamic>> _load() async {
    final text = await rootBundle.loadString('assets/data/about.json');
    return jsonDecode(text) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _about,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final about = snapshot.data!;
          final released = DateTime.parse(about['released'] as String);
          final credits = (about['credits'] as List)
              .cast<Map<String, dynamic>>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                about['appName'] as String,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                'Version ${about['version']} · released ${DateFormat.yMMMMd().format(released)}',
              ),
              const SizedBox(height: 16),
              Text('${about['course']}, ${about['university']}'),
              const SizedBox(height: 16),
              const Text(
                'Credits',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              for (final c in credits)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(c['name'] as String),
                  subtitle: Text(c['role'] as String),
                ),
            ],
          );
        },
      ),
    );
  }
}
