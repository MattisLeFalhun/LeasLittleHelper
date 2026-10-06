import 'dart:math';
import 'package:flutter/material.dart';

class HeartsRain extends StatefulWidget {
  final VoidCallback? onComplete;

  const HeartsRain({super.key, this.onComplete});

  @override
  State<HeartsRain> createState() => _HeartsRainState();
}

class _HeartsRainState extends State<HeartsRain>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Heart> _hearts = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _generateHearts(Size size) {
    if (_hearts.isEmpty) {
      for (int i = 0; i < 30; i++) {
        _hearts.add(_Heart(
          x: _random.nextDouble() * size.width,
          delay: _random.nextDouble() * 0.4,
          size: 20 + _random.nextDouble() * 20,
          speed: 0.7 + _random.nextDouble() * 0.5,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _generateHearts(size);

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: _hearts.map((heart) {
                final progress = (_controller.value - heart.delay).clamp(0.0, 1.0) / (1.0 - heart.delay);
                final adjustedProgress = progress * heart.speed;
                final y = -heart.size + (size.height + heart.size * 2) * adjustedProgress;
                final opacity = progress < 0.1
                    ? progress / 0.1
                    : progress > 0.8
                        ? (1.0 - progress) / 0.2
                        : 1.0;

                return Positioned(
                  left: heart.x,
                  top: y,
                  child: Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: Text(
                      '❤️',
                      style: TextStyle(
                        fontSize: heart.size,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }
}

class _Heart {
  final double x;
  final double delay;
  final double size;
  final double speed;

  _Heart({
    required this.x,
    required this.delay,
    required this.size,
    required this.speed,
  });
}

void showHeartsRain(BuildContext context) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned.fill(
      child: IgnorePointer(
        child: HeartsRain(
          onComplete: () => entry.remove(),
        ),
      ),
    ),
  );
  overlay.insert(entry);
}
