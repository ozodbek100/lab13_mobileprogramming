import 'package:flutter/material.dart';

class _Item {
  _Item(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _field = TextEditingController();
  final _items = <_Item>[
    _Item('Milk', '2 litres'),
    _Item('Bread', 'whole wheat'),
    _Item('Rice', '1 kg'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _add() {
    final name = _field.text.trim();
    if (name.isEmpty) return;
    _field.clear();
    final index = _items.length;
    setState(() => _items.add(_Item(name, 'just added'))); // data first
    _listKey.currentState!
        .insertItem(index, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    late final _Item removed;
    setState(() => removed = _items.removeAt(index)); // data first
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _removeTransition(removed, animation),
      duration: const Duration(milliseconds: 300),
    );
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
    }
    _clearing = false;
  }

  Widget _tile(_Item item, {bool removing = false}) => Card(
        child: ListTile(
          title: Text(item.name),
          subtitle: Text(removing ? 'removing…' : item.note),
          trailing: removing
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _remove(_items.indexOf(item)),
                ),
        ),
      );

  // new item: slides in from the right
  Widget _insertTransition(_Item item, Animation<double> animation) =>
      SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOut))
            .animate(animation),
        child: _tile(item),
      );

  // removed item: fades and shrinks, still shows its own name
  Widget _removeTransition(_Item item, Animation<double> animation) =>
      SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(
          opacity: animation,
          child: _tile(item, removing: true),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _insertTransition(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Your list is empty. Add something!')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton(
              onPressed: null,
              child: Text(
                  '${_items.length} ${_items.length == 1 ? 'item' : 'items'}'),
            ),
          ),
        ],
      ),
    );
  }
}