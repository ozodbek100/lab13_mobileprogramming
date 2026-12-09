import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  // Controller 1: drag card, springs back to the centre (unbounded: may overshoot)
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);

  // Controller 2: the falling ball (bounded 0..1, 0 = top, 1 = bottom)
  late final AnimationController _drop = AnimationController(vsync: this);
  bool _falling = false;
  static const _bounceSpring =
      SpringDescription(mass: 1, stiffness: 180, damping: 10);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));

    // When gravity has finished, play a short spring so the ball bounces.
    _drop.addStatusListener((status) {
      if (status == AnimationStatus.completed && _falling) {
        _falling = false; // the spring also ends in "completed": don't loop
        // start = end = 1 (the floor), pushed upward at 4 units/second.
        // The bounded controller clamps the part below the floor.
        _drop.animateWith(SpringSimulation(_bounceSpring, 1, 1, -4));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller
        .drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _falling = true;
    _drop.value = 0; // back to the top
    // acceleration 2.0, from 0 to 1, starting speed 0 -> lands after 1 second
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          // the ball, driven by the drop controller
          AnimatedBuilder(
            animation: _drop,
            builder: (context, _) => Align(
              alignment: Alignment(-0.7, _drop.value * 2 - 1),
              child: const Icon(Icons.circle, size: 40, color: Colors.orange),
            ),
          ),
          // the draggable card
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}