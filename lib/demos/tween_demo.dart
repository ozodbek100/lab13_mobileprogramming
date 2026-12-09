import 'dart:math' as math;
import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  double _target = 0;
  Curve _curve = Curves.linear;

  void _run() => setState(() => _target = _target == 0 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        // colour tween behind the logo
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: Colors.grey,
            end: _target == 0 ? Colors.grey : Colors.teal,
          ),
          duration: const Duration(seconds: 1),
          builder: (context, color, child) => Container(
            width: 260,
            height: 140,
            color: color,
            alignment: Alignment.center,
            child: child,
          ),
          // position + rotation tween
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _target),
            duration: const Duration(seconds: 1),
            curve: _curve,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(value * 160 - 80, 0),
              child: Transform.rotate(angle: value * 2 * math.pi, child: child),
            ),
            child: const FlutterLogo(size: 80),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DropdownButton<Curve>(
                value: _curve,
                items: [
                  for (final e in _curves.entries)
                    DropdownMenuItem(value: e.value, child: Text(e.key)),
                ],
                onChanged: (c) => setState(() => _curve = c!),
              ),
              const SizedBox(width: 16),
              FilledButton(onPressed: _run, child: const Text('Run')),
            ],
          ),
        ),
      ),
    );
  }
}