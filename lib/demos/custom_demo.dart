import 'package:flutter/material.dart';

import '../widgets/wave_painter.dart';
import 'dots_demo.dart';
import 'ring_demo.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Custom animation'),
          actions: [
            IconButton(
              tooltip: 'Progress ring',
              icon: const Icon(Icons.donut_large),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RingDemo()),
              ),
            ),
            IconButton(
              tooltip: 'Loading dots',
              icon: const Icon(Icons.more_horiz),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DotsDemo()),
              ),
            ),
          ],
        ),
        body: CustomPaint(
          painter: WavePainter(_controller, Colors.teal),
          child: const SizedBox.expand(),
        ),
      );
}