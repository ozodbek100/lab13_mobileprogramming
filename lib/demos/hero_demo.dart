import 'package:flutter/material.dart';

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];
  static final radius = BorderRadius.circular(16);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              key: Key('tile-$i'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    HeroDetail(index: i, color: color, label: labels[i]),
              )),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'box-$i',
                      child: ClipRRect(
                        borderRadius: radius,
                        child: Container(color: color),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          labels[i],
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.index,
    required this.color,
    required this.label,
  });

  final int index;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('box-$index')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                Hero(
                  tag: 'box-$index',
                  child: ClipRRect(
                    borderRadius: HeroDemo.radius,
                    child: Container(
                        height: 300, width: double.infinity, color: color),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Hero(
                    tag: 'title-$index',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
                'Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}