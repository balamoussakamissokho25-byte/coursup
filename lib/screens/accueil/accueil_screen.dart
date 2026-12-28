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
      drawer: const MenuLateral(),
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