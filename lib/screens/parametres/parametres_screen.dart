import 'package:material_ui/material_ui.dart';
import '../../widgets/menu_lateral.dart';

// Gardés en mémoire seulement : remis à zéro à la fermeture de l'application.
class ReglagesRappels {
  static bool actifs = true;
  static final Set<int> heuresAvant = {168, 48, 24};
}

class ParametresScreen extends StatefulWidget {
  const ParametresScreen({super.key});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen> {
  Widget _choix(String texte, int heures) {
    return CheckboxListTile(
      title: Text(texte),
      value: ReglagesRappels.heuresAvant.contains(heures),
      onChanged: ReglagesRappels.actifs
          ? (coche) => setState(() {
                if (coche == true) {
                  ReglagesRappels.heuresAvant.add(heures);
                } else {
                  ReglagesRappels.heuresAvant.remove(heures);
                }
              })
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      drawer: const MenuLateral(),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Recevoir des rappels avant chaque date'),
            value: ReglagesRappels.actifs,
            onChanged: (v) => setState(() => ReglagesRappels.actifs = v),
          ),
          const Divider(),
          _choix('7 jours avant', 168),
          _choix('48 heures avant', 48),
          _choix('24 heures avant', 24),
        ],
      ),
    );
  }
}