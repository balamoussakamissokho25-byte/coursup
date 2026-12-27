import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

class CalendrierScreen extends StatelessWidget {
  const CalendrierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier')),
      drawer: const MenuLateral(),
      body: const Center(child: Text('Calendrier : à faire')),
    );
  }
}
