import 'package:material_ui/material_ui.dart';
import '../theme/couleurs.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  Widget _lien(BuildContext context, IconData icone, String nom, String route) {
    final estActif = ModalRoute.of(context)?.settings.name == route;

    return ListTile(
      leading: Icon(icone),
      title: Text(nom),
      selected: estActif,
      selectedColor: Couleurs.bleu,
      onTap: () {
        if (estActif) {
          Navigator.pop(context); // déjà sur la page
        } else {
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Couleurs.bleu),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'Coursup',
                style: TextStyle(color: Colors.white, fontSize: 26),
              ),
            ),
          ),
          _lien(context, Icons.home, 'Accueil', '/'),
          _lien(context, Icons.calendar_month, 'Calendrier', '/calendrier'),
          _lien(context, Icons.check_circle, 'Terminés', '/termines'),
          _lien(context, Icons.delete, 'Supprimés récemment', '/supprimes'),
          _lien(context, Icons.settings, 'Paramètres', '/parametres'),
        ],
      ),
    );
  }
}