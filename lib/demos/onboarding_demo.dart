import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _steps = [
    (Icons.waving_hand, 'Welcome', 'Motion Lab shows ten kinds of animation.'),
    (Icons.touch_app, 'Explore', 'Open any demo from the home list.'),
    (Icons.rocket_launch, 'Build', 'Then write your own animations.'),
  ];

  int _step = 0;
  bool _reverse = false; // true when going Back: the axis flips direction

  void _go(int delta) => setState(() {
        _reverse = delta < 0;
        _step += delta;
      });

  Future<void> _showDialog() {
    return showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade + scale dialog'),
        content: const Text('This is the Material "fade scale" pattern.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (icon, title, text) = _steps[_step];
    final isLast = _step == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Shared axis + modal')),
      body: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _reverse,
              transitionBuilder: (child, primary, secondary) =>
                  SharedAxisTransition(
                animation: primary,
                secondaryAnimation: secondary,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              ),
              child: Center(
                key: ValueKey(_step),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 96),
                    const SizedBox(height: 16),
                    Text(title,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(text),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _step == 0 ? null : () => _go(-1),
                  child: const Text('Back'),
                ),
                OutlinedButton(
                  onPressed: _showDialog,
                  child: const Text('Open dialog'),
                ),
                FilledButton(
                  onPressed:
                      isLast ? () => Navigator.of(context).pop() : () => _go(1),
                  child: Text(isLast ? 'Finish' : 'Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}