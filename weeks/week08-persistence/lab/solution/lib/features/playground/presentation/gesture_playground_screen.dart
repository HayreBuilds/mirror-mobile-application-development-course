import 'package:flutter/material.dart';

/// A screen for experimenting with gestures. Opened from the drawer.
///
/// Three demonstrations, each a small StatefulWidget:
/// 1. GestureDetector callbacks (tap, double tap, long press).
/// 2. Moving and scaling a box with onScaleStart/Update.
/// 3. InkWell vs InkResponse ripples.
class GesturePlaygroundScreen extends StatelessWidget {
  const GesturePlaygroundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gesture playground')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _SectionTitle('1. GestureDetector callbacks'),
          TapCounter(),
          SizedBox(height: 24),
          _SectionTitle(
            '2. Move and scale (one finger drags, two fingers scale)',
          ),
          MovableScalableBox(),
          SizedBox(height: 24),
          _SectionTitle('3. InkWell vs InkResponse'),
          InkDemo(),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Counts taps, double taps and long presses on one area.
class TapCounter extends StatefulWidget {
  const TapCounter({super.key});

  @override
  State<TapCounter> createState() => _TapCounterState();
}

class _TapCounterState extends State<TapCounter> {
  int _taps = 0;
  int _doubleTaps = 0;
  int _longPresses = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // GestureDetector has no visual of its own; it listens on its child.
    // When both onTap and onDoubleTap are set, a single tap is delayed
    // slightly so the detector can tell them apart.
    return GestureDetector(
      onTap: () => setState(() => _taps++),
      onDoubleTap: () => setState(() => _doubleTaps++),
      onLongPress: () => setState(() => _longPresses++),
      child: Container(
        height: 96,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Taps: $_taps · Double taps: $_doubleTaps · Long presses: $_longPresses',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// A box that can be dragged with one finger and scaled with two.
///
/// The scale gesture covers both: with one pointer `scale` stays 1 and
/// `focalPointDelta` gives the drag; with two, `scale` is the pinch ratio.
class MovableScalableBox extends StatefulWidget {
  const MovableScalableBox({super.key});

  @override
  State<MovableScalableBox> createState() => _MovableScalableBoxState();
}

class _MovableScalableBoxState extends State<MovableScalableBox> {
  Offset _offset = Offset.zero;
  double _scale = 1;
  double _scaleAtStart = 1;

  static const minScale = 0.5;
  static const maxScale = 3.0;

  Offset get offset => _offset;
  double get scale => _scale;

  /// True when the box is not at its start position.
  bool get _isMoved => _offset != Offset.zero || _scale != 1;

  void _reset() => setState(() {
    _offset = Offset.zero;
    _scale = 1;
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          height: 240,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  // Also catch gestures on the empty space around the box.
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (_) => _scaleAtStart = _scale,
                  onScaleUpdate: (details) => setState(() {
                    _offset += details.focalPointDelta;
                    _scale = (_scaleAtStart * details.scale).clamp(
                      minScale,
                      maxScale,
                    );
                  }),
                  onDoubleTap: _reset,
                  child: Center(
                    child: Transform.translate(
                      offset: _offset,
                      child: Transform.scale(
                        scale: _scale,
                        child: Container(
                          width: 80,
                          height: 80,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Drag me',
                            style: TextStyle(color: colors.onPrimary),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                // Fades in when the box has moved. At opacity 0 the button
                // still takes its space and still receives taps, so onTap
                // is null while it is hidden.
                child: AnimatedOpacity(
                  opacity: _isMoved ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Material(
                    // InkWell paints its ripple on this Material.
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                    child: Semantics(
                      // The button shows only an icon: give it a label.
                      button: true,
                      label: 'Reset the box',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _isMoved ? _reset : null,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.restart_alt),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Offset: (${_offset.dx.toStringAsFixed(0)}, ${_offset.dy.toStringAsFixed(0)}) · '
          'Scale: ${_scale.toStringAsFixed(2)} · Double-tap to reset',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// InkWell clips its ripple to a rectangle; InkResponse grows a circle.
/// Both need a Material ancestor to paint on.
class InkDemo extends StatefulWidget {
  const InkDemo({super.key});

  @override
  State<InkDemo> createState() => _InkDemoState();
}

class _InkDemoState extends State<InkDemo> {
  String _last = 'none';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Material(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _last = 'InkWell'),
                  child: const SizedBox(
                    height: 72,
                    child: Center(child: Text('InkWell')),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Material(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                child: InkResponse(
                  onTap: () => setState(() => _last = 'InkResponse'),
                  child: const SizedBox(
                    height: 72,
                    child: Center(child: Text('InkResponse')),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Last tapped: $_last',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
