import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart' as rive;

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  // CHANGE THESE to match your files
  static const _lottieFile = 'assets/lottie/heart.json';
  static const _riveFile = 'assets/rive/interactive.riv';
  static const _stateMachine = 'State Machine 1';
  static const _inputName = 'isOn'; // a boolean input

  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  rive.SMIInput<bool>? _input;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward(); // first tap: play forward
    } else {
      _lottie.reverse(); // second tap: play in reverse
    }
  }

  void _onRiveInit(rive.Artboard artboard) {
    final controller =
        rive.StateMachineController.fromArtboard(artboard, _stateMachine);
    if (controller == null) {
      debugPrint('Rive: state machine "$_stateMachine" not found');
      return;
    }
    artboard.addController(controller);
    // prints the real input names, so you can fix _inputName if needed
    debugPrint('Rive inputs: ${controller.inputs.map((i) => i.name).toList()}');
    _input = controller.findInput<bool>(_inputName);
  }

  void _toggleRive() {
    final input = _input;
    if (input == null) return;
    input.value = !input.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap the heart (forward, then reverse)'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              _lottieFile,
              controller: _lottie,
              height: 160,
              repeat: false,
              onLoaded: (composition) {
                _lottie.duration = composition.duration;
                debugPrint('Lottie duration: ${composition.duration}');
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: rive.RiveAnimation.asset(
              _riveFile,
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          FilledButton(
            onPressed: _toggleRive,
            child: const Text('Toggle Rive input'),
          ),
        ],
      ),
    );
  }
}