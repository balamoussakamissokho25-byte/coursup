import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

class SupprimesScreen extends StatelessWidget {
  const SupprimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supprimés récemment')),
      drawer: const MenuLateral(),
      body: const Center(child: Text('Supprimés récemment : à faire')),
    );
  }
}
