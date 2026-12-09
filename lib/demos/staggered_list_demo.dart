import 'package:flutter/material.dart';

class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _count = 5;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  // one slide animation per tile, each on its own slice of the controller
  late final List<Animation<Offset>> _slides = [
    for (var i = 0; i < _count; i++)
      Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
        ),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward(); // starts as soon as the screen opens
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list entrance')),
      body: ListView(
        children: [
          for (var i = 0; i < _count; i++)
            SlideTransition(
              position: _slides[i],
              child: ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text('Item ${i + 1}'),
                subtitle: Text('starts at ${(i * 0.1).toStringAsFixed(1)}'),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        child: const Icon(Icons.replay),
      ),
    );
  }
}