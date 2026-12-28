import 'package:material_ui/material_ui.dart';
import 'package:coursup/models/evaluation.dart';
import 'package:coursup/services/fake_evaluation_service.dart';
import 'package:coursup/widgets/evaluation_carte.dart';

import '../../widgets/menu_lateral.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<Evaluation> travaux = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    evaluationService.lister().then((data) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        travaux = data.where((e) => !e.supprime).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text("Coursup", style: TextStyle(fontSize: 30)),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text("Terminés"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/termines');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text("Supprimés"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/supprimes');
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text("Calendrier"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/calendrier');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Paramètres"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/parametres');
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : ListView.builder(
                itemCount: travaux.length,
                itemBuilder: (context, index) {
                  final travail = travaux[index];
                  return EvaluationCarte(
                    evaluation: travail,
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/detail',
                        arguments: travail,
                      );
                      _charger();
                    },
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/formulaire');
          _charger();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
