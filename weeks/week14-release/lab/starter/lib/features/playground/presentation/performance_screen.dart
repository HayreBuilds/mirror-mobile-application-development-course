import 'package:flutter/material.dart';

/// Two lists side by side that show why a rebuild's *scope* matters.
///
/// Tap **Tick** with the DevTools rebuild counts on (or with
/// `debugRepaintRainbowEnabled`): in the wasteful version every tap
/// rebuilds the rows on screen, in the careful one only the counter text.
/// The list has a thousand rows, but `ListView.builder` builds only the
/// rows that are visible, so "the whole list" means those rows.
class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  bool _careful = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rebuild scope'),
        actions: [
          Row(
            children: [
              const Text('Careful'),
              Switch(
                value: _careful,
                onChanged: (v) => setState(() => _careful = v),
              ),
            ],
          ),
        ],
      ),
      body: _careful ? const _CarefulList() : const _WastefulList(),
    );
  }
}

/// The counter lives in the state of the widget that also builds the
/// list, so every tick rebuilds the visible rows even though nothing in
/// them changed.
class _WastefulList extends StatefulWidget {
  const _WastefulList();

  @override
  State<_WastefulList> createState() => _WastefulListState();
}

class _WastefulListState extends State<_WastefulList> {
  int _ticks = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Header(
          ticks: _ticks,
          onTick: () => setState(() => _ticks++),
          label: 'Wasteful: the whole list rebuilds',
        ),
        Expanded(
          child: ListView.builder(
            itemCount: 1000,
            itemBuilder: (context, index) => _Row(index: index),
          ),
        ),
      ],
    );
  }
}

/// The counter is isolated in its own small widget, and the list is a
/// `const` child that Flutter can skip entirely.
class _CarefulList extends StatelessWidget {
  const _CarefulList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _TickingHeader(label: 'Careful: only the counter rebuilds'),
        Expanded(child: _ConstList()),
      ],
    );
  }
}

class _TickingHeader extends StatefulWidget {
  const _TickingHeader({required this.label});
  final String label;

  @override
  State<_TickingHeader> createState() => _TickingHeaderState();
}

class _TickingHeaderState extends State<_TickingHeader> {
  int _ticks = 0;

  @override
  Widget build(BuildContext context) {
    return _Header(
      ticks: _ticks,
      onTick: () => setState(() => _ticks++),
      label: widget.label,
    );
  }
}

class _ConstList extends StatelessWidget {
  const _ConstList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 1000,
      itemBuilder: (context, index) => _Row(index: index),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.ticks,
    required this.onTick,
    required this.label,
  });

  final int ticks;
  final VoidCallback onTick;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text('Ticks: $ticks'),
          FilledButton(onPressed: onTick, child: const Text('Tick')),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: CircleAvatar(child: Text('$index')),
      title: Text('Row $index'),
      subtitle: const Text('Rebuilt when its parent rebuilds'),
    );
  }
}
