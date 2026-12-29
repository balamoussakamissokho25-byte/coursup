import 'package:material_ui/material_ui.dart';
import '../../models/evaluation.dart';
import '../../services/fake_evaluation_service.dart';
import '../../widgets/evaluation_carte.dart';
import '../../widgets/menu_lateral.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<Evaluation> travaux = [];
  bool _isLoading = true;
  bool _erreur = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      final data = await evaluationService.lister();
      if (!mounted) return;
      setState(() {
        travaux = data.where((e) => !e.supprime).toList();
        _isLoading = false;
        _erreur = false;
      });
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _erreur = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      drawer: const MenuLateral(),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _erreur
                ? const Text('Impossible de charger les données')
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