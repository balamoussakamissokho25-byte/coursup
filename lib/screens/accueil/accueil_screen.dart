import 'package:coursup/models/evaluation.dart';
import 'package:coursup/screens/detail/detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:coursup/services/fake_evaluation_service.dart';

import '../../widgets/menu_lateral.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<Evaluation> evaluations = [];

  @override
  void initState() {
    super.initState();
    chargerEvaluations();
  }

  Future<void> chargerEvaluations() async {
    final data = await evaluationService.lister();

    if (!mounted) return;

    setState(() {
      evaluations = data.where((e) => !e.supprime).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: const MenuLateral(),
      body: Center(
        child: ListView.builder(
          itemCount: evaluations.length,
          itemBuilder: (context, index) => Card(
            child: InkWell(
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  '/detail',
                    arguments: evaluations[index],
                );

                await chargerEvaluations();
              },
              child: Column(
                children: [
                  Text(
                    evaluations[index].type == TypeEvaluation.devoir
                        ? "Devoir"
                        : "Projet",
                  ),
                  Text(evaluations[index].titre),
                  Text(evaluations[index].matiere),
                  Text(
                    'Echéance : ${evaluations[index].date.day}/${evaluations[index].date.month}/${evaluations[index].date.year}',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/formulaire');
          await chargerEvaluations();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
