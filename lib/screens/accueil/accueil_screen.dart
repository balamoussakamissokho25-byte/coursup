import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: const MenuLateral(),
      body: const Center(child: Text('Accueil : à faire')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/formulaire'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
