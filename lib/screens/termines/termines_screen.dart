import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

class TerminesScreen extends StatelessWidget {
  const TerminesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terminés')),
      drawer: const MenuLateral(),
      body: const Center(child: Text('Terminés : à faire')),
    );
  }
}
