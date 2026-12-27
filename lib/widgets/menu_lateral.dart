import 'package:material_ui/material_ui.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  Widget _lien(BuildContext context, IconData icone, String nom, String route) {
    return ListTile(
      leading: Icon(icone),
      title: Text(nom),
      onTap: () => Navigator.pushReplacementNamed(context, route),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            _lien(context, Icons.home, 'Accueil', '/'),
            _lien(context, Icons.calendar_month, 'Calendrier', '/calendrier'),
            _lien(context, Icons.check_circle, 'Terminés', '/termines'),
            _lien(context, Icons.delete, 'Supprimés récemment', '/supprimes'),
            _lien(context, Icons.settings, 'Paramètres', '/parametres'),
          ],
        ),
      ),
    );
  }
}