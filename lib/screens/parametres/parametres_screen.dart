import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      drawer: const MenuLateral(),
      body: const Center(child: Text('Paramètres : à faire')),
    );
  }
}
